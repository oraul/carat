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

      # The timeout of each tick, in order.
      attr_reader :ticks #: Array[Float]
      # How many tasks were submitted, run or not.
      attr_reader :submitted #: Integer
      # How many times a task parked at pass.
      attr_reader :passes #: Integer

      #: () -> void
      def initialize
        @queued = []
        @ids = []
        @ticks = []
        @next = 1
        @applied = false
        @submitted = 0
        @passes = 0
      end

      # @rbs task: Domain::AsyncTask
      def submit(task)
        id = @next
        @next += 1
        @submitted += 1
        @queued << task
        @ids << id
        id
      end

      #: (Integer) -> void
      def cancel(id)
        at = @ids.index(id)
        return if at.nil?
        @queued.delete_at(at)
        @ids.delete_at(at)
      end

      # How many tasks wait for a tick.
      #: () -> Integer
      def pending
        @queued.length
      end

      #: () -> void
      def pass
        @passes += 1
      end

      # @rbs io: IO
      def wait_readable(io)
      end

      # @rbs io: IO
      def read_all(io)
        ""
      end

      #: (Float) -> void
      def sleep(seconds)
      end

      # @rbs timeout: Float
      def tick(timeout)
        @ticks << timeout
        while @queued.length > 0
          task = @queued.shift
          @ids.shift
          task.apply(task.run)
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
