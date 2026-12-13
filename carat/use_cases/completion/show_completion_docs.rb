require_relative "../../domain/editor_state"
require_relative "../../domain/completion_menu"
require_relative "../../domain/markdown_text"
require_relative "../../domain/pacer"
require_relative "../../domain/docs_surface"
require_relative "../../domain/display_width"
require_relative "../../domain/buffer"
require_relative "../../domain/window"
require_relative "../../domain/float_spec"
require_relative "../../domain/float_window"
require_relative "../../domain/border_style"
require_relative "../../ports/completion_port"
require_relative "../windows/open_float"
require_relative "../windows/close_float"
require_relative "../docs/format_docs"

module Carat
  module UseCases
    # Shows the completion popup's selected candidate's documentation in a
    # float beside the popup. ShowCompletion calls it whenever it leaves the
    # popup showing: after a typed character, after any key while the
    # popup shows (so after a selection moved), and at an idle tick when
    # the source's answer or documentation arrived. It asks the source for
    # the candidate's documentation, which also tells a source that asks a
    # server which candidate is picked; with none the float closes. When
    # the float shows that candidate's same text beside the same popup it
    # stays, so moving the selection costs one comparison. Otherwise the
    # float is replaced: the text read as rows with their markup styles
    # (FormatDocs, kept on the float's buffer) at most WIDTH cells wide,
    # in a pane as tall as the popup, at its rows, whose left border is the
    # popup's right border (the two frames share it, which the painter
    # draws with tees), its text at the joint + 2, under the popup. The
    # pane is drawn only when MIN_CELLS cells fit between the joint and
    # the last column but one, always on the popup's right and never on
    # its left, and its text is cut to what fits. CloseCompletion closes
    # it with the popup.
    class ShowCompletionDocs
      WIDTH = 60
      MIN_CELLS = 24
      OWNER = ":completion_docs"
      Z = 999
      private_constant :WIDTH, :MIN_CELLS, :OWNER, :Z

      attr_reader :menu #: Domain::CompletionMenu
      attr_reader :source #: Ports::CompletionPort
      attr_reader :open_float #: OpenFloat
      attr_reader :close_float #: CloseFloat
      attr_reader :format_docs #: FormatDocs

      #: (menu: Domain::CompletionMenu, source: Ports::CompletionPort, open_float: OpenFloat, close_float: CloseFloat, format_docs: FormatDocs) -> void
      def initialize(menu:, source:, open_float:, close_float:, format_docs:)
        @menu = menu
        @source = source
        @open_float = open_float
        @close_float = close_float
        @format_docs = format_docs
      end

      #: (Domain::EditorState) -> void
      def call(state)
        menu = @menu
        floats = state.tab.floats
        shown = floats.index_of(menu.float_id)
        if shown < 0 || menu.selected >= menu.matches.length
          close(state, menu)
          return
        end
        index = menu.chosen_index
        text = @source.documentation(menu.origin, index).to_s
        if text.empty?
          close(state, menu)
          return
        end
        return if menu.docs_float_id != 0 && menu.docs_index == index && menu.docs_beside == menu.float_id && floats.index_of(menu.docs_float_id) >= 0 && menu.docs_text == text
        popup = floats.at(shown).spec
        close(state, menu)
        open_beside(state, menu, popup, index, text)
      end

      private

      # Closes the documentation float, if one shows.
      #: (Domain::EditorState, Domain::CompletionMenu) -> void
      def close(state, menu)
        @close_float.call(state, menu.docs_float_id) if menu.docs_float_id != 0
        menu.forget_docs
      end

      # Opens the float of the text beside the popup's spec, joined on the
      # popup's right border, or none when MIN_CELLS cells do not fit.
      #: (Domain::EditorState, Domain::CompletionMenu, Domain::FloatSpec, Integer, String) -> void
      def open_beside(state, menu, popup, index, text)
        window = state.tab.layout_window
        cursor = window.cursor
        options = state.options
        cursor_col = window.col + window.gutter_width(options) + Domain::DisplayWidth.column(window.buffer.line(cursor.row), cursor.col, options.tab_width) - window.left
        edge = Domain::BorderStyle.edged?(options.winborder) ? 1 : 0
        col = popup.col + popup.width + 2 * (Domain::FloatWindow::PAD + edge) - edge
        cells = state.screen_cols - 2 - cursor_col - col
        return if cells < MIN_CELLS
        room = cells - 2 * Domain::FloatWindow::PAD - edge
        wanted = room > WIDTH ? WIDTH : room
        docs = @format_docs.call(state, text, Domain::MarkdownText::RAW_LIMIT, Domain::MarkdownText::ROW_LIMIT, Domain::DocsSurface.float(wanted), Domain::Pacer::NONE)
        rows = docs.texts
        return if rows.empty?
        width = 1
        i = 0
        while i < rows.length
          w = Domain::DisplayWidth.text_width(rows[i], 0)
          width = w if w > width
          i += 1
        end
        spec = Domain::FloatSpec.new(anchor: "cursor", row: popup.row, col: col, height: popup.height, width: width, border: edge > 0, title: "", z: Z)
        buffer = Domain::Buffer.from_docs(rows, docs.styles)
        buffer.owner = OWNER
        float = Domain::FloatWindow.new(window: Domain::Window.new(buffer: buffer), spec: spec)
        return unless @open_float.call(state, float, false).ok
        menu.docs_float_id = float.id
        menu.docs_index = index
        menu.docs_text = text
        menu.docs_beside = menu.float_id
      end
    end
  end
end
