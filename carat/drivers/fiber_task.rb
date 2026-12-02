module Carat
  module Drivers
    # A task the fiber runner holds: its id and the fiber that runs it.
    class FiberTask < Struct.new(:id, :fiber, keyword_init: true)
      # @rbs @id: Integer
      # @rbs @fiber: Fiber

      # Whether the task has more to run: false once its fiber ended.
      #: () -> bool
      def alive?
        fiber.alive?
      end
    end
  end
end
