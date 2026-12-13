require_relative "../../domain/editor_state"
require_relative "../../domain/completion_menu"
require_relative "../../domain/display_width"
require_relative "../../domain/icons"
require_relative "../../domain/highlight"
require_relative "../../domain/syntax_line"
require_relative "../../domain/syntax_lines"
require_relative "../../domain/border_style"
require_relative "../../domain/buffer"
require_relative "../../domain/window"
require_relative "../../domain/float_spec"
require_relative "../../domain/float_window"
require_relative "../windows/open_float"
require_relative "../windows/close_float"
require_relative "close_completion"

module Carat
  module UseCases
    # Opens the completion popup's float under the word (above it when
    # fewer rows are free below than it needs and more above, the rows
    # counted as a hover counts them: its box ends on rows - 3 at most, so
    # it never covers the status bar, and it is cut to them), replacing the one it shows: one row per
    # match of the menu, each the kind's icon, the label, and the detail
    # on the right, at most MAX_ROWS rows shown, the menu's selected row
    # selected and scrolled into view. The float is framed (a border as
    # option.winborder draws it) and barred, so a row is the shared inset
    # of every list float: the border at b, the padding at b+1, the bar
    # of the selected row at b+2, a space, the kind's icon at b+4, a space,
    # and the label at b+6, which is the word's column, so b is the word's
    # column less 6 (the icon one cell wide), never under 1 beside a
    # border: the label shifts right there. typed_width is the display
    # width of the typed part, so the labels stand under the word.
    # ShowCompletion and CompleteWord call it; a float that cannot open
    # closes the popup.
    class OpenCompletionPopup
      MAX_ROWS = 10
      LABEL_WIDTH = 40
      DETAIL_WIDTH = 30
      OWNER = ":completion"
      LEAD = "  "
      Z = 1000
      private_constant :MAX_ROWS, :LABEL_WIDTH, :DETAIL_WIDTH, :OWNER, :LEAD, :Z

      attr_reader :menu #: Domain::CompletionMenu
      attr_reader :open_float #: OpenFloat
      attr_reader :close_float #: CloseFloat
      attr_reader :close_completion #: CloseCompletion

      #: (menu: Domain::CompletionMenu, open_float: OpenFloat, close_float: CloseFloat, close_completion: CloseCompletion) -> void
      def initialize(menu:, open_float:, close_float:, close_completion:)
        @menu = menu
        @open_float = open_float
        @close_float = close_float
        @close_completion = close_completion
      end

      # Replaces the popup's float with one showing the matches.
      #: (Domain::EditorState, Integer) -> void
      def call(state, typed_width)
        menu = @menu
        @close_float.call(state, menu.float_id) if menu.showing?
        menu.float_id = 0
        set = state.options.icons
        styles = Domain::SyntaxLines.new
        lines = rows(menu, set, styles)
        width = Domain::DisplayWidth.text_width(lines[0].to_s, 0)
        edge = Domain::BorderStyle.edged?(state.options.winborder) ? 1 : 0
        window = state.tab.layout_window
        screen_row = window.row + window.row_offset(window.cursor.row)
        below = state.screen_rows - 3 - 2 * edge - screen_row
        above = screen_row - 2 * edge
        height = lines.length > MAX_ROWS ? MAX_ROWS : lines.length
        up = below < height && above > below
        room = up ? above : below
        height = room if height > room
        height = 1 if height < 1
        icon = Domain::DisplayWidth.text_width(Domain::Icons.glyph("kind_text", set), 0)
        cursor_col = window.col + window.gutter_width(state.options) + Domain::DisplayWidth.column(window.buffer.line(window.cursor.row), window.cursor.col, state.options.tab_width) - window.left
        col = -typed_width - icon - 1 - LEAD.length - Domain::FloatWindow::PAD - edge
        col = edge - cursor_col if cursor_col + col < edge
        spec = Domain::FloatSpec.new(anchor: "cursor", row: up ? -height - 2 * edge : 1, col: col, height: height, width: width, border: true, title: "", z: Z)
        buffer = Domain::Buffer.new(lines: lines, path: nil, line_ending: "\n")
        buffer.owner = OWNER
        buffer.styles = styles unless styles.empty?
        float = Domain::FloatWindow.new(window: Domain::Window.new(buffer: buffer), spec: spec)
        selected = menu.selected
        float.selected = selected
        float.barred = true
        if @open_float.call(state, float, false).ok
          menu.float_id = float.id
          float.window.cursor.move_to(selected, 0) if selected > 0
        else
          @close_completion.call(state)
        end
        nil
      end

      private

      # One row per match: LEAD, the kind's icon, " ", the label padded to
      # the label column, then two spaces and the detail padded to its
      # column when any match has a detail. The styles get one entry per
      # row when a match has a detail: the detail's characters in
      # PmenuExtra, the dim group (the painter draws it in its selected
      # form on the selected row).
      #: (Domain::CompletionMenu, String, Domain::SyntaxLines) -> Array[String]
      def rows(menu, set, styles)
        matches = menu.matches
        label_width = 0
        detail_width = 0
        i = 0
        while i < matches.length
          item = menu.candidates.at(matches[i])
          w = Domain::DisplayWidth.text_width(item.label, 0)
          label_width = w if w > label_width
          w = Domain::DisplayWidth.text_width(item.detail, 0)
          detail_width = w if w > detail_width
          i += 1
        end
        label_width = LABEL_WIDTH if label_width > LABEL_WIDTH
        detail_width = DETAIL_WIDTH if detail_width > DETAIL_WIDTH
        out = [""]
        out.clear
        i = 0
        while i < matches.length
          item = menu.candidates.at(matches[i])
          row = +LEAD
          row << Domain::Icons.glyph(item.icon_name, set)
          row << " "
          row << Domain::DisplayWidth.fit(item.label, label_width)
          tokens = Array.new(0, 0)
          if detail_width > 0
            row << "  "
            from = glyph_count(row)
            row << Domain::DisplayWidth.fit(item.detail, detail_width)
            if !item.detail.empty?
              tokens << from
              tokens << glyph_count(Domain::DisplayWidth.cut(item.detail, detail_width))
              tokens << Domain::Highlight::POPUP_MENU_EXTRA
            end
          end
          out << row
          styles.add(Domain::SyntaxLine.new(text: row, start: 0, tokens: tokens, end_state: 0)) if detail_width > 0
          i += 1
        end
        out
      end

      # The characters of text: the bytes that start one.
      #: (String) -> Integer
      def glyph_count(text)
        count = 0
        i = 0
        while i < text.bytesize
          count += 1 if (text.getbyte(i).to_i & 0xC0) != 0x80
          i += 1
        end
        count
      end
    end
  end
end
