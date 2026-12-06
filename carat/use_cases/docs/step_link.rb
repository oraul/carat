require_relative "../../domain/editor_state"
require_relative "../outcome"

module Carat
  module UseCases
    # ]l and [l of a reading view (docs.next_link and docs.prev_link): moves
    # the cursor to the first cell of the next or the previous link, count
    # times and stopping at the last or the first link; nothing moves, with
    # no message, when no link is left that way. A link wrapped onto more
    # rows is one stop, and a footnote's mark is none. Any other buffer is
    # refused with a message.
    class StepLink
      NOT_READING = "Not a reading view"
      private_constant :NOT_READING

      # count is the number of links to step, negative backward.
      #: (Domain::EditorState, Integer) -> Outcome
      def call(state, count)
        window = state.window
        view = window.buffer
        return Outcome.failure(NOT_READING) unless view.reading?
        links = view.links
        left = count < 0 ? -count : count
        row = window.cursor.row
        col = window.cursor.col
        moved = false
        while left > 0
          found = count < 0 ? links.before(row, col) : links.after(row, col)
          break if found < 0
          row = links.row(found)
          col = links.start(found)
          moved = true
          left -= 1
        end
        window.cursor.move_to(row, col) if moved
        Outcome.none
      end
    end
  end
end
