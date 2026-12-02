module Carat
  module Drivers
    # A task the fiber runner holds: its id, the fiber that runs it, whether
    # it is ready to run or parked, and the handle it is parked on.
    class FiberTask < Struct.new(:id, :fiber, :state, :io, keyword_init: true)
      # @rbs @id: Integer
      # @rbs @fiber: Fiber
      # @rbs @state: Integer
      # @rbs @io: IO?

      # The task runs at the next tick.
      READY = 0
      # The task waits for its handle to be readable.
      PARKED = 1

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

      # Makes the task ready to run again.
      #: () -> void
      def wake
        self.io = nil
        self.state = READY
      end
    end
  end
end
