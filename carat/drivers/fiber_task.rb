require_relative "../domain/async_task"

module Carat
  module Drivers
    # A task the fiber runner holds: its id, the fiber that runs it, whether
    # it is ready to run, parked on a handle to read (for good, or until a
    # time) or to write, or asleep until a time, and the handle or the time,
    # whether its fiber ran once, and the time it was submitted; a task
    # submitted through the port holds its job and, once its run ended, the
    # result.
    class FiberTask < Struct.new(:id, :fiber, :state, :io, :wake_at, :job, :result, :finished, :started, :since, keyword_init: true)
      # @rbs @id: Integer
      # @rbs @fiber: Fiber
      # @rbs @state: Integer
      # @rbs @io: IO?
      # @rbs @wake_at: Float
      # @rbs @job: Domain::AsyncTask?
      # @rbs @result: String
      # @rbs @finished: bool
      # @rbs @started: bool
      # @rbs @since: Float

      # The task runs at the next tick.
      READY = 0
      # The task waits for its handle to be readable.
      PARKED = 1
      # The task waits for a time.
      SLEEPING = 2
      # The task was cancelled: it is never resumed and delivers nothing.
      CANCELLED = 3
      # The task waits for its handle to be readable, or for a time, the
      # first to come.
      TIMED = 4
      # The task waits for its handle to be writable.
      PARKED_WRITE = 5

      # Whether the task has more to run: false once its fiber ended.
      #: () -> bool
      def alive?
        fiber.alive?
      end

      # Whether the task waits for its handle, for good or until a time.
      #: () -> bool
      def parked?
        state == PARKED || state == TIMED
      end

      # Whether the task waits for its handle to be writable.
      #: () -> bool
      def parked_write?
        state == PARKED_WRITE
      end

      # Whether the task waits for its handle until a time.
      #: () -> bool
      def timed?
        state == TIMED
      end

      # Whether the task waits for a time, asleep or until its deadline.
      #: () -> bool
      def timing?
        state == SLEEPING || state == TIMED
      end

      # Parks the task on the handle; a cancelled task stays cancelled.
      #: (IO) -> void
      def park(handle)
        return if cancelled?
        self.io = handle
        self.state = PARKED
      end

      # Parks the task on the handle until it can be written; a cancelled
      # task stays cancelled.
      #: (IO) -> void
      def park_write(handle)
        return if cancelled?
        self.io = handle
        self.state = PARKED_WRITE
      end

      # Whether the task sleeps until a time.
      #: () -> bool
      def sleeping?
        state == SLEEPING
      end

      # Parks the task on the handle until the time, in the clock's seconds; a
      # cancelled task stays cancelled.
      #: (IO, Float) -> void
      def park_until(handle, time)
        return if cancelled?
        self.io = handle
        self.wake_at = time
        self.state = TIMED
      end

      # Whether the task was cancelled.
      #: () -> bool
      def cancelled?
        state == CANCELLED
      end

      # Stops the task for good.
      #: () -> void
      def cancel
        self.io = nil
        self.state = CANCELLED
      end

      # Whether the task runs at the next tick.
      #: () -> bool
      def ready?
        state == READY
      end

      # Puts the task to sleep until the time, in the clock's seconds; a
      # cancelled task stays cancelled.
      #: (Float) -> void
      def sleep_until(time)
        return if cancelled?
        self.wake_at = time
        self.state = SLEEPING
      end

      # Makes the task ready to run again.
      #: () -> void
      def wake
        self.io = nil
        self.state = READY
      end
    end
  end
end
