require_relative "../domain/editor_state"
require_relative "../domain/frame"
require_relative "../domain/text_lines"
require_relative "../domain/highlight"
require_relative "../domain/display_width"
require_relative "../domain/decoded_line"
require_relative "../domain/line_cache"
require_relative "../domain/syntax_line"
require_relative "../domain/layout"
require_relative "../domain/selection"
require_relative "../domain/input_state"
require_relative "../domain/plugin_ui"
require_relative "../domain/command_grammar"
require_relative "../domain/last_search"
require_relative "../domain/search_prompt"
require_relative "../domain/palette"
require_relative "../domain/search"
require_relative "../domain/search_budget"
require_relative "../domain/search_pattern"
require_relative "../domain/start_screen"
require_relative "painted_rows"
require_relative "indent_guides"
require_relative "whitespace_marks"
require_relative "status_bar"
require_relative "tab_bar"
require_relative "winbar"
require_relative "line_painter"
require_relative "float_painter"
require_relative "../domain/motions"
require_relative "../domain/slot"
require_relative "../domain/container_listener"

module Carat
  module Adapters
    # Draws the editor state into a Frame, reading the state and changing
    # nothing in it: ArrangeView has already laid out the windows and
    # scrolled them for the screen size the state holds. The frame shows
    # the buffer tabs on the top row when two file buffers are listed or
    # two tab pages exist (TabBar), every window of the current tab page
    # in its rectangle (sign column, line number gutter, text with tabs
    # expanded and unprintable code points as markers, blank rows past the
    # end of the buffer and in a sidebar), a
    # separator row under each window above another and a separator
    # column between windows side by side, both in WinSeparator, except
    # where a sidebar meets the editor: the sidebar is drawn on its
    # darker background (the sidebar layer of the groups), the column
    # between them blank in that layer, and no glyph, unless the terminal
    # shows no background change (NO_COLOR, or 16 colors), when the glyph
    # stays as the edge, the one status bar of the current window on the row above the last
    # (StatusBar), each file window's winbar on its first row when the
    # breadcrumbs mode shows them (Winbar), and the message or command
    # line row (a
    # plugin's prompt in place of the colon) with the keys of a pending
    # command at its right edge, ending on the last text column, one cell
    # before the last. In a visual mode the current window draws
    # its selection with the Visual highlight, leaving the cell under the
    # cursor in its own highlight (its token's group or the normal one)
    # so the cursor shows on top. With hlsearch the matches of the last
    # search, or of the pattern a search prompt previews, are drawn in the
    # Search group after the tokens and the previewed match in IncSearch;
    # a frame's matching runs under its own budget and stops highlighting
    # rows when it is spent, and a row records the last search's stamp, 0
    # when nothing is highlighted, so a frame without search does no
    # other work. With cursorline the cursor's row of the current window
    # is lifted onto the cursor-line layer of groups from the window's left
    # edge, the gutter included, to its right edge, its number in
    # CursorLineNr, the layer being an input of the row like its cursor
    # column; in a reading view the cursor's row of a table, a record, or
    # a code band lifts, with it, every non-blank row of that figure drawn
    # from the same source line (the row ruler), but at 16 colors, where
    # the cursor line is an underline, the cursor's row alone. With
    # indentguides a file window's rows (not a plugin's buffer, a float,
    # or the start screen) show IndentGuides after their tokens, the key
    # of a row's guides an input of the row and the guides' settings part
    # of the frame's geometry key. The cursor is placed in the current
    # window, a bar in insert mode and on the command line, an underline in
    # replace mode, and a block otherwise.
    #
    # Two frames are kept and painted in turn, so the one the screen shows
    # stays intact while the other is drawn; they are reallocated only when
    # the size changes. Each keeps a PaintedRows record of what its
    # window rows show, one segment per row and window, so a row is
    # painted only when what it shows differs from what that frame
    # already holds, and is marked dirty when it differs from the frame
    # drawn before. A full-width window whose first visible row moved by
    # less than its height records a scroll, its rows sourced from where
    # they were. The separator rows, the status bar, the tab row, and the
    # message row are painted every time and compared cell by cell. Lines
    # are drawn from the shared line cache, which turns once per frame.
    #
    # A message of several lines is painted over the rows above the
    # message row, its last lines when it is taller than the screen, with
    # the hit-enter line in the message row and the cursor after it; those
    # rows are compared cell by cell like the rest of the chrome, and the
    # frame forgets its layout key and painted rows, so the next frames
    # repaint every window row and are compared in full.
    #
    # The floating windows of the tab page and the notification boxes are
    # painted last (FloatPainter), over the windows, the status bar, and
    # the start screen; the text of a window row and of a float row is
    # painted by LinePainter. A frame keeps the boxes it was painted with,
    # the float painter's key; when they differ from the ones to paint,
    # the frame forgets the window rows the old boxes covered, so those
    # are repainted, and every row a box covers in this frame or in the
    # frame shown is compared cell by cell. A window under any of those
    # boxes records no scroll. With no float in the tab page or either
    # frame none of this runs.
    #
    # While the start screen shows, its frame is painted over the current
    # window's text rows after the windows, and the frame forgets its
    # layout key and painted rows the same way, so the start frames are
    # compared in full and the first frame after them repaints the window.
    class FramePresenter
      SHOWCMD_WIDTH = 10

      # The cells between a line's code and its diagnostic's message, and
      # the code point of the ellipsis that cuts the message.
      DIAGNOSTIC_GAP = 2
      ELLIPSIS = 0x2026
      HIT_ENTER = "Press ENTER or type command to continue"
      # The column chrome text starts on: the command line's prompt, its
      # message, and the glyph of an error; column 0 is left to fills.
      CHROME_EDGE = 1
      PALETTE_PROMPT = Domain::Palette::PROMPT
      FAR = 1 << 30
      # The bar of a selected list row, the code point of the "current" icon
      # in the unicode set, and the group it is drawn in on a sidebar.
      BAR = 0x258E
      BAR_GROUP = Domain::Highlight::POPUP_MENU_MARK_SELECTED + Domain::Highlight::SIDEBAR_LAYER
      # The tokens of a closed fold's row: its text, cut at the label's
      # end, in Folded. One shared value, so the row cache's identity key
      # stays the same from frame to frame.
      FOLD_SYNTAX = Domain::SyntaxLine.new(text: String.new("fold"), start: -1, tokens: [0, FAR, Domain::Highlight::FOLDED], end_state: -1)
      # The code points a frame may read to find the bracket matching the
      # cursor's.
      PAIR_BUDGET = 200_000

      attr_reader :input #: Domain::InputState
      attr_reader :plugin_ui #: Domain::PluginUi
      attr_reader :cache #: Domain::LineCache
      attr_reader :last_search #: Domain::LastSearch
      attr_reader :search_prompt #: Domain::SearchPrompt
      attr_reader :palette #: Domain::Palette
      attr_reader :start_screen #: Domain::StartScreen
      attr_reader :status_bar #: StatusBar
      attr_reader :tab_bar #: TabBar
      attr_reader :winbar #: Winbar
      attr_reader :float_painter #: FloatPainter
      attr_reader :logs #: Domain::ContainerListener::LogViews
      attr_reader :plain #: bool
      attr_reader :basic_colors #: bool

      # @rbs @front: Domain::Frame
      # @rbs @back: Domain::Frame
      # @rbs @front_rows: PaintedRows
      # @rbs @back_rows: PaintedRows
      # @rbs @serial: Integer
      # @rbs @key: Array[Integer]
      # @rbs @chrome: Array[Integer]
      # @rbs @sel_from: Integer
      # @rbs @sel_to: Integer
      # @rbs @sel_end: Integer
      # @rbs @none: Domain::Selection
      # @rbs @no_block: Domain::Block
      # @rbs @budget: Domain::SearchBudget
      # @rbs @span: Domain::SearchHit
      # @rbs @pattern: Domain::SearchPattern
      # @rbs @drawn: Integer
      # @rbs @reading: bool
      # @rbs @figures: Array[bool]
      # @rbs @cursor_col: Integer
      # @rbs @pairing: bool
      # @rbs @pair_budget: Domain::SearchBudget
      # @rbs @pair_a_row: Integer
      # @rbs @pair_a_col: Integer
      # @rbs @pair_b_row: Integer
      # @rbs @pair_b_col: Integer
      # @rbs @pair_here: Integer
      # @rbs @diagnostic: Domain::Diagnostic
      # @rbs @floating: bool
      # @rbs @basic_colors: bool
      # @rbs @repainted: Array[Integer]
      # @rbs @guides: IndentGuides
      # @rbs @guide_row: Integer
      # @rbs @marks: WhitespaceMarks
      # @rbs @lines: LinePainter
      # @rbs @mark_here: bool
      # @rbs @bar: Integer

      #: (logs: Domain::ContainerListener::LogViews, input: Domain::InputState, plugin_ui: Domain::PluginUi, cache: Domain::LineCache, last_search: Domain::LastSearch, search_prompt: Domain::SearchPrompt, palette: Domain::Palette, start_screen: Domain::StartScreen, status_bar: StatusBar, tab_bar: TabBar, winbar: Winbar, float_painter: FloatPainter) -> void
      def initialize(logs:, input:, plugin_ui:, cache:, last_search:, search_prompt:, palette:, start_screen:, status_bar:, tab_bar:, winbar:, float_painter:)
        @logs = logs
        @winbar = winbar
        @float_painter = float_painter
        @plain = false
        @basic_colors = false
        @palette = palette
        @input = input
        @plugin_ui = plugin_ui
        @cache = cache
        @last_search = last_search
        @search_prompt = search_prompt
        @start_screen = start_screen
        @status_bar = status_bar
        @tab_bar = tab_bar
        @budget = Domain::SearchBudget.new(left: Domain::SearchBudget::FRAME)
        @span = Domain::SearchHit.new(row: 0, col: 0)
        @pattern = Domain::SearchPattern.none
        @drawn = 0
        @reading = false
        @figures = Domain::Buffer::NO_FIGURES
        @cursor_col = -1
        @pairing = false
        @pair_budget = Domain::SearchBudget.new(left: PAIR_BUDGET)
        @pair_a_row = -1
        @pair_a_col = -1
        @pair_b_row = -1
        @pair_b_col = -1
        @pair_here = 0
        @diagnostic = Domain::Diagnostic::NONE
        @floating = false
        @repainted = [1]
        @front = Domain::Frame.new(rows: 1, cols: 1)
        @back = Domain::Frame.new(rows: 1, cols: 1)
        @front_rows = PaintedRows.new(rows: 1, slots: 1)
        @back_rows = PaintedRows.new(rows: 1, slots: 1)
        @guides = IndentGuides.new
        @guide_row = -1
        @marks = WhitespaceMarks.new
        @lines = LinePainter.new
        @mark_here = false
        @bar = BAR
        @serial = 0
        @key = []
        @chrome = []
        @sel_from = -1
        @sel_to = -2
        @sel_end = -1
        @none = Domain::Selection.none
        @no_block = Domain::Block.new(top: 0, bottom: -1, left: 1, right: 0, to_end: false)
      end

      #: (Domain::EditorState) -> Domain::Frame
      def call(state)
        rows = state.screen_rows
        cols = state.screen_cols
        ensure_size(rows > 0 ? rows : 1, cols > 0 ? cols : 1)
        return @back if rows <= 0 || cols <= 0
        @cache.turn
        back = @back
        base = @front
        @serial += 1
        back.serial = @serial
        based = base.serial > 0
        back.base_serial = based ? base.serial : -1
        options = state.options
        tabstop = options.tab_width
        @float_painter.configure(options)
        tabline = @tab_bar.showing?(state.tabs.tab_count, options.showtabline) ? 1 : 0
        tab = state.tab
        layout = tab.layout
        ids = layout.leaves
        ensure_slots(rows, ids.length)
        build_key(rows, cols, tabline, tabstop, @guides.configure(options), @marks.configure(options), options.relativenumber ? 1 : 0, @float_painter.dimming?(tab.floats) ? 1 : 0, layout, ids)
        unless same_ints?(@key, back.layout)
          @back_rows.invalidate
          copy_ints(@key, back.layout)
        end
        base_same = based && same_ints?(@key, base.layout)
        floats = tab.floats
        in_float = floats.focused?
        @floating = @float_painter.boxes?(floats) || back.floats.length > 0 || base.floats.length > 0
        full_floats = false
        float_key = @float_painter.key
        if @floating
          @float_painter.build_key(floats, rows, cols, tabline)
          full_floats = !same_ints?(float_key, back.floats) || ids.length > 1 || in_float
          unless same_ints?(float_key, back.floats)
            forget_rows(back.floats, rows)
            copy_ints(float_key, back.floats)
          end
          clear_repainted(rows)
        end
        back.reset_rows
        @chrome.clear

        if tabline == 1
          first = paint_tab_head(back, tab, layout, options.icons)
          @tab_bar.paint(back, state, first, cols)
          @chrome << 0
          @repainted[0] = 1 if @floating
        end
        visual = Domain::Mode.visual?(state.mode)
        @pairing = Domain::Mode.grammar?(state.mode)
        selection = visual ? state.selection : @none
        @drawn = @last_search.drawn(options)
        if @drawn > 0
          @pattern = @last_search.highlighted(options)
          @budget.reset(Domain::SearchBudget::FRAME)
        end
        bar = rows - 2
        i = 0
        while i < ids.length
          id = ids[i]
          current = id == tab.current && !in_float
          paint_window(back, layout.window_at(id), i, current, options, tabstop, bar, current ? selection : @none, cols, base_same)
          i += 1
        end
        ascii = options.icons == "ascii"
        vertical = split_code(options.winborder, ascii, Domain::BorderStyle::VERTICAL)
        @bar = Domain::Icons.glyph("current", ascii ? "ascii" : "unicode").ord
        paint_separators(back, layout, layout.root, vertical, !@plain && !@basic_colors)
        paint_joints(back, layout, layout.root, vertical, split_code(options.winborder, ascii, Domain::BorderStyle::HORIZONTAL), options.winborder, ascii)
        paint_headers(back, tab, options.icons)
        paint_log_heads(back, tab)
        paint_winbars(back, tab, in_float, ascii, vertical)
        if bar >= tabline
          @status_bar.paint(back, bar, cols, state)
          @chrome << bar
          @repainted[bar] = 1 if @floating
        end
        start = @start_screen.showing
        if start
          window = state.window
          @start_screen.paint(back, window.row, window.col, window.height, window.width)
        end
        if @floating
          @float_painter.paint(back, floats, @repainted, tabstop, rows, cols, full_floats || start)
          unless based && same_ints?(float_key, base.floats)
            compare_boxes(back, base, float_key)
            compare_boxes(back, base, base.floats)
          end
        end
        back.blank(rows - 1, 0, cols)
        paint_message(back, rows - 1, cols, state)
        @chrome << rows - 1
        listed = state.mode != Domain::Mode::CMDLINE && state.list_message?
        paint_list(back, state, rows, cols) if listed
        if base_same
          i = 0
          while i < @chrome.length
            row = @chrome[i]
            back.dirty[row] = 1 unless back.same_row?(row, base, row)
            i += 1
          end
        else
          back.mark_all_dirty
        end
        place_cursor(back, state, options, tabstop, visual, rows, cols)
        # The start screen is a reading surface: no cursor stands on it.
        back.cursor_shape = :hidden if start
        if listed
          back.cursor_row = rows - 1
          back.cursor_col = clamp(CHROME_EDGE + HIT_ENTER.length, cols - 1)
          back.cursor_shape = :bar
        end
        if listed || start
          back.layout.clear
          @back_rows.invalidate
        end
        swap
        back
      end

      # The display column where code-point column col of line starts.
      #: (String, Integer, Integer) -> Integer
      def display_col(line, col, tabstop)
        Domain::DisplayWidth.column(line, col, tabstop)
      end

      #: (String, Integer) -> Integer
      def display_width(text, tabstop)
        display_col(text, text.length, tabstop)
      end

      # Whether the terminal has only the 16 basic colors, where a sidebar
      # shows no background change, so the separator glyph stays at its edge
      # and the tab row has no fill.
      #: (bool) -> void
      def basic_colors=(value)
        @basic_colors = value
        @float_painter.basic_colors = value
        @tab_bar.bare = value || @plain
      end

      # Draws the notification boxes and the status bar's progress with
      # ASCII glyphs and no color when plain, as NO_COLOR asks, and the tab
      # row with no fill.
      #: (bool) -> void
      def plain=(value)
        @plain = value
        @tab_bar.bare = value || @basic_colors
        @status_bar.plain = value
        @float_painter.plain = value
      end

      # The split cell after a winbar, unless it is a sidebar's edge: a cell
      # of the sidebar layer, not of the band layer that follows it in the
      # ids. Public for the test of that guard.
      #: (Domain::Frame, Integer, Integer, Integer, bool) -> void
      def paint_split_cell(frame, row, col, vertical, reading)
        return if col >= frame.cols
        hl = frame.hl_at(row, col)
        return if hl >= Domain::Highlight::SIDEBAR_LAYER && hl < Domain::Highlight::BAND_LAYER
        group = reading ? Domain::Highlight::WINDOW_SEPARATOR : Domain::Highlight::WINDOW_SEPARATOR + Domain::Highlight::SIDEBAR_LAYER
        frame.put_code(row, col, vertical, 1, group)
      end

      private

      # Keeps two frames of the size, allocating both anew when it changes;
      # the new ones have no base.
      #: (Integer, Integer) -> void
      def ensure_size(rows, cols)
        return if @back.rows == rows && @back.cols == cols && @front.rows == rows && @front.cols == cols
        @front = Domain::Frame.new(rows: rows, cols: cols)
        @back = Domain::Frame.new(rows: rows, cols: cols)
        @repainted = Array.new(rows, 1)
        slots = @back_rows.slots
        @front_rows = PaintedRows.new(rows: rows, slots: slots)
        @back_rows = PaintedRows.new(rows: rows, slots: slots)
      end

      # Keeps room for a segment per window on every row, allocating the
      # records anew when there are more windows than slots; the frames'
      # layout keys are dropped so neither counts as painted.
      #: (Integer, Integer) -> void
      def ensure_slots(rows, windows)
        return nil if windows <= @back_rows.slots
        slots = @back_rows.slots * 2
        slots = windows if slots < windows
        @front_rows = PaintedRows.new(rows: rows, slots: slots)
        @back_rows = PaintedRows.new(rows: rows, slots: slots)
        @front.layout.clear
        @back.layout.clear
        nil
      end

      #: () -> void
      def swap
        painted = @back
        @back = @front
        @front = painted
        rows = @back_rows
        @back_rows = @front_rows
        @front_rows = rows
      end

      # The geometry a frame is painted with: the size, the tab line, the
      # tabstop, the indent guides' and the whitespace marks' settings,
      # whether numbers are relative, whether a modal float dims the
      # windows (so opening or closing one repaints every window row), and
      # every window's rectangle.
      #: (Integer, Integer, Integer, Integer, Integer, Integer, Integer, Integer, Domain::Layout, Array[Integer]) -> void
      def build_key(rows, cols, tabline, tabstop, guides, marks, relative, dim, layout, ids)
        key = @key
        key.clear
        key << rows
        key << cols
        key << tabline
        key << tabstop
        key << guides
        key << marks
        key << relative
        key << dim
        i = 0
        while i < ids.length
          window = layout.window_at(ids[i])
          key << window.row
          key << window.col
          key << window.height
          key << window.width
          i += 1
        end
      end

      #: (Array[Integer], Array[Integer]) -> bool
      def same_ints?(key, other)
        return false unless other.length == key.length
        i = 0
        while i < key.length
          return false unless other[i] == key[i]
          i += 1
        end
        true
      end

      #: (Array[Integer], Array[Integer]) -> void
      def copy_ints(key, target)
        target.clear
        i = 0
        while i < key.length
          target << key[i]
          i += 1
        end
      end

      # Forgets the window rows the boxes of a key cover.
      #: (Array[Integer], Integer) -> void
      def forget_rows(key, rows)
        b = 0
        while b < FloatPainter.box_count(key)
          top = FloatPainter.box_top(key, b)
          r = top < 0 ? 0 : top
          bottom = FloatPainter.box_bottom(key, b)
          last = bottom > rows ? rows : bottom
          while r < last
            @back_rows.forget(r)
            r += 1
          end
          b += 1
        end
      end

      # Marks dirty each row of a key's boxes whose cells, from the one
      # before the box to the one after it, differ from the base's.
      #: (Domain::Frame, Domain::Frame, Array[Integer]) -> void
      def compare_boxes(frame, base, key)
        b = 0
        while b < FloatPainter.box_count(key)
          top = FloatPainter.box_top(key, b)
          r = top < 0 ? 0 : top
          bottom = FloatPainter.box_bottom(key, b)
          last = bottom > frame.rows ? frame.rows : bottom
          while r < last
            frame.dirty[r] = 1 unless frame.same_cells?(r, FloatPainter.box_left(key, b) - 1, FloatPainter.box_right(key, b) + 1, base)
            r += 1
          end
          b += 1
        end
      end

      # Whether a float box to paint or one of the frame shown meets the
      # rows from top to the row before bottom.
      #: (Integer, Integer) -> bool
      def under_float?(top, bottom)
        FloatPainter.covers?(@float_painter.key, top, bottom) || FloatPainter.covers?(@front.floats, top, bottom)
      end

      #: (Integer) -> void
      def clear_repainted(rows)
        r = 0
        while r < rows
          @repainted[r] = 0
          r += 1
        end
      end

      #: (Integer, Integer) -> Integer
      def clamp(value, max)
        return 0 if value < 0
        value > max ? max : value
      end

      #: (Domain::Frame, Domain::EditorState, Domain::Options, Integer, bool, Integer, Integer) -> void
      def place_cursor(frame, state, options, tabstop, visual, rows, cols)
        if state.mode == Domain::Mode::CMDLINE
          before = state.cmdline
          position = state.cmdline_position
          before = before[0, position].to_s if position < before.length
          typed = display_width(command_prefix(state), tabstop) + display_width(before, tabstop)
          float = prompt_float(state)
          if float.nil?
            frame.cursor_row = rows - 1
            frame.cursor_col = clamp(CHROME_EDGE + typed, cols - 1)
          else
            # The query row is the float's first text row, the cursor in
            # its text area.
            frame.cursor_row = float.window.row
            frame.cursor_col = float.window.col + clamp(typed, float.window.width - 1)
          end
        else
          window = state.window
          cursor = window.cursor
          gutter = window.gutter_width(options)
          cursor_dcol = window.folds.closed_at(cursor.row) >= 0 ? window.left : @cache.fetch(window.buffer.line(cursor.row), tabstop).col(cursor.col)
          row = clamp(window.row + window.row_offset(cursor.row), rows - 1)
          col = clamp(window.col + gutter + cursor_dcol - window.left, cols - 1)
          frame.cursor_row = row
          frame.cursor_col = col
          hl = frame.hl_at(row, col)
          if visual && Domain::Highlight.base(hl) == Domain::Highlight::VISUAL
            line = window.buffer.line(cursor.row)
            frame.set_hl(row, col, token_group(window.buffer.syntax_cache.lookup(cursor.row, line).tokens, cursor.col) + hl - Domain::Highlight::VISUAL)
          end
        end
        frame.cursor_shape = shape_of(state.mode)
      end

      # The cursor shape of a mode: a bar in insert mode and on the
      # command line, which every query prompt shares (the hit-enter
      # question takes it in call), an underline in replace mode, a block
      # in every other.
      #: (Symbol) -> Symbol
      def shape_of(mode)
        return :bar if mode == Domain::Mode::INSERT || mode == Domain::Mode::CMDLINE
        return :underline if mode == Domain::Mode::REPLACE
        :block
      end

      # The group of the token covering a code point column, the normal
      # group for none.
      #: (Array[Integer], Integer) -> Integer
      def token_group(tokens, col)
        i = 0
        while i + 2 < tokens.length
          from = tokens[i]
          return tokens[i + 2] if col >= from && col < from + tokens[i + 1]
          i += 3
        end
        Domain::Highlight::NORMAL
      end

      # One window: each text row painted when what it shows changed and
      # marked dirty when it differs from the base frame's, a scroll
      # recorded for a full-width window, then the separator row under it
      # unless that row is the status bar's, bar. A closed fold is one row
      # of its fold text in Folded, numbered by its first line; a window with one
      # records no scroll and draws no indent guides, its rows no longer
      # one per line.
      #: (Domain::Frame, Domain::Window, Integer, bool, Domain::Options, Integer, Integer, Domain::Selection, Integer, bool) -> void
      def paint_window(frame, window, slot, current, options, tabstop, bar, selection, cols, base_same)
        buffer = window.buffer
        cursor = window.cursor
        gutter = window.gutter_width(options)
        width = window.width
        text_width = window.text_width(options)
        numbers = buffer.logged ? Domain::Window::SIGN_WIDTH : gutter
        ascii = options.icons == "ascii"
        ascii = true if @plain
        wrap_mark = ascii ? Domain::MarkdownText::ASCII_WRAP_MARK : Domain::MarkdownText::WRAP_MARK
        page = @logs.page_of(buffer.id)
        height = window.height
        top = window.top
        left = window.left
        x = window.col
        wrow = window.row
        selecting = selection.kind != :none
        block = selection.kind == :blockwise ? selection.block(buffer, tabstop) : @no_block
        folds = window.folds
        folded = folds.folded?
        delta = 0
        if base_same && !folded && x == 0 && width == cols && height > 1 && !(@floating && under_float?(wrow, wrow + height))
          first = @front_rows.index(wrow, slot)
          if @front_rows.painted?(first) && @front_rows.owner(first) == window.id
            moved = top - @front_rows.top(first)
            delta = moved if moved != 0 && moved > -height && moved < height
          end
        end
        frame.add_scroll(wrow, wrow + height - 1, delta) if delta != 0
        signs = window.sign_column?
        highlights = buffer.syntax_cache
        styled = !@plain && buffer.styled? && !highlights.active?
        search = @drawn
        @reading = buffer.reading?
        @figures = buffer.figures
        surface = window.fixed_width ? Domain::Highlight::SIDEBAR_LAYER : 0
        lit = current && options.cursorline && !selecting ? Domain::Highlight::CURSOR_LINE_LAYER : surface
        listed = surface > 0 || buffer.paneled
        ruled = current && options.cursorline && !selecting && !@basic_colors ? buffer.ruler_line(cursor.row) : -1
        log_from = -1
        log_to = -2
        if lit == Domain::Highlight::CURSOR_LINE_LAYER && !@basic_colors && page.shown?
          log_from = cursor.row
          log_from -= 1 while page.continued?(log_from)
          log_to = cursor.row
          log_to += 1 while page.continued?(log_to + 1)
        end
        count = buffer.line_count
        guided = @guides.on? && !buffer.scratch? && !folded
        marked = @marks.on? && !buffer.scratch?
        if current && @pairing && !folded
          find_pair(buffer, window, tabstop)
        else
          clear_pair
        end
        @guides.measure(buffer, top, height, cursor.row, current) if guided
        row = top
        i = 0
        while i < height
          frame_row = wrow + i
          shown_last = row
          seg = @back_rows.index(frame_row, slot)
          line = window.fixed_width ? PaintedRows::BLANK : PaintedRows::TILDE
          syntax = Domain::SyntaxLine::NONE
          number = -1
          sign = ""
          sign_group = Domain::Highlight::SIGN_COLUMN
          cur = -1
          layer = surface
          @guide_row = guided && row < count ? i : -1
          @sel_from = -1
          @sel_to = -2
          @sel_end = -1
          pair = row < count ? pair_key(row) : 0
          diagnostic = Domain::Diagnostic::NONE
          @pair_here = pair
          fold = folded && row < count ? folds.closed_at(row) : -1
          @mark_here = marked && fold < 0 && row < count
          # The row's guides and whether it draws marks, one repaint input.
          here = row < count && fold < 0 && buffer.marked_row == row
          guide = ((guided ? @guides.key(i) : 0) * 2 + (@mark_here ? 1 : 0)) * 2 + (here ? 1 : 0)
          if fold >= 0
            shown_last = folds.last_of(fold)
            line = folds.label(fold, buffer.line(folds.first_of(fold)), text_width)
            syntax = FOLD_SYNTAX
            number = number_shown(row, cursor.row, options, numbers, signs)
            if cursor.row >= row && cursor.row <= shown_last
              cur = 0
              layer = lit
            end
          elsif row < count
            line = buffer.line(row)
            syntax = highlights.lookup(row, line)
            syntax = buffer.style_at(row, line) if styled
            number = number_shown(row, cursor.row, options, numbers, signs)
            if row == cursor.row
              cur = cursor.col
              layer = listed && empty_state?(syntax, line) ? surface : lit
            elsif ruled >= 0 && buffer.ruler_line(row) == ruled
              layer = lit
            elsif row >= log_from && row <= log_to
              layer = lit
            end
            select_columns(selection, buffer, row, line, tabstop, block) if selecting
            found = buffer.diagnostic_at(row)
            diagnostic = found unless found.nil?
          end
          if signs && row < count
            shown = buffer.shown_layer_index(row)
            level = page.rank_at(row)
            if page.continued?(row)
              sign = wrap_mark
              sign_group = Domain::Highlight::MARKUP_MARK
            elsif level >= Domain::ContainerListener::LogLevel::WARN
              sign = Domain::ContainerListener::LogLevel.mark(level, ascii)
              sign_group = Domain::ContainerListener::LogLevel.mark_group(level)
            elsif shown >= 0
              sign_layer = buffer.layer_at(shown)
              sign = sign_layer.glyph_at(row)
              sign_group = sign_layer.group_at(row)
            end
          end
          unless @back_rows.same?(seg, line, left, width, gutter, number, sign, sign_group, @sel_from, @sel_to, @sel_end, cur, layer, syntax, search, guide, pair, diagnostic)
            @cursor_col = fold >= 0 ? -1 : cur
            @diagnostic = diagnostic
            paint_row(frame, frame_row, x, width, gutter, line, number, sign, sign_group, signs, text_width, left, tabstop, syntax, row, current, number_group(layer, cur, number, options))
            @repainted[frame_row] = 1 if @floating
            frame.lift(frame_row, x, x + width, layer) if layer > 0
            if listed && row == cursor.row && layer == Domain::Highlight::CURSOR_LINE_LAYER && !buffer.logged
              if x == 0
                paint_tree_row(frame, frame_row, x, width, surface, folder_row?(syntax))
              else
                paint_list_row(frame, frame_row, x, width, surface)
              end
            elsif here
              paint_current_name(frame, frame_row, x, width, surface)
            end
            # A row painted after the highlighting budget stopped misses
            # matches, so its stamp is one no frame draws and the next
            # frame, with a fresh budget, paints it again.
            stamp = search > 0 && @budget.stopped ? -1 : search
            @back_rows.store(seg, line, left, width, gutter, number, sign, sign_group, @sel_from, @sel_to, @sel_end, cur, layer, syntax, stamp, guide, pair, diagnostic)
          end
          @back_rows.place(seg, window.id, top)
          if base_same
            source = frame_row
            if delta != 0
              j = i + delta
              source = j >= 0 && j < height ? wrow + j : -1
              frame.sources[frame_row] = source
            end
            frame.dirty[frame_row] = 1 if source < 0 || !@front_rows.same?(@front_rows.index(source, slot), line, left, width, gutter, number, sign, sign_group, @sel_from, @sel_to, @sel_end, cur, layer, syntax, search, guide, pair, diagnostic)
          end
          row = shown_last + 1
          i += 1
        end
        below = wrow + height
        return nil if below == bar
        frame.blank(below, x, x + width)
        @repainted[below] = 1 if @floating
        code = split_code(options.winborder, options.icons == "ascii", Domain::BorderStyle::HORIZONTAL)
        c = x
        while c < x + width
          frame.put_code(below, c, code, 1, Domain::Highlight::WINDOW_SEPARATOR)
          c += 1
        end
        @chrome << below
        nil
      end

      # Whether a sidebar row is an empty state: one dim sentence, a single
      # token of the comment group over the whole line (design section 6:
      # an empty surface says one dim sentence and nothing else fills the
      # space). The cursor stands on it but its row takes no cursor-row
      # fill, so it never reads as a selected row.
      #: (Domain::SyntaxLine, String) -> bool
      def empty_state?(syntax, line)
        return false unless syntax.size == 1
        tokens = syntax.tokens
        tokens[0] == 0 && tokens[1] == line.length && tokens[2] == Domain::Highlight::COMMENT
      end

      # Paints the project and branch over the left sidebar on the tab
      # row and returns the column the tabs start at, the editor's first:
      # the cell after the sidebar's, 0 with no left sidebar shown.
      #: (Domain::Frame, Domain::TabPage, Domain::Layout, String) -> Integer
      def paint_tab_head(frame, tab, layout, set)
        slot = tab.slot(:left)
        return 0 unless slot.shown?(layout)
        window = slot.view_window
        first = window.col + window.width + 1
        first = frame.cols if first > frame.cols
        @tab_bar.paint_head(frame, 0, window.col, first, @status_bar.slots.branch, set)
        first
      end

      # The header row above each shown slot window that ArrangeView gave
      # one: the titles of the slot's views, each between spaces, the
      # shown one bright and the others dim, with no fill
      # (TabBar#paint_views); a left sidebar with one view reads the project
      # and branch instead (TabBar#paint_head), and a buffer with a panel
      # head (Buffer#paneled) its title, count, and keys
      # (TabBar#paint_panel_head).
      #: (Domain::Frame, Domain::TabPage, String) -> void
      def paint_headers(frame, tab, set)
        layout = tab.layout
        i = 0
        while i < Domain::TabPage::SLOT_COUNT
          slot = tab.slot_at(i)
          if slot.shown?(layout)
            window = slot.view_window
            row = window.row - 1
            paint_header(frame, slot, window, row, set) if !window.headed && layout.node(layout.leaf_holding(window)).row == row
          end
          i += 1
        end
      end

      # Paints the head row of each window showing a log that ArrangeView
      # gave one (Window#headed): the row above its text, the buffer's
      # title and head with its keys (TabBar#paint_log_head).
      #: (Domain::Frame, Domain::TabPage) -> void
      def paint_log_heads(frame, tab)
        layout = tab.layout
        id = 0
        while id < layout.node_count
          if layout.node(id).leaf?
            window = layout.window_at(id)
            if window.headed
              row = window.row - 1
              @tab_bar.paint_log_head(frame, row, window.col, window.col + window.width, window.buffer.title, @logs.head_of(window.buffer.id))
              @repainted[row] = 1 if @floating
              @chrome << row
            end
          end
          id += 1
        end
      end

      # Paints the winbar of each window ArrangeView gave one
      # (Window#winbar): the row above its text (two rows above a reading
      # view's, whose second row stays blank), its symbols joined in
      # ASCII when ascii. The cell to the right of a winbar is a split
      # cell: it keeps the separator's glyph, drawn on the winbar's
      # background (the sidebar layer of its group) so the strip is one
      # surface across the split, and on the page's for a reading view's.
      #: (Domain::Frame, Domain::TabPage, bool, bool, Integer) -> void
      def paint_winbars(frame, tab, in_float, ascii, vertical)
        layout = tab.layout
        id = 0
        while id < layout.node_count
          if layout.node(id).leaf?
            window = layout.window_at(id)
            row = window.row - (window.buffer.reading? ? 2 : 1)
            if window.winbar
              @winbar.paint(frame, window, row, id == tab.current && !in_float, ascii)
              paint_split_cell(frame, row, window.col + window.width, vertical, window.buffer.reading?)
              @repainted[row] = 1 if @floating
              @chrome << row
              if window.buffer.reading?
                frame.blank(row + 1, window.col, window.col + window.width)
                @repainted[row + 1] = 1 if @floating
                @chrome << row + 1
              end
            end
          end
          id += 1
        end
      end

      #: (Domain::Frame, Domain::Slot, Domain::Window, Integer, String) -> void
      def paint_header(frame, slot, window, row, set)
        x = window.col
        limit = x + window.width
        if slot.side == :left && slot.views.length < 2
          @tab_bar.paint_head(frame, row, x, limit, @status_bar.slots.branch, set)
          @repainted[row] = 1 if @floating
          @chrome << row
          return nil
        end
        if window.buffer.paneled
          @tab_bar.paint_panel_head(frame, row, x, limit, window.buffer.title, @logs.panel_of(window.buffer.id), slot.side != :bottom)
        else
          @tab_bar.paint_views(frame, row, x, limit, slot.views, window.buffer.title, slot.side != :bottom, slot.side == :right)
        end
        @repainted[row] = 1 if @floating
        @chrome << row
        nil
      end

      # The group of a row's line number: CursorLineNr on the cursor line,
      # LineNrFifth on every fifth relative number, LineNr otherwise.
      #: (Integer, Integer, Integer, Domain::Options) -> Integer
      def number_group(layer, cur, number, options)
        return Domain::Highlight::CURSOR_LINE_NUMBER if layer == Domain::Highlight::CURSOR_LINE_LAYER
        fifth = options.relativenumber && cur < 0 && number > 0 && number % 5 == 0
        fifth ? Domain::Highlight::LINE_NUMBER_FIFTH : Domain::Highlight::LINE_NUMBER
      end

      # The line number a row shows, -1 when the window has no number
      # column.
      #: (Integer, Integer, Domain::Options, Integer, bool) -> Integer
      def number_shown(row, cursor_row, options, gutter, signs)
        numbers = signs ? gutter - Domain::Window::SIGN_WIDTH : gutter
        return -1 if numbers <= 0
        if options.relativenumber && row != cursor_row
          return row > cursor_row ? row - cursor_row : cursor_row - row
        end
        return 0 if options.relativenumber && !options.number
        row + 1
      end

      # Sets @sel_from and @sel_to, the selected display columns of the
      # row, and @sel_end, the display column of the selected line end or
      # -1: a span's columns, or the block's on a block's row, cut to the
      # line, with the cell after the last character when the line break
      # is selected.
      #: (Domain::Selection, Domain::Buffer, Integer, String, Integer, Domain::Block) -> void
      def select_columns(selection, buffer, row, line, tabstop, block)
        span = selection.span(buffer, row, tabstop)
        return if span.empty?
        decoded = @cache.fetch(line, tabstop)
        line_width = decoded.width
        from = decoded.col(span.from)
        to = decoded.col(span.to) - 1
        if block.top <= block.bottom
          return if line_width < block.left
          from = block.left
          to = block.to_end ? FAR : block.right
          to = line_width - 1 if to > line_width - 1
        end
        to = line_width if span.eol
        @sel_from = from
        @sel_to = to
        @sel_end = span.eol ? line_width : -1
      end

      # One text row of a window, every cell written once: a blank row past
      # the end of the buffer and in a sidebar, or the one-cell
      # sign column (the glyph in its sign's group, else a blank in
      # SignColumn), the number, the text,
      # and blanks between and after, then the token groups, the indent
      # guides, the whitespace marks, the search matches, the pair, and the
      # selection.
      # row is the buffer row shown, current whether the window is the
      # current one, and number_hl the number's highlight group.
      #: (Domain::Frame, Integer, Integer, Integer, Integer, String, Integer, String, Integer, bool, Integer, Integer, Integer, Domain::SyntaxLine, Integer, bool, Integer) -> void
      def paint_row(frame, frame_row, x, width, gutter, line, number, sign, sign_group, signs, text_width, left, tabstop, syntax, row, current, number_hl)
        if line.equal?(PaintedRows::BLANK) || line.equal?(PaintedRows::TILDE)
          frame.blank(frame_row, x, x + width)
          return
        end
        if gutter > 0
          frame.blank(frame_row, x, x + gutter)
          start = x
          numbers = gutter
          if signs
            frame.fill(frame_row, x, x + Domain::Window::SIGN_WIDTH, Domain::Highlight::SIGN_COLUMN)
            shown = sign.length > Domain::Window::SIGN_WIDTH ? sign[0, Domain::Window::SIGN_WIDTH] : sign
            frame.put(frame_row, x, shown, sign_group)
            start = x + Domain::Window::SIGN_WIDTH
            numbers = gutter - Domain::Window::SIGN_WIDTH
          end
          if number >= 0
            visible = numbers > width ? width : numbers
            frame.put_number(frame_row, start, numbers - Domain::Window::NUMBER_GAP, number, visible, number_hl, Domain::Window::NUMBER_GAP)
          end
        end
        decoded = @cache.fetch(line, tabstop)
        @lines.paint_text(frame, frame_row, x + gutter, decoded, text_width, left)
        frame.blank(frame_row, x + gutter + text_width, x + width) if x + gutter + text_width < x + width
        @lines.paint_tokens(frame, frame_row, x + gutter, decoded, text_width, left, syntax.tokens, 0, false) unless syntax.tokens.empty?
        @guides.paint(frame, frame_row, @guide_row, x + gutter, text_width, left, @sel_from, @sel_to) if @guide_row >= 0
        @marks.paint(frame, frame_row, x + gutter, decoded, text_width, left) if @mark_here
        # The diagnostic goes under the matches, the pair, and the selection.
        paint_diagnostic(frame, frame_row, x + gutter, decoded, text_width, left, @cursor_col) if @diagnostic.severity > 0
        paint_matches(frame, frame_row, x + gutter, decoded, text_width, left, line, row, current) if @drawn > 0
        paint_pair(frame, frame_row, x + gutter, decoded, text_width, left, row) if @pair_here > 0
        paint_selection(frame, frame_row, x + gutter, text_width, left) if @sel_from <= @sel_to || @sel_end >= 0
      end

      # Draws the cursor's row of a left-hand sidebar, the explorer's tree,
      # as a list's selected row (design section 5): the bar glyph in its
      # first cell, a blank marker cell, in PmenuMarkSel (a row whose first
      # cell holds text keeps it) and the rest of the row, the label, in
      # PmenuLabelSel, bold over the selection fill, or in PmenuSel, regular
      # over the same fill, for a folder; the fill runs to the sidebar's edge
      # cell (paint_separators, edge_group). Icon and letter lose their
      # colour to the label, the selection fill having no coloured text in
      # the palette. Both groups carry the window's layer.
      #: (Domain::Frame, Integer, Integer, Integer, Integer, bool) -> void
      def paint_tree_row(frame, frame_row, x, width, surface, folder)
        label = folder ? Domain::Highlight::POPUP_MENU_SELECTED : Domain::Highlight::POPUP_MENU_LABEL_SELECTED
        free = frame.code_at(frame_row, x) == 32
        frame.fill(frame_row, free ? x + 1 : x, x + width, label + surface)
        frame.put_code(frame_row, x, @bar, 1, Domain::Highlight::POPUP_MENU_MARK_SELECTED + surface) if free
      end

      # Gives the name of the row a plugin marked in its scratch buffer as
      # the current entry, while the cursor stands elsewhere, the bright
      # group of the sidebar's head: the cells of the row after its first
      # that hold text in the plain group of the window, so the icon and
      # the git letter keep their colour. No bar, no fill, no bold.
      #: (Domain::Frame, Integer, Integer, Integer, Integer) -> void
      def paint_current_name(frame, frame_row, x, width, surface)
        c = x + 1
        while c < x + width
          frame.set_hl(frame_row, c, Domain::Highlight::SIDEBAR_PROJECT + surface) if frame.hl_at(frame_row, c) == surface && frame.code_at(frame_row, c) != 32
          c += 1
        end
      end

      # Whether a row's tokens hold the folder icon's group: the tree row of
      # a directory, regular on its selection fill where a file's is bold.
      #: (Domain::SyntaxLine) -> bool
      def folder_row?(syntax)
        tokens = syntax.tokens
        i = 2
        while i < tokens.length
          return true if tokens[i] == Domain::Highlight::ICON_FOLDER
          i += 3
        end
        false
      end

      # Draws the cursor's row of a right-hand sidebar as a list's selected
      # row (design section 5): the label in PmenuLabelSel, bold over the
      # selection fill, from the window's first cell to its last; the bar
      # is the edge cell before the window (paint_separators, edge_group),
      # which only the layout owns. Both groups carry the window's layer.
      #: (Domain::Frame, Integer, Integer, Integer, Integer) -> void
      def paint_list_row(frame, frame_row, x, width, surface)
        frame.fill(frame_row, x, x + width, Domain::Highlight::POPUP_MENU_LABEL_SELECTED + surface)
      end

      # Gives the matches of the highlighted pattern on the row being
      # painted the Search group, the one holding the window's cursor
      # CurSearch, up to the right edge of the window and while the
      # frame's budget lasts, and the match a search prompt previews on
      # it, in the current window, IncSearch. An empty match is not drawn.
      # A reading view's matches that start in the margin, the padding, or
      # a wrap mark are not drawn, as a search does not find them. The row
      # cache keys on the cursor's column, so a row repaints when its
      # current match changes.
      #: (Domain::Frame, Integer, Integer, Domain::DecodedLine, Integer, Integer, String, Integer, bool) -> void
      def paint_matches(frame, frame_row, col, decoded, width, left, line, row, current)
        pattern = @pattern
        size = decoded.size
        limit = left + width
        cursor = @cursor_col
        if pattern.ok?
          text = Domain::Search.searchable(line)
          length = text.length
          budget = @budget
          span = @span
          reading = @reading
          lo = 0
          hi = length + 1
          if reading
            lo = Domain::Buffer.lo_edge(text, row < @figures.length && @figures[row])
            hi = Domain::Buffer.hi_edge(text)
          end
          from = 0
          while from <= size
            first = Domain::Search.span_at(pattern, text, length, from, budget, span)
            break if first < 0
            last = span.end_col
            break if first >= size || decoded.col(first) >= limit
            if last > first && first >= lo && first < hi
              group = cursor >= first && cursor < last ? Domain::Highlight::CURRENT_SEARCH : Domain::Highlight::SEARCH
              fill_columns(frame, frame_row, col, decoded, left, limit, first, last, group)
              from = last
            else
              from = first + 1
            end
          end
        end
        search = @last_search
        return unless current && search.preview_row == row && search.preview_end > search.preview_col
        fill_columns(frame, frame_row, col, decoded, left, limit, search.preview_col, search.preview_end, Domain::Highlight::INC_SEARCH)
      end

      # Finds the bracket under the window's cursor and its partner, the
      # pair MatchParen shows: nested brackets of the kind counted as `%`
      # does, but only across the rows the window shows, and while
      # PAIR_BUDGET code points last. Without a partner there both rows
      # stay -1.
      # It stays apart from Motions.match_pair, which walks the bytes of
      # the whole buffer unbounded, while this reads decoded code points
      # of the shown rows and stops at a budget.
      #: (Domain::Buffer, Domain::Window, Integer) -> void
      def find_pair(buffer, window, tabstop)
        clear_pair
        cursor = window.cursor
        row = cursor.row
        first = window.top
        last = first + window.height
        last = buffer.line_count if last > buffer.line_count
        last -= 1
        return if row < first || row > last
        decoded = @cache.fetch(buffer.line(row), tabstop)
        return if cursor.col >= decoded.size
        code = decoded.code(cursor.col)
        kind = Domain::Motions.pair_kind(code)
        return if kind < 0
        forward = kind < 3
        other = Domain::Motions::PAIR_BYTES[forward ? kind + 3 : kind - 3].to_i
        step = forward ? 1 : -1
        budget = @pair_budget
        budget.reset(PAIR_BUDGET)
        budget.charge(decoded.size)
        depth = 1
        at = cursor.col + step
        while !budget.stopped
          size = decoded.size
          while at >= 0 && at < size
            found = decoded.code(at)
            if found == code
              depth += 1
            elsif found == other
              depth -= 1
              if depth == 0
                @pair_a_row = cursor.row
                @pair_a_col = cursor.col
                @pair_b_row = row
                @pair_b_col = at
                return
              end
            end
            at += step
          end
          row += step
          return if row < first || row > last
          decoded = @cache.fetch(buffer.line(row), tabstop)
          budget.charge(decoded.size)
          at = forward ? 0 : decoded.size - 1
        end
      end

      # Forgets the pair.
      #: () -> void
      def clear_pair
        @pair_a_row = -1
        @pair_b_row = -1
      end

      # The key of what a buffer row shows of the pair, 0 for none: the
      # column of each of its brackets, part of the row's record.
      #: (Integer) -> Integer
      def pair_key(row)
        key = 0
        key += @pair_a_col + 1 if row == @pair_a_row
        key += (@pair_b_col + 1) * 1_000_003 if row == @pair_b_row
        key
      end

      # Gives the brackets of the pair on the row being painted the
      # MatchParen group.
      #: (Domain::Frame, Integer, Integer, Domain::DecodedLine, Integer, Integer, Integer) -> void
      def paint_pair(frame, frame_row, col, decoded, width, left, row)
        limit = left + width
        if row == @pair_a_row
          fill_columns(frame, frame_row, col, decoded, left, limit, @pair_a_col, @pair_a_col + 1, Domain::Highlight::MATCH_PAREN)
        end
        if row == @pair_b_row
          fill_columns(frame, frame_row, col, decoded, left, limit, @pair_b_col, @pair_b_col + 1, Domain::Highlight::MATCH_PAREN)
        end
      end

      # Gives the code points from first up to last of a decoded line the
      # group, over the display columns inside [left, limit).
      #: (Domain::Frame, Integer, Integer, Domain::DecodedLine, Integer, Integer, Integer, Integer, Integer) -> void
      def fill_columns(frame, frame_row, col, decoded, left, limit, first, last, group)
        size = decoded.size
        last = size if last > size
        return if first >= last
        from = decoded.col(first)
        to = decoded.col(last)
        from = left if from < left
        to = limit if to > limit
        frame.fill(frame_row, col + from - left, col + to - left, group) if from < to
      end

      # Paints the Visual highlight over the selected display columns of a
      # row that LinePainter#paint_text drew, cell by cell so a tab is
      # covered only where selected, and the cell after the last character
      # when the line break is selected.
      #: (Domain::Frame, Integer, Integer, Integer, Integer) -> void
      def paint_selection(frame, frame_row, col, width, left)
        to = @sel_to
        dcol = @sel_from > left ? @sel_from : left
        while dcol <= to && dcol < left + width
          frame.set_hl(frame_row, col + dcol - left, Domain::Highlight::VISUAL)
          dcol += 1
        end
        eol = @sel_end
        return unless eol >= 0 && eol >= left && eol < left + width
        frame.put(frame_row, col + eol - left, " ", Domain::Highlight::VISUAL)
      end

      # The code point of the line between split windows under a border
      # style at an index of its set (BorderStyle::VERTICAL for the column,
      # HORIZONTAL for the row): the style's own, and the single line (the
      # ASCII form when ascii) where the style draws none, so two windows
      # of one color keep a visible edge.
      #: (String, bool, Integer) -> Integer
      def split_code(style, ascii, index)
        edge = Domain::BorderStyle.glyphs(style, ascii)
        edge = ascii ? Domain::BorderStyle::ASCII : Domain::BorderStyle::SINGLE if style == "none" || style == "solid"
        edge[index]
      end

      # A separator column of the code point after every child of a row
      # but the last, over the row's whole height, then the same inside
      # nested splits. Where one of the two children is a sidebar and by_color
      # says its background shows the edge, the column is a blank cell of
      # the sidebar's layer instead, no glyph, and on the sidebar's text rows
      # it takes the fill of the row beside it (edge_group).
      #: (Domain::Frame, Domain::Layout, Integer, Integer, bool) -> void
      def paint_separators(frame, layout, id, code, by_color)
        current = layout.node(id)
        return if current.leaf?
        children = current.children
        i = 0
        while i < children.length
          child = layout.node(children[i])
          if current.kind == :row && i < children.length - 1
            sep = child.col + child.width
            surface = by_color && (layout.sidebar?(children[i]) || layout.sidebar?(children[i + 1]))
            group = surface ? Domain::Highlight::NORMAL + Domain::Highlight::SIDEBAR_LAYER : Domain::Highlight::WINDOW_SEPARATOR
            side = 0
            top = 0
            bottom = 0
            if surface
              near = layout.sidebar?(children[i]) ? children[i] : children[i + 1]
              side = near == children[i] ? -1 : 1
              top = layout.window_at(near).row
              bottom = top + layout.window_at(near).height
            end
            r = current.row
            while r < current.row + current.height
              shown = surface && r >= top && r < bottom ? edge_group(frame, r, sep + side, group, side) : group
              frame.put_code(r, sep, surface ? (shown == BAR_GROUP ? @bar : 0x20) : code, 1, shown)
              r += 1
            end
          end
          paint_separators(frame, layout, children[i], code, by_color)
          i += 1
        end
      end

      # The group of a sidebar's edge cell on one of the sidebar's text
      # rows, row r: where the sidebar's nearest cell, at col, holds the cursor row's fill or a marked row's
      # selection fill, the edge cell holds the same fill, so the highlight
      # runs over the whole panel row with no notch (design section 8);
      # plain is the panel tone otherwise; a folder's regular fill (PmenuSel
      # on the sidebar's layer) is kept as it is. A right-hand sidebar's cursor row
      # (side 1, its first cell in PmenuLabelSel) takes the bar in its edge
      # cell, BAR_GROUP.
      #: (Domain::Frame, Integer, Integer, Integer, Integer) -> Integer
      def edge_group(frame, r, col, plain, side)
        return plain if col < 0 || col >= frame.cols
        near = frame.hl_at(r, col)
        return BAR_GROUP if side == 1 && near == Domain::Highlight::SIDEBAR_LAYER + Domain::Highlight::POPUP_MENU_LABEL_SELECTED
        return Domain::Highlight::CURSOR_LINE_LAYER if near >= Domain::Highlight::CURSOR_LINE_LAYER && near < Domain::Highlight::FLOAT_LAYER
        base = Domain::Highlight.base(near)
        if near >= Domain::Highlight::SIDEBAR_LAYER && (base == Domain::Highlight::POPUP_MENU_LABEL_SELECTED || base == Domain::Highlight::POPUP_MENU_MARK_SELECTED)
          return Domain::Highlight::SIDEBAR_LAYER + Domain::Highlight::POPUP_MENU_LABEL_SELECTED
        end
        return near if near == Domain::Highlight::SIDEBAR_LAYER + Domain::Highlight::POPUP_MENU_SELECTED
        plain
      end

      # Where a rule under a window meets a separator column, the joint
      # of the lines that meet instead of the column's plain line: a right
      # tee where the rule comes from the left, a left tee from the right,
      # an up tee where the column ends on a rule, a down tee where it
      # starts under one, a cross where it runs through one. Walks the
      # columns as paint_separators does, from the row above a column to
      # its last row; a column drawn as a sidebar's edge has no glyph and
      # keeps none.
      #: (Domain::Frame, Domain::Layout, Integer, Integer, Integer, String, bool) -> void
      def paint_joints(frame, layout, id, vertical, horizontal, style, ascii)
        current = layout.node(id)
        return if current.leaf?
        children = current.children
        i = 0
        while i < children.length
          child = layout.node(children[i])
          if current.kind == :row && i < children.length - 1
            sep = child.col + child.width
            r = current.row > 0 ? current.row - 1 : 0
            while r < current.row + current.height && r < frame.rows
              paint_joint(frame, r, sep, vertical, horizontal, style, ascii)
              r += 1
            end
          end
          paint_joints(frame, layout, children[i], vertical, horizontal, style, ascii)
          i += 1
        end
      end

      # The joint at one cell of a separator column when a rule touches it
      # from a side, nothing otherwise.
      #: (Domain::Frame, Integer, Integer, Integer, Integer, String, bool) -> void
      def paint_joint(frame, row, col, vertical, horizontal, style, ascii)
        here = frame.code_at(row, col)
        return unless here == vertical || here == horizontal
        return unless frame.hl_at(row, col) == Domain::Highlight::WINDOW_SEPARATOR
        sides = 0
        sides += Domain::BorderStyle::LEFT if col > 0 && rule_at?(frame, row, col - 1, horizontal)
        sides += Domain::BorderStyle::RIGHT if col + 1 < frame.cols && rule_at?(frame, row, col + 1, horizontal)
        return if sides == 0
        sides += Domain::BorderStyle::UP if row > 0 && Domain::BorderStyle.carries?(style, ascii, frame.code_at(row - 1, col), Domain::BorderStyle::DOWN)
        sides += Domain::BorderStyle::DOWN if row + 1 < frame.rows && Domain::BorderStyle.carries?(style, ascii, frame.code_at(row + 1, col), Domain::BorderStyle::UP)
        frame.put_code(row, col, Domain::BorderStyle.joint(style, ascii, sides), 1, Domain::Highlight::WINDOW_SEPARATOR)
      end

      # Whether the cell holds a window's rule.
      #: (Domain::Frame, Integer, Integer, Integer) -> bool
      def rule_at?(frame, row, col, horizontal)
        frame.code_at(row, col) == horizontal && frame.hl_at(row, col) == Domain::Highlight::WINDOW_SEPARATOR
      end

      # ":" for an ex command line, "/" or "?" for a search prompt, a
      # plugin's prompt text while one is open, the palette's prompt while
      # the command palette is: the text before the typed text, on the
      # command-line row or on the first row of the prompt's float.
      #: (Domain::EditorState) -> String
      def command_prefix(state)
        ui = @plugin_ui
        return ui.prompt if ui.prompting?
        return PALETTE_PROMPT if @palette.active
        @search_prompt.active ? @search_prompt.prefix : ":"
      end

      # The float showing the typed text of the command-line prompt on
      # its first row: the palette's while it is active, or the float a
      # plugin attached to its open prompt, when the current tab page
      # still holds it; nil for the command-line row.
      #: (Domain::EditorState) -> Domain::FloatWindow?
      def prompt_float(state)
        id = @palette.active ? @palette.float_id : 0
        id = @plugin_ui.prompt_float if id == 0 && @plugin_ui.prompting?
        return nil if id == 0
        floats = state.tab.floats
        at = floats.index_of(id)
        at < 0 ? nil : floats.at(at)
      end

      # The keys of the command being typed, for the pending-keys display:
      # what the grammar has taken plus what the keymap is still waiting on.
      #: () -> String
      def showcmd_text
        input = @input
        text = input.grammar.typed
        keys = input.pending_keys
        i = 0
        while i < keys.length
          text = text + Domain::CommandGrammar.display(keys[i])
          i += 1
        end
        text
      end

      # The lines of a message of several lines over the rows above the
      # message row, the last ones when they do not all fit.
      #: (Domain::Frame, Domain::EditorState, Integer, Integer) -> void
      def paint_list(frame, state, rows, cols)
        lines = Domain::TextLines.split(state.message, false)
        room = rows - 1
        first = lines.length > room ? lines.length - room : 0
        row = rows - 1 - (lines.length - first)
        hl = state.message_error ? Domain::Highlight::MESSAGE_ERROR : Domain::Highlight::NORMAL
        i = first
        while i < lines.length
          frame.blank(row, 0, cols)
          frame.put(row, CHROME_EDGE, lines[i], hl)
          @chrome << row
          row += 1
          i += 1
        end
      end

      # The diagnostic of a row, which the cursor's column says is the
      # cursor's: its message after the code, dim in MsgDim, two cells
      # past the code and cut with an ellipsis at the window's edge or at
      # cols - 2 when the window reaches the last column, the spaces before
      # the ellipsis trimmed, drawn only when its start is in view and at
      # least two cells are left; on another row an error or
      # a warning underlines the code from its column on, in
      # DiagnosticUnderline and not under NO_COLOR, an information or a
      # hint only its sign.
      #: (Domain::Frame, Integer, Integer, Domain::DecodedLine, Integer, Integer, Integer) -> void
      def paint_diagnostic(frame, frame_row, col, decoded, width, left, cursor_col)
        diagnostic = @diagnostic
        if cursor_col < 0
          return if @plain || diagnostic.severity > 2
          fill_columns(frame, frame_row, col, decoded, left, left + width, utf16_index(decoded, diagnostic.col), decoded.size, Domain::Highlight::DIAGNOSTIC_UNDERLINE)
          return
        end
        start = col + decoded.width - left + DIAGNOSTIC_GAP
        limit = col + width
        # The last screen column stays free: the message ends at cols - 2.
        limit = frame.cols - 1 if limit > frame.cols - 1
        return if start < col || limit - start < 2
        text = diagnostic.message
        hl = Domain::Highlight::MESSAGE_DIM
        if display_width(text, 1) <= limit - start
          frame.put_within(frame_row, start, text, hl, limit)
        else
          stop = frame.put_within(frame_row, start, text, hl, limit - 1)
          stop -= 1 while stop > start && frame.code_at(frame_row, stop - 1) == 32
          frame.put_code(frame_row, stop, ELLIPSIS, 1, hl)
        end
      end

      # The index of the code point of a decoded line that the UTF-16
      # column units of a server's position reach: a code point past the
      # basic plane counts two units, one that straddles the column
      # starts at it.
      #: (Domain::DecodedLine, Integer) -> Integer
      def utf16_index(decoded, units)
        i = 0
        used = 0
        size = decoded.size
        while i < size && used < units
          used += decoded.code(i) > 0xFFFF ? 2 : 1
          i += 1
        end
        i
      end

      # The pending message: an error as the error icon, its code, and the
      # text, any other message dim.
      #: (Domain::Frame, Integer, Domain::EditorState) -> void
      def paint_message_text(frame, frame_row, state)
        text = state.message
        unless state.message_error
          frame.put(frame_row, CHROME_EDGE, text, Domain::Highlight::MESSAGE_DIM)
          return
        end
        set = @plain ? "ascii" : state.options.icons
        col = frame.put(frame_row, CHROME_EDGE, Domain::Icons.glyph("error", set), Domain::Highlight::DIAGNOSTIC_ERROR)
        col = frame.put(frame_row, col, " ", Domain::Highlight::DIAGNOSTIC_ERROR)
        code = error_code_length(text)
        col = frame.put_within(frame_row, col, text, Domain::Highlight::MESSAGE_ERROR, col + code) if code > 0
        frame.put_from(frame_row, col, text, code, Domain::Highlight::NORMAL, frame.cols)
      end

      # The bytes of the code an error message starts with: an E, digits,
      # and the colon; 0 for a message that does not start so.
      #: (String) -> Integer
      def error_code_length(text)
        return 0 unless text.getbyte(0) == 69
        i = 1
        while i < text.bytesize && text.getbyte(i).to_i >= 48 && text.getbyte(i).to_i <= 57
          i += 1
        end
        i > 1 && text.getbyte(i) == 58 ? i + 1 : 0
      end

      # The place of the match the cursor stands on among the matches, dim,
      # at the right of the message row with one cell left after it: only
      # in a reading view or a log view, while the last search's matches
      # are shown and its count was made for the cursor's cell, and when
      # the label does not reach the message already drawn.
      #: (Domain::Frame, Integer, Integer, Domain::EditorState) -> void
      def paint_tally(frame, frame_row, cols, state)
        cursor = state.cursor
        search = @last_search
        return unless search.tally_at?(cursor.row, cursor.col) && state.buffer.counted?
        label = search.tally_label
        start = cols - 1 - label.length
        return if start <= CHROME_EDGE + Domain::DisplayWidth.text_width(state.message, 0) + 1
        frame.put(frame_row, start, label, Domain::Highlight::MESSAGE_DIM)
      end

      # The place of the cursor's match among the matches of the filter being
      # typed, dim, at the right of the command line as paint_tally puts it,
      # when it does not reach the text typed (col is the cell after it).
      #: (Domain::Frame, Integer, Integer, Domain::EditorState, Integer) -> void
      def paint_filter_tally(frame, frame_row, cols, state, col)
        cursor = state.cursor
        search = @last_search
        return unless search.tally_at?(cursor.row, cursor.col) && state.buffer.counted?
        label = search.tally_label
        start = cols - 1 - label.length
        return if start <= col
        frame.put(frame_row, start, label, Domain::Highlight::MESSAGE_DIM)
      end

      #: (Domain::Frame, Integer, Integer, Domain::EditorState) -> void
      def paint_message(frame, frame_row, cols, state)
        if state.mode == Domain::Mode::CMDLINE
          return unless prompt_float(state).nil?
          col = frame.put(frame_row, CHROME_EDGE, command_prefix(state), Domain::Highlight::MESSAGE_DIM)
          col = frame.put(frame_row, col, state.cmdline, Domain::Highlight::NORMAL)
          hint = @plugin_ui.prompt_hint
          frame.put(frame_row, col, hint, Domain::Highlight::MESSAGE_DIM) if state.cmdline.empty? && !hint.empty?
          paint_filter_tally(frame, frame_row, cols, state, col) if @plugin_ui.prompt_buffer > 0
          return
        end
        if state.list_message?
          frame.put(frame_row, CHROME_EDGE, HIT_ENTER, Domain::Highlight::QUESTION)
        elsif !state.message.empty?
          paint_message_text(frame, frame_row, state)
        end
        showcmd = showcmd_text
        if showcmd.empty?
          paint_tally(frame, frame_row, cols, state)
          return
        end
        showcmd = showcmd[showcmd.length - SHOWCMD_WIDTH, SHOWCMD_WIDTH] if showcmd.length > SHOWCMD_WIDTH
        start = cols - 1 - showcmd.length
        frame.put(frame_row, start, showcmd, Domain::Highlight::MESSAGE_DIM) if start >= 0
      end
    end
  end
end
