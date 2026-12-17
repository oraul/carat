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
      # @rbs @failure: String
      # @rbs @report: String
      # @rbs @cleared: Integer
      # @rbs @now: Float

      # The timeout of each tick, in order.
      attr_reader :ticks #: Array[Float]
      # How many tasks were submitted, run or not.
      attr_reader :submitted #: Integer
      # How many times a task parked at pass.
      attr_reader :passes #: Integer
      # The id of every cancel asked, in order, one of a task that already
      # ended too, as a test reads what the code under test cancelled.
      attr_reader :cancels #: Array[Integer]
      # The tasks that wait for a tick, in submission order, as a test reads
      # what the code under test submitted.
      attr_reader :queued #: Array[Domain::AsyncTask]
      # How many times clear_report was asked.
      attr_reader :cleared #: Integer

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
        @failure = Ports::AsyncPort::NO_FAILURE
        @report = ""
        @cleared = 0
        @now = 0.0
      end

      # The time a task submitted from now on is stamped with; a test sets
      # it. Not a writer called now=, a name BufferFeed holds: every compile
      # that holds the name compiled this one, whose parameter no call of the
      # compile bound (docs/spinel-notes.md).
      #: (Float) -> void
      def stamp_at(time)
        @now = time
        nil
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

      #: (IO) -> void
      def wait_readable(io)
        nil
      end

      #: (IO) -> void
      def wait_writable(io)
        nil
      end

      # False: the double parks nothing, so a write that would wait gives up.
      #: () -> bool
      def in_task?
        false
      end

      #: (IO) -> String
      def read_all(io)
        ""
      end

      # Reads what the handle holds without waiting, up to its end or more
      # than limit bytes: the text, or nil when it has more to give later,
      # the seconds having passed at once.
      #: (IO, Integer, Float) -> String?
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

      #: (Float) -> Float
      def tick(timeout)
        @ticks << timeout
        while @queued.length > 0
          task = @queued.shift
          @ids.shift
          @since.shift
          # The queue held one, so this never breaks; it types the task as
          # present, and the dispatch of run then has no nil receiver branch.
          break if task.nil?
          task.apply(task.run.to_s)
          @applied = true if task.redraw?
        end
        timeout
      end

      #: () -> bool
      def take_applied
        taken = @applied
        @applied = false
        taken
      end

      # What the next take_failure answers, set by a test as a failed task
      # would; the double runs no task that fails by itself.
      #: (String) -> void
      def fail_with(text)
        @failure = text
        nil
      end

      # The text a test set with fail_with, once, "" when none.
      #: () -> String
      def take_failure
        text = @failure
        @failure = Ports::AsyncPort::NO_FAILURE
        text
      end

      # What the next report answers, set by a test as the listing of a
      # port that ran tasks; the double lists none by itself.
      #: (String) -> void
      def report_with(text)
        @report = text
        nil
      end

      # The text a test set with report_with, "" when none.
      #: () -> String
      def report
        @report
      end

      # Forgets the text a test set and counts the call, answering whether
      # there was a text.
      #: () -> bool
      def clear_report
        had = !@report.empty?
        @report = ""
        @cleared += 1
        had
      end

      #: () -> Float
      def overrun
        0.0
      end
    end
  end
end
