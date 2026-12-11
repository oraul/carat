require_relative "../ports/async_port"

module Carat
  module Doubles
    # An async port that runs a task only when a test ticks it: each queued
    # task is run to its end and its result applied, in submission order,
    # its waits returning at once. A tick answers its whole timeout, as it
    # waited for none, so the terminal's own wait is the one a test sees.
    class ManualAsync < Ports::AsyncPort
      # @rbs @queued: Array[Domain::AsyncTask]
      # @rbs @ids: Array[Integer]
      # @rbs @ticks: Array[Float]
      # @rbs @next: Integer
      # @rbs @applied: bool
      # @rbs @submitted: Integer
      # @rbs @passes: Integer
      # @rbs @since: Array[Float]
      # @rbs @cancels: Array[Integer]

      # The timeout of each tick, in order.
      attr_reader :ticks #: Array[Float]
      # How many tasks were submitted, run or not.
      attr_reader :submitted #: Integer
      # How many times a task parked at pass.
      attr_reader :passes #: Integer
      # The id of every cancel asked, in order, one of a task that already
      # ended too, as a test reads what the code under test cancelled.
      attr_reader :cancels #: Array[Integer]
      # The time a task submitted now is stamped with; a test sets it.
      attr_accessor :now #: Float

      #: () -> void
      def initialize
        @queued = []
        @ids = []
        @ticks = []
        @next = 1
        @applied = false
        @submitted = 0
        @passes = 0
        @since = []
        @cancels = []
        @now = 0.0
      end

      #: (Domain::AsyncTask) -> Integer
      def submit(task)
        id = @next
        @next += 1
        @submitted += 1
        @queued << task
        @ids << id
        @since << @now
        id
      end

      #: (Integer) -> void
      def cancel(id)
        @cancels << id
        at = @ids.index(id)
        return if at.nil?
        task = @queued[at]
        @queued.delete_at(at)
        @ids.delete_at(at)
        @since.delete_at(at)
        begin
          task.abandon
        rescue StandardError, ScriptError, SystemStackError
          nil
        end
        nil
      end

      # The queued tasks, with the time each was submitted.
      # @rbs skip
      def running
        list = []
        i = 0
        while i < @queued.length
          list << Domain::RunningTask.new(id: @ids[i], owner: @queued[i].owner, task_label: @queued[i].label, submitted_at: @since[i])
          i += 1
        end
        list
      end

      # How many tasks wait for a tick.
      #: () -> Integer
      def pending
        @queued.length
      end

      #: () -> void
      def pass
        @passes += 1
        nil
      end

      # @rbs io: IO
      def wait_readable(io)
        nil
      end

      # @rbs io: IO
      def read_all(io)
        ""
      end

      # Reads what the handle holds without waiting, up to its end or more
      # than limit bytes: the text, or nil when it has more to give later,
      # the seconds having passed at once.
      # @rbs io: IO
      # @rbs limit: Integer
      # @rbs seconds: Float
      def read_within(io, limit, seconds)
        out = +""
        while out.bytesize <= limit
          chunk = io.read_nonblock(16384, exception: false)
          return out.force_encoding(Encoding::UTF_8) if chunk.nil?
          return nil unless chunk.is_a?(String)
          out << chunk
        end
        out.force_encoding(Encoding::UTF_8)
      end

      #: (Float) -> void
      def sleep(seconds)
        nil
      end

      # @rbs timeout: Float
      def tick(timeout)
        @ticks << timeout
        while @queued.length > 0
          task = @queued.shift
          @ids.shift
          @since.shift
          task.apply(task.run.to_s)
          @applied = true if task.redraw?
        end
        timeout
      end

      # @rbs skip
      def take_applied
        taken = @applied
        @applied = false
        taken
      end

      # @rbs skip
      def overrun
        0.0
      end
    end
  end
end
