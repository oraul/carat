require_relative "../../domain/editor_state"
require_relative "../../domain/command"
require_relative "../../domain/last_change"
require_relative "../../domain/mode"
require_relative "../outcome"
require_relative "toggle_reading"

module Carat
  module UseCases
    # i, a, and o of a reading view (docs.edit_source, docs.edit_source_after,
    # and docs.edit_source_below): leaves the view through ToggleReading,
    # which puts the cursor on the source line of the view's cursor row, and
    # enters insert mode there as InsertModeHandler does, before the
    # cursor, after it, or on a new line below the line (the line's indent
    # taken when autoindent is on, below a closed fold's last row). The
    # insert session is one undo step, a transaction left open for
    # LeaveInsert to close, and the dot command's last change, so "." repeats
    # the insert as the normal-mode key does. Any other buffer is refused
    # with a message, and a toggle that fails answers its refusal with the
    # view left as it was.
    class EditReadingSource
      NOT_READING = "Not a reading view"
      private_constant :NOT_READING

      attr_reader :toggle_reading #: ToggleReading
      attr_reader :last_change #: Domain::LastChange

      #: (toggle_reading: ToggleReading, last_change: Domain::LastChange) -> void
      def initialize(toggle_reading:, last_change:)
        @toggle_reading = toggle_reading
        @last_change = last_change
      end

      # where is :before, :after, or :below.
      #: (Domain::EditorState, Symbol) -> Outcome
      def call(state, where)
        return Outcome.failure(NOT_READING) unless state.buffer.reading?
        left = @toggle_reading.call(state)
        return left unless left.ok
        buffer = state.buffer
        cursor = state.cursor
        buffer.begin_transaction(cursor.position)
        open_at(state, buffer, where)
        state.mode = Domain::Mode::INSERT
        remember(where)
        Outcome.none
      end

      private

      # Puts the cursor where the insert starts: past the character after
      # it, or on a new line below with the indent.
      #: (Domain::EditorState, Domain::Buffer, Symbol) -> void
      def open_at(state, buffer, where)
        cursor = state.cursor
        if where == :after
          cursor.move_to(cursor.row, cursor.col + 1) if cursor.col < state.current_line.length
        elsif where == :below
          row = state.window.folds.last_row(cursor.row)
          indent = state.options.autoindent ? buffer.indent_of(row) : ""
          buffer.set_lines(row + 1, row + 1, [indent])
          cursor.move_to(row + 1, indent.length)
        end
      end

      # Starts the dot command's last change as the normal-mode key of the
      # same place, and its insert session.
      #: (Symbol) -> void
      def remember(where)
        last = @last_change
        return if last.replaying
        name = "mode.insert"
        name = "mode.insert_after" if where == :after
        name = "mode.insert_open_below" if where == :below
        last.start(Domain::Command.plain(name))
        last.begin_session
      end
    end
  end
end
