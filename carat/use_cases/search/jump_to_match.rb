require_relative "../../domain/editor_state"
require_relative "../../domain/command"
require_relative "../outcome"
require_relative "find_match"
require_relative "../../domain/search"
require_relative "../../domain/search_budget"

module Carat
  module UseCases
    # A search command outside an operator: the cursor moves to the start
    # of the match FindMatch found, a match at the end of a line resting
    # on its last character outside the visual modes, and the hit's
    # message is shown, as an error when there was no match. The echo of
    # the pattern is output the message history does not keep; the wrap
    # message and an error are kept. A match
    # found records the position left in the jump list. In a visual
    # mode the moved cursor extends the selection. In a reading view the
    # match's place among the matches is counted too, under a search
    # budget of its own, for the command line to show (LastSearch#tallied);
    # anywhere else, and after a search that finds nothing, no count stands.
    class JumpToMatch
      # @rbs @find_match: FindMatch
      # @rbs @last_search: Domain::LastSearch
      # @rbs @budget: Domain::SearchBudget

      #: (find_match: FindMatch, last_search: Domain::LastSearch) -> void
      def initialize(find_match:, last_search:)
        @find_match = find_match
        @last_search = last_search
        @budget = Domain::SearchBudget.new(left: Domain::SearchBudget::SEARCH)
      end

      #: (Domain::EditorState, Domain::Command) -> Outcome
      def call(state, command)
        hit = @find_match.call(state, command)
        last = @last_search
        unless hit.found?
          last.clear_tally
          return Outcome.failure(hit.message)
        end
        state.window.record_jump
        state.cursor.move_to(hit.row, state.clamp_col(hit.row, hit.col))
        tally(state, last)
        return Outcome.success(hit.message) if hit.wrapped
        state.show_output(hit.message)
        Outcome.none
      end

      private

      # Counts the matches of the last pattern in a reading view or a log
      # view and notes the place of the cursor's, or notes none.
      #: (Domain::EditorState, Domain::LastSearch) -> void
      def tally(state, last)
        buffer = state.buffer
        cursor = state.cursor
        placed = [0, 0]
        if buffer.counted?
          @budget.reset(Domain::SearchBudget::SEARCH)
          placed = Domain::Search.tally(buffer, last.compiled, cursor.row, cursor.col, @budget)
        end
        if placed[1] > 0
          last.tallied(cursor.row, cursor.col, placed[0], placed[1])
        else
          last.clear_tally
        end
        nil
      end
    end
  end
end
