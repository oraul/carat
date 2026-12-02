module Carat
  module Drivers
    # A task the fiber runner holds: its id, the fiber that runs it, whether
    # it is ready to run, parked on a handle, or asleep until a time, and the
    # handle or the time.
    class FiberTask < Struct.new(:id, :fiber, :state, :io, :wake_at, keyword_init: true)
      # @rbs @id: Integer
      # @rbs @fiber: Fiber
      # @rbs @state: Integer
      # @rbs @io: IO?
      # @rbs @wake_at: Float

      # The task runs at the next tick.
      READY = 0
      # The task waits for its handle to be readable.
      PARKED = 1
      # The task waits for a time.
      SLEEPING = 2

      # Whether the task has more to run: false once its fiber ended.
      #: () -> bool
      def alive?
        fiber.alive?
      end

      # Whether the task waits for its handle.
      #: () -> bool
      def parked?
        state == PARKED
      end

      # Parks the task on the handle.
      #: (IO) -> void
      def park(handle)
        self.io = handle
        self.state = PARKED
      end

      # Whether the task waits for a time.
      #: () -> bool
      def sleeping?
        state == SLEEPING
      end

      # Whether the task runs at the next tick.
      #: () -> bool
      def ready?
        state == READY
      end

      # Puts the task to sleep until the time, in the clock's seconds.
      #: (Float) -> void
      def sleep_until(time)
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
