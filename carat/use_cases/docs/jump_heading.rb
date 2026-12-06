require_relative "../../domain/editor_state"
require_relative "../outcome"
require_relative "land_on_heading"

module Carat
  module UseCases
    # ]] and [[ of a reading view (docs.next_heading and docs.prev_heading):
    # moves the cursor to the next or the previous heading of level one to
    # three (the minor headings are no stops) through LandOnHeading, count
    # times and stopping at the last or first heading; nothing moves, with
    # no message, when no heading is left that way. Any other buffer is
    # refused with a message.
    class JumpHeading
      NOT_READING = "Not a reading view"
      DEEPEST = 3
      private_constant :NOT_READING, :DEEPEST

      attr_reader :land_on_heading #: LandOnHeading

      #: (land_on_heading: LandOnHeading) -> void
      def initialize(land_on_heading:)
        @land_on_heading = land_on_heading
      end

      # count is the number of headings to step, negative backward.
      #: (Domain::EditorState, Integer) -> Outcome
      def call(state, count)
        window = state.window
        view = window.buffer
        return Outcome.failure(NOT_READING) unless view.reading?
        way = count < 0 ? -1 : 1
        left = count < 0 ? -count : count
        row = window.cursor.row
        found = -1
        while left > 0
          next_row = stop(view.levels, row, way)
          break if next_row < 0
          row = next_row
          found = next_row
          left -= 1
        end
        @land_on_heading.call(window, found) if found >= 0
        Outcome.none
      end

      private

      # The row of the first heading of level one to DEEPEST after row, or
      # before it when way is -1, -1 for none.
      #: (Array[Integer], Integer, Integer) -> Integer
      def stop(levels, row, way)
        i = row + way
        while i >= 0 && i < levels.length
          level = levels[i]
          return i if level >= 1 && level <= DEEPEST
          i += way
        end
        -1
      end
    end
  end
end
