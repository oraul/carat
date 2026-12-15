require_relative "../domain/pacer"
require_relative "../ports/async_port"

module Carat
  module Adapters
    # The pacer of a rebuild of the reading view that is formatted in
    # slices: every SLICE laps, a source line read, a row wrapped, or a row
    # tokenized, it parks the task at the async port's pass, so the editor
    # reads the keys that wait before the next slice runs. A slice is sized
    # to a few milliseconds of work, far under the runner's overrun limit.
    class ReadingPacer < Domain::Pacer
      SLICE = 200
      private_constant :SLICE

      # @rbs @tasks: Ports::AsyncPort
      # @rbs @laps: Integer
      # @rbs @slices: Integer

      # How many times the pacer parked the task.
      attr_reader :slices #: Integer

      #: (tasks: Ports::AsyncPort) -> void
      def initialize(tasks:)
        @tasks = tasks
        @laps = 0
        @slices = 0
      end

      # Counts the lap and parks the task at every SLICE-th.
      #: () -> void
      def lap
        @laps += 1
        return nil if @laps < SLICE
        @laps = 0
        @slices += 1
        @tasks.pass
        nil
      end
    end
  end
end
