require_relative "../../domain/editor_state"
require_relative "../../domain/buffer"
require_relative "../../domain/definition_request"
require_relative "../../domain/docs_text"
require_relative "../../domain/highlight"
require_relative "../../domain/keymap"
require_relative "../outcome"
require_relative "../windows/close_float"
require_relative "../definitions/open_definition_float"

module Carat
  module UseCases
    # gO of a reading view (docs.outline): opens the pick list, the entered
    # float of the definitions, over a scratch buffer of one row per
    # heading of the view in order, a heading of level one or two at the
    # edge and a deeper one indented two cells for each level below two,
    # the indented rows in the dim group, titled Outline, its cursor on the
    # heading the view's cursor is under (the first when the cursor is above
    # them all). The view's heading rows go to DefinitionRequest#outline_rows
    # for ChooseDefinition, and an older pick list closes. A view with no
    # heading answers a dim message, and any other buffer is refused.
    class ShowOutline
      NOT_READING = "Not a reading view"
      NO_HEADINGS = "No headings"
      TITLE = "Outline"
      private_constant :NOT_READING, :NO_HEADINGS, :TITLE

      attr_reader :definition #: Domain::DefinitionRequest
      attr_reader :close_float #: CloseFloat
      attr_reader :open_definition_float #: OpenDefinitionFloat
      attr_reader :pick_keymap #: Domain::Keymap

      #: (definition: Domain::DefinitionRequest, close_float: CloseFloat, open_definition_float: OpenDefinitionFloat, pick_keymap: Domain::Keymap) -> void
      def initialize(definition:, close_float:, open_definition_float:, pick_keymap:)
        @definition = definition
        @close_float = close_float
        @open_definition_float = open_definition_float
        @pick_keymap = pick_keymap
      end

      #: (Domain::EditorState) -> Outcome
      def call(state)
        window = state.window
        view = window.buffer
        return Outcome.failure(NOT_READING) unless view.reading?
        rows = heading_rows(view)
        return Outcome.success(NO_HEADINGS) if rows.empty?
        close_older(state)
        buffer = list(view, rows)
        definition = @definition
        id = @open_definition_float.call(state, buffer, TITLE, true)
        return Outcome.none if id == 0
        definition.pick_id = id
        definition.outline_rows = rows
        floats = state.tab.floats
        floats.at(floats.index_of(id)).window.cursor.move_to(section(rows, window.cursor.row), 0)
        Outcome.none
      end

      private

      # The rows of the view that start a heading, in order.
      #: (Domain::Buffer) -> Array[Integer]
      def heading_rows(view)
        rows = [0]
        rows.clear
        row = 0
        while row < view.levels.length && row < view.line_count
          rows << row if view.levels[row] > 0
          row += 1
        end
        rows
      end

      # The scratch buffer of the list, its styles from a DocsText.
      #: (Domain::Buffer, Array[Integer]) -> Domain::Buffer
      def list(view, rows)
        docs = Domain::DocsText.new
        i = 0
        while i < rows.length
          level = view.levels[rows[i]]
          indent = level > 2 ? (level - 2) * 2 : 0
          text = (" " * indent) + view.outline[rows[i]]
          docs.add_span(i, 0, text.length, Domain::Highlight::MARKUP_MINOR) if indent > 0
          docs.add_row(text, "", 0)
          i += 1
        end
        buffer = Domain::Buffer.from_docs(docs.texts, docs.styles)
        buffer.owner = Domain::DefinitionRequest::OWNER
        buffer.keymap = @pick_keymap
        buffer
      end

      # The index of the last heading at or above row, 0 when row is above
      # them all.
      #: (Array[Integer], Integer) -> Integer
      def section(rows, row)
        found = 0
        i = 0
        while i < rows.length
          found = i if rows[i] <= row
          i += 1
        end
        found
      end

      # Closes the pick list an older answer or outline opened.
      #: (Domain::EditorState) -> void
      def close_older(state)
        definition = @definition
        pick = definition.pick_id
        @close_float.call(state, pick) if pick != 0 && state.tab.floats.index_of(pick) >= 0
        definition.pick_id = 0
      end
    end
  end
end
