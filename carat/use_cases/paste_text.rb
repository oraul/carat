require_relative "../domain/editor_state"
require_relative "../domain/operators"
require_relative "../domain/register_entry"
require_relative "../domain/position"
require_relative "../domain/mode"
require_relative "../domain/buffer_feed"
require_relative "../ports/clock_port"
require_relative "visual/replace_selection"

module Carat
  module UseCases
    # The text of a paste in a mode that takes no typed text. In normal mode
    # it is put after the cursor as a charwise put is, a pasted newline
    # breaking the line there, as one undo step, the cursor on the last
    # character put (at the start of the line after a final newline). In a
    # visual mode it replaces the selection as P does, which ends the mode
    # and leaves every register alone. It is text, never keys, so no
    # command runs; the other modes ignore it, and a locked buffer refuses
    # it as it refuses an edit. HandleKey gathers the
    # text of the pasted characters one read held and puts it here once.
    class PasteText
      attr_reader :replace_selection #: ReplaceSelection
      attr_reader :clock #: Ports::ClockPort
      attr_reader :feed #: Domain::BufferFeed

      #: (replace_selection: ReplaceSelection, clock: Ports::ClockPort, feed: Domain::BufferFeed) -> void
      def initialize(replace_selection:, clock:, feed:)
        @replace_selection = replace_selection
        @clock = clock
        @feed = feed
      end

      #: (Domain::EditorState, String) -> void
      def call(state, text)
        visual = Domain::Mode.visual?(state.mode)
        return unless visual || state.mode == Domain::Mode::NORMAL
        buffer = state.buffer
        if buffer.locked?
          state.end_visual if visual
          state.show(buffer.locked, false)
          return
        end
        @feed.now = @clock.now
        before = state.cursor.position
        buffer.commit_transaction(before) if buffer.transaction_open? && state.normal_depth == 0
        opened = buffer.begin_transaction(before)
        if visual
          @replace_selection.call(state, state.end_visual, Domain::RegisterEntry.charwise(text), 1, true)
        else
          put_after(state, text)
        end
        buffer.commit_transaction(state.cursor.position) if opened
      end

      private

      # The text after the cursor, which ends on the last character put.
      #: (Domain::EditorState, String) -> void
      def put_after(state, text)
        buffer = state.buffer
        start = Domain::Operators.put(buffer, state.cursor.position, Domain::RegisterEntry.charwise(text), 1, true)
        last = text.rindex("\n")
        if last.nil?
          state.cursor.move_to(start.row, state.clamp_col(start.row, start.col))
          return
        end
        row = start.row + breaks(text)
        col = text.length - last - 2
        col = 0 if col < 0
        state.cursor.move_to(row, state.clamp_col(row, col))
      end

      # The newlines in the text.
      #: (String) -> Integer
      def breaks(text)
        n = 0
        at = text.index("\n")
        while !at.nil?
          n += 1
          at = text.index("\n", at + 1)
        end
        n
      end
    end
  end
end
