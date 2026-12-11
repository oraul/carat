require_relative "../domain/frame"
require_relative "../domain/highlight"
require_relative "../domain/display_width"
require_relative "../domain/border_style"
require_relative "../domain/icons"
require_relative "../domain/line_cache"
require_relative "../domain/options"
require_relative "../domain/float_layer"
require_relative "../domain/float_window"
require_relative "../domain/float_wrap"
require_relative "../domain/message_history"
require_relative "../domain/notices"
require_relative "line_painter"

module Carat
  module Adapters
    # Paints the floating windows of the tab page and the notification
    # boxes, the frame presenter calling it after the windows, the bars,
    # and the start screen. The floats are drawn by z: their text in
    # NormalFloat (a menu's in Pmenu, its selected row in PmenuSel, its
    # label in PmenuLabelSel after a bar in PmenuMarkSel) with
    # a column of padding in the same colors on each side, a
    # documentation row's styles on the float layer (under plain only
    # a selected row's bar and label, PmenuMarkSel and PmenuLabelSel), the
    # border of option.winborder or the float's own style in FloatBorder
    # (none under none, ASCII when plain or under option.icons ascii),
    # and the title at the left of the top edge with a blank on each side in
    # FloatTitle, its count (a last word that starts with a digit) dim, and
    # a footer the same way on the bottom edge, dim all through; a corner
    # that lies on the opposite corner of another box is drawn as a tee. The
    # notifications follow at the top right in one frame of one width in the same
    # border, each notice's level glyph at the left of its top or joining
    # border row as a title is, all in Normal and ASCII when plain
    # (NO_COLOR). It keeps the boxes of a frame as its
    # key, STRIDE integers a box, which the presenter compares with the
    # frames' to know the rows to repaint and compare, asking the box
    # queries (box_count, box_top, covers?) and never the offsets; painting a box
    # allocates nothing. Before the floats, a modal float (FloatWindow#modal)
    # dims the window text behind them to the GUIDE tone, never under
    # NO_COLOR.
    class FloatPainter
      # The integers of a box in the key.
      STRIDE = 11
      # The code of the bar a row of the unicode and nerd icon sets starts
      # with when it marks itself (the finder's rows).
      BAR = 0x258E
      # The cells of the depth step to the right of and below a modal
      # float, and its glyph, the light shade.
      STEP = 1
      STEP_GLYPH = 0x2591
      # The cut mark of a float row that runs past its text area, the
      # ellipsis, and the cells of its ASCII form.
      CUT_MARK = 0x2026
      CUT_ASCII_CELLS = 3
      # The frame of the notices is at least NOTICE_MIN_WIDTH wide, so a
      # title fits, and at most NOTICE_WIDEST.
      NOTICE_MIN_WIDTH = 6
      NOTICE_WIDEST = 60
      # The narrowest screen that draws notification boxes.
      NOTICE_NARROWEST = 8

      attr_reader :cache #: Domain::LineCache
      attr_reader :notices #: Domain::Notices
      attr_reader :key #: Array[Integer]
      attr_reader :plain #: bool

      # @rbs @lines: LinePainter
      # @rbs @notice_from: Integer
      # @rbs @border: Array[Integer]
      # @rbs @ascii: bool
      # @rbs @dots: bool
      # @rbs @glyph_info: String
      # @rbs @glyph_warning: String
      # @rbs @glyph_error: String
      # @rbs @tee_left: Integer
      # @rbs @tee_right: Integer
      # @rbs @bar: Integer
      # @rbs @basic: bool

      #: (cache: Domain::LineCache, notices: Domain::Notices) -> void
      def initialize(cache:, notices:)
        @cache = cache
        @notices = notices
        @lines = LinePainter.new
        @key = []
        @notice_from = 0
        @plain = false
        @border = Domain::BorderStyle::ROUNDED
        @ascii = false
        @dots = false
        @glyph_info = ""
        @glyph_warning = ""
        @glyph_error = ""
        @tee_left = 0x251C
        @tee_right = 0x2524
        @bar = BAR
        @basic = false
      end

      # Draws no depth step on a terminal of 16 colors.
      #: (bool) -> void
      def basic_colors=(value)
        @basic = value
      end

      # Draws the boxes with ASCII glyphs and no color when plain, as
      # NO_COLOR asks.
      #: (bool) -> void
      def plain=(value)
        @plain = value
      end

      # Takes the border glyphs of option.winborder for the frame, ASCII
      # when plain or under option.icons ascii.
      #: (Domain::Options) -> void
      def configure(options)
        @ascii = @plain || options.icons == "ascii"
        @dots = options.icons == "ascii"
        @border = Domain::BorderStyle.glyphs(options.winborder, @ascii)
        @bar = Domain::Icons.glyph("current", @ascii ? "ascii" : "unicode").ord
        set = @ascii ? "ascii" : options.icons
        @glyph_info = Domain::Icons.glyph("info", set)
        @glyph_warning = Domain::Icons.glyph("warning", set)
        @glyph_error = Domain::Icons.glyph("error", set)
        edged = options.winborder != "none" && options.winborder != "solid"
        sides = Domain::BorderStyle::UP + Domain::BorderStyle::DOWN
        @tee_left = edged ? Domain::BorderStyle.joint(options.winborder, @ascii, sides + Domain::BorderStyle::RIGHT) : 0x20
        @tee_right = edged ? Domain::BorderStyle.joint(options.winborder, @ascii, sides + Domain::BorderStyle::LEFT) : 0x20
      end

      # Whether a float of the tab page or a notification is there to
      # paint.
      #: (Domain::FloatLayer) -> bool
      def boxes?(floats)
        floats.count > 0 || @notices.count > 0
      end

      # The number of boxes a key holds.
      #: (Array[Integer]) -> Integer
      def self.box_count(key)
        key.length / STRIDE
      end

      # The first screen row of box n of a key, its border included.
      #: (Array[Integer], Integer) -> Integer
      def self.box_top(key, n)
        key[n * STRIDE]
      end

      # The screen row after box n of a key.
      #: (Array[Integer], Integer) -> Integer
      def self.box_bottom(key, n)
        key[n * STRIDE + 1]
      end

      # The first screen column of box n of a key.
      #: (Array[Integer], Integer) -> Integer
      def self.box_left(key, n)
        key[n * STRIDE + 2]
      end

      # The screen column after box n of a key.
      #: (Array[Integer], Integer) -> Integer
      def self.box_right(key, n)
        key[n * STRIDE + 3]
      end

      # Whether a box of the key meets the rows from top to the row before
      # bottom. Only these queries know the offsets of a box in the key.
      #: (Array[Integer], Integer, Integer) -> bool
      def self.covers?(key, top, bottom)
        n = 0
        while n < box_count(key)
          return true if box_top(key, n) < bottom && box_bottom(key, n) > top
          n += 1
        end
        false
      end

      # Whether a float of the layer is modal and the colors are on, so the
      # window text behind the floats is dimmed (never under NO_COLOR).
      #: (Domain::FloatLayer) -> bool
      def dimming?(floats)
        return false if @plain
        i = 0
        while i < floats.count
          return true if floats.at(i).modal
          i += 1
        end
        false
      end

      # Whether the depth step is drawn: a modal float is there and the
      # colors are on at 24 bits or 256 colors.
      #: (Domain::FloatLayer) -> bool
      def stepping?(floats)
        !@basic && dimming?(floats)
      end

      # Fills the key with the boxes to paint: the floats', then the
      # notifications' below the tab row.
      #: (Domain::FloatLayer, Integer, Integer, Integer) -> void
      def build_key(floats, rows, cols, tabline)
        build_float_key(floats)
        add_notice_boxes(rows, cols, tabline)
      end

      # Paints the floats, then the notifications: every row of a box when
      # full, else only the rows painted again under it in this frame, 1
      # in repainted.
      #: (Domain::Frame, Domain::FloatLayer, Array[Integer], Integer, Integer, Integer, bool) -> void
      def paint(frame, floats, repainted, tabstop, rows, cols, full)
        dim_behind(frame, rows, cols) if dimming?(floats)
        paint_floats(frame, floats, repainted, tabstop, rows, cols, full)
        paint_steps(frame, floats, repainted, rows, cols, full) if stepping?(floats)
        paint_notices(frame, repainted, cols, full)
      end

      private

      # What the floats to paint show, STRIDE integers each: the box
      # (top, the row after it, left, the column after it), the first
      # row and column the float shows, its buffer's change counters, its
      # window id, so a float reopened at the same box repaints, its
      # selected menu row, and its style count, so a restyle repaints.
      #: (Domain::FloatLayer) -> void
      def build_float_key(floats)
        key = @key
        key.clear
        step = stepping?(floats) ? STEP : 0
        i = 0
        while i < floats.count
          float = floats.at(i)
          window = float.window
          buffer = window.buffer
          key << float.box_top
          key << float.box_bottom + (float.modal ? step : 0)
          key << float.box_left
          key << float.box_right + (float.modal ? step : 0)
          key << window.top
          key << window.left
          key << buffer.closed_count
          key << buffer.changes
          key << window.id
          key << float.selected
          key << float.style_count
          i += 1
        end
      end

      # Appends to the float key a box per notification, oldest first from
      # the row under the buffer tabs down, all of one width and one left
      # column so they stack as one frame: the width is the widest text
      # and four, at most NOTICE_WIDEST and half the screen, at least
      # NOTICE_MIN_WIDTH, and the right border stands on column cols - 2.
      # A box is its top (or joining) border row and its text rows, at
      # most Notices::ROWS; the last one has the frame's bottom border row
      # too. A box that would
      # reach the status bar and those after it are left out, and every
      # box on a screen narrower than NOTICE_NARROWEST. Its serial and
      # level follow the box, so a new notification repaints.
      #: (Integer, Integer, Integer) -> void
      def add_notice_boxes(rows, cols, tabline)
        key = @key
        @notice_from = key.length
        notices = @notices
        return if cols < NOTICE_NARROWEST || notices.count == 0
        right = cols - 1
        left = right - notice_width(cols)
        left = 0 if left < 0
        room = right - left - 4
        shown = 0
        top = tabline
        while shown < notices.count
          need = 1 + Domain::Notices.rows_of(notices.text_at(shown), room)
          break if top + need + 1 > rows - 2
          top += need
          shown += 1
        end
        top = tabline
        i = 0
        while i < shown
          need = 1 + Domain::Notices.rows_of(notices.text_at(i), room)
          key << top
          key << top + need + (i == shown - 1 ? 1 : 0)
          key << left
          key << right
          key << notices.serial_at(i)
          key << notices.level_at(i)
          key << 0
          key << 0
          key << 0
          key << -1
          key << 0
          top += need
          i += 1
        end
      end

      # The width of the notice frame: the widest text and four, at most
      # NOTICE_WIDEST and half the screen, at least NOTICE_MIN_WIDTH.
      #: (Integer) -> Integer
      def notice_width(cols)
        widest = 0
        i = 0
        while i < @notices.count
          width = Domain::DisplayWidth.text_width(@notices.text_at(i), 0)
          widest = width if width > widest
          i += 1
        end
        width = widest + 4
        width = NOTICE_WIDEST if width > NOTICE_WIDEST
        half = cols / 2
        half = NOTICE_MIN_WIDTH if half < NOTICE_MIN_WIDTH
        width = half if width > half
        width = NOTICE_MIN_WIDTH if width < NOTICE_MIN_WIDTH
        width
      end

      # Each notification box of the float key: every row when full, else
      # only the rows painted again under it in this frame.
      #: (Domain::Frame, Array[Integer], Integer, bool) -> void
      def paint_notices(frame, repainted, cols, full)
        key = @key
        n = 0
        b = @notice_from / STRIDE
        while b < FloatPainter.box_count(key)
          top = FloatPainter.box_top(key, b)
          bottom = FloatPainter.box_bottom(key, b)
          closes = b == FloatPainter.box_count(key) - 1
          r = top
          while r < bottom
            paint_notice_row(frame, n, r, top, bottom, closes, FloatPainter.box_left(key, b), FloatPainter.box_right(key, b), cols) if full || repainted[r] == 1
            r += 1
          end
          b += 1
          n += 1
        end
      end

      # One row of notification n's box from left to the column before
      # right: its top border, the first notice's corners and the later
      # ones' tees, with its level's glyph on it as the title; one of its
      # text rows, the last of the three ending in a dim mark when the text
      # goes on; or, under the last notice (closes), the frame's bottom
      # border.
      #: (Domain::Frame, Integer, Integer, Integer, Integer, bool, Integer, Integer, Integer) -> void
      def paint_notice_row(frame, n, r, top, bottom, closes, left, right, cols)
        mend_edges(frame, r, left, right, cols)
        plain = @plain
        last = right - 1
        border = plain ? Domain::Highlight::NORMAL : Domain::Highlight::FLOAT_BORDER
        if r == top
          if n == 0
            paint_edge(frame, r, left, last, r, -1, border, @border)
          else
            paint_rule(frame, r, left, last, border)
          end
          level = @notices.level_at(n)
          paint_title(frame, r, left, last, notice_glyph(level), plain ? Domain::Highlight::NORMAL : notice_group(level) + Domain::Highlight::FLOAT_LAYER)
        elsif closes && r == bottom - 1
          paint_edge(frame, r, left, last, -1, r, border, @border)
        else
          text = plain ? Domain::Highlight::NORMAL : Domain::Highlight::NORMAL_FLOAT
          frame.blank(r, left + 1, last)
          frame.fill(r, left + 1, last, text)
          paint_edge(frame, r, left, last, -1, -1, border, @border)
          paint_notice_text(frame, n, r - top - 1, r, left, last, text)
        end
      end

      # Text row k (0-based) of notification n at screen row r, from the
      # text column left + 2 to the cell before the padding: its words
      # from where the row before ended; the third row, when the text goes
      # on, cut short of the mark's cells and ending in the mark, dim, on
      # the cell after the text with its trailing blanks left out.
      #: (Domain::Frame, Integer, Integer, Integer, Integer, Integer, Integer) -> void
      def paint_notice_text(frame, n, k, r, left, last, hl)
        text = @notices.text_at(n)
        room = last - left - 3
        from = Domain::Notices.start_of(text, k, room)
        marked = k == Domain::Notices::ROWS - 1 && Domain::Notices.cut?(text, room)
        mark = @ascii ? 3 : 1
        stop = marked ? Domain::Notices.cut_end(text, from, room - mark) : Domain::Notices.row_end(text, from, room)
        limit = left + 2 + Domain::DisplayWidth.text_width(text, from) - Domain::DisplayWidth.text_width(text, stop)
        x = frame.put_from(r, left + 2, text, from, hl, limit)
        return unless marked
        dim = @plain ? Domain::Highlight::NORMAL : Domain::Highlight::MESSAGE_DIM + Domain::Highlight::FLOAT_LAYER
        if @ascii
          frame.put_code(r, x, 0x2E, 1, dim)
          frame.put_code(r, x + 1, 0x2E, 1, dim)
          frame.put_code(r, x + 2, 0x2E, 1, dim)
        else
          frame.put_code(r, x, 0x2026, 1, dim)
        end
      end

      # A border row that joins the notice above to the one below: a tee
      # on each side and the edge between, in hl.
      #: (Domain::Frame, Integer, Integer, Integer, Integer) -> void
      def paint_rule(frame, r, left, last, hl)
        frame.put_code(r, left, @tee_left, 1, hl)
        frame.put_code(r, last, @tee_right, 1, hl)
        code = @border[Domain::BorderStyle::HORIZONTAL]
        c = left + 1
        while c < last
          frame.put_code(r, c, code, 1, hl)
          c += 1
        end
      end

      # One row of a box's border from left to last in hl, in the border
      # glyphs given: on its top or bottom row the corners and the edge
      # between them, on any other row its two sides.
      #: (Domain::Frame, Integer, Integer, Integer, Integer, Integer, Integer, Array[Integer]) -> void
      def paint_edge(frame, r, left, last, top, bottom, hl, glyphs)
        if r == top || r == bottom
          upper = r == top
          corner = glyphs[upper ? Domain::BorderStyle::TOP_LEFT : Domain::BorderStyle::BOTTOM_LEFT]
          other = glyphs[upper ? Domain::BorderStyle::TOP_RIGHT : Domain::BorderStyle::BOTTOM_RIGHT]
          tee = glyphs[upper ? Domain::BorderStyle::TEE_DOWN : Domain::BorderStyle::TEE_UP]
          frame.put_code(r, left, joined?(frame, r, left, other, hl) ? tee : corner, 1, hl)
          frame.put_code(r, last, joined?(frame, r, last, corner, hl) ? tee : other, 1, hl)
          code = glyphs[Domain::BorderStyle::HORIZONTAL]
          c = left + 1
          while c < last
            frame.put_code(r, c, code, 1, hl)
            c += 1
          end
        else
          code = glyphs[Domain::BorderStyle::VERTICAL]
          frame.put_code(r, left, code, 1, hl)
          frame.put_code(r, last, code, 1, hl)
        end
      end

      # Whether the cell of the row at col holds the opposite corner, in
      # hl, of another box: this box's corner lies on it, so the two share
      # an edge and the cell is a tee.
      #: (Domain::Frame, Integer, Integer, Integer, Integer) -> bool
      def joined?(frame, r, col, opposite, hl)
        frame.code_at(r, col) == opposite && frame.hl_at(r, col) == hl
      end

      # The glyph of a notification level, kept in three strings so that
      # configure, which runs for every frame, allocates no array.
      #: (Integer) -> String
      def notice_glyph(level)
        return @glyph_error if level == Domain::MessageHistory::ERROR
        return @glyph_warning if level == Domain::MessageHistory::WARNING
        @glyph_info
      end

      # The diagnostic group of a notification level's title, before its
      # float layer, which puts it on the float's fill.
      #: (Integer) -> Integer
      def notice_group(level)
        return Domain::Highlight::DIAGNOSTIC_ERROR if level == Domain::MessageHistory::ERROR
        return Domain::Highlight::DIAGNOSTIC_WARN if level == Domain::MessageHistory::WARNING
        Domain::Highlight::DIAGNOSTIC_INFO
      end

      # The window text behind a modal float in the GUIDE tone: every cell
      # of the rows above the message row that holds a glyph in Normal, a
      # line number (LineNr, the bold CursorLineNr, the fifth number), a
      # sign (SignColumn, a diagnostic's, a change's), a syntax, icon, or
      # markup group, or a diff's Added, Removed, or Folded takes IblIndent,
      # whose foreground is GUIDE. The cursor line's layer is dropped, so no
      # line and no bold number shows behind the float and a blank on the
      # cursor line takes the plain background; a sidebar's layer stays.
      # Other blanks, the bars, and the tab row's groups stay as they are.
      #: (Domain::Frame, Integer, Integer) -> void
      def dim_behind(frame, rows, cols)
        r = 0
        while r < rows - 1
          c = 0
          while c < cols
            hl = frame.hl_at(r, c)
            base = Domain::Highlight.base(hl)
            layer = hl - base
            if dimmable?(base)
              if frame.code_at(r, c) != 0x20
                frame.set_hl(r, c, Domain::Highlight::INDENT_GUIDE + (layer == Domain::Highlight::CURSOR_LINE_LAYER ? 0 : layer))
              elsif layer == Domain::Highlight::CURSOR_LINE_LAYER
                frame.set_hl(r, c, Domain::Highlight::NORMAL)
              end
            end
            c += 1
          end
          r += 1
        end
      end

      # Whether a group is window text, a number, or a sign, the groups the
      # quiet backdrop draws in the GUIDE tone.
      #: (Integer) -> bool
      def dimmable?(base)
        h = Domain::Highlight
        return true if base == h::NORMAL || base == h::LINE_NUMBER || base == h::CURSOR_LINE_NUMBER || base == h::LINE_NUMBER_FIFTH
        return true if base == h::SIGN_COLUMN || base == h::CHANGED
        return true if base >= h::DIAGNOSTIC_ERROR && base <= h::DIAGNOSTIC_HINT
        h.tokenizer_group?(base)
      end

      # Each float in drawing order, one whose box leaves the screen above
      # the message row skipped: every row of it when full, else only the
      # rows painted again under it in this frame.
      #: (Domain::Frame, Domain::FloatLayer, Array[Integer], Integer, Integer, Integer, bool) -> void
      def paint_floats(frame, floats, repainted, tabstop, rows, cols, full)
        i = 0
        while i < floats.count
          float = floats.at(i)
          if float.box_top >= 0 && float.box_left >= 0 && float.box_bottom < rows && float.box_right <= cols
            r = float.box_top
            while r < float.box_bottom
              paint_float_row(frame, float, r, tabstop, cols) if full || repainted[r] == 1
              r += 1
            end
          end
          i += 1
        end
      end

      # The depth step under each modal float: the cells one column to the
      # right of the boxes that start on its top row and one row below
      # them, from the row after the top and the column after the left
      # corner, in the SHADOW group (SHADOW_FG on SHADOW) with the light
      # shade glyph, a space under option.icons ascii. A step that would
      # leave the screen or reach the status bar is not drawn. The boxes of
      # the finder's two panes are one block, so the step lies under both.
      #: (Domain::Frame, Domain::FloatLayer, Array[Integer], Integer, Integer, bool) -> void
      def paint_steps(frame, floats, repainted, rows, cols, full)
        i = 0
        while i < floats.count
          float = floats.at(i)
          if float.modal
            top = float.box_top
            left = float.box_left
            right = float.box_right
            bottom = float.box_bottom
            j = 0
            while j < floats.count
              other = floats.at(j)
              if other.box_top == top && other.box_left >= left && other.box_left < float.box_right
                right = other.box_right if other.box_right > right
                bottom = other.box_bottom if other.box_bottom > bottom
              end
              j += 1
            end
            paint_step(frame, repainted, top, left, right, bottom, rows, cols, full)
          end
          i += 1
        end
      end

      # The step of a block of boxes from top to the row before bottom and
      # from left to the column before right: its right column and its
      # bottom row.
      #: (Domain::Frame, Array[Integer], Integer, Integer, Integer, Integer, Integer, Integer, bool) -> void
      def paint_step(frame, repainted, top, left, right, bottom, rows, cols, full)
        return if top < 0 || left < 0 || right >= cols || bottom >= rows - 2
        glyph = @ascii ? 0x20 : STEP_GLYPH
        r = top + 1
        while r <= bottom
          if full || repainted[r] == 1
            if r == bottom
              c = left + 1
              while c <= right
                frame.put_code(r, c, glyph, 1, Domain::Highlight::SHADOW)
                c += 1
              end
            else
              frame.put_code(r, right, glyph, 1, Domain::Highlight::SHADOW)
            end
          end
          r += 1
        end
      end

      # One row of a float's box: its text, its padding, and the fill of
      # its group across both, a documentation row's styles on the float
      # layer (only a selected row's bar and label when plain, NO_COLOR), then its
      # border and, on the top edge, its title.
      #: (Domain::Frame, Domain::FloatWindow, Integer, Integer, Integer) -> void
      def paint_float_row(frame, float, r, tabstop, cols)
        mend_edges(frame, r, float.box_left, float.box_right, cols)
        window = float.window
        if float.wrap
          paint_wrapped_row(frame, float, r, tabstop) if r >= window.row && r < window.row + window.height
        elsif r >= window.row && r < window.row + window.height
          x = window.col
          width = window.width
          inner_left = x - Domain::FloatWindow::PAD
          inner_right = x + width + Domain::FloatWindow::PAD
          buffer = window.buffer
          row = window.top + r - window.row
          text = row < buffer.line_count
          shown = width
          if text
            decoded = @cache.fetch(buffer.line(row), tabstop)
            shown = kept_cells(float, decoded, width, window.left)
            @lines.paint_text(frame, r, x, decoded, shown, window.left)
            frame.blank(r, x + shown, x + width) if shown < width
          else
            frame.blank(r, x, x + width)
          end
          frame.blank(r, inner_left, x)
          frame.blank(r, x + width, inner_right)
          frame.fill(r, inner_left, inner_right, float_group(float, row))
          chosen = float.menu? && row == float.selected
          paint_label(frame, r, x, width) if chosen
          if text && buffer.styled?
            line = buffer.line(row)
            @lines.paint_tokens(frame, r, x, @cache.fetch(line, tabstop), shown, window.left, buffer.style_at(row, line).tokens, Domain::Highlight::FLOAT_LAYER, @plain)
          end
          paint_cut(frame, r, x, shown) if shown < width
          paint_extra(frame, r, x, width) if chosen && text && buffer.styled?
          paint_bar(frame, r, float.barred ? x : inner_left, x) if chosen
          paint_mark(frame, float, r, x, width) if row == 0 && float.marked?
        end
        paint_border_row(frame, float, r) if float.edged?
      end

      # A row of a wrapping float: the piece of a line the float's pieces
      # (FloatWrap, built only when stale) give it, or a blank row. The first
      # piece of a line is painted whole from the text area's first cell,
      # mark column included; a further piece after the faint mark of a
      # wrapped row and a space in the mark column and the hang, the
      # characters from its first display column. Nothing is cut: the
      # pieces fit the room. The tokens of the line's styles follow, as on
      # any row.
      #: (Domain::Frame, Domain::FloatWindow, Integer, Integer) -> void
      def paint_wrapped_row(frame, float, r, tabstop)
        window = float.window
        x = window.col
        width = window.width
        frame.blank(r, x - Domain::FloatWindow::PAD, x + width + Domain::FloatWindow::PAD)
        pieces = Domain::FloatWrap.pieces(float, @cache, tabstop)
        at = (r - window.row) * Domain::FloatWrap::STRIDE
        if at + 3 >= pieces.length
          frame.fill(r, x - Domain::FloatWindow::PAD, x + width + Domain::FloatWindow::PAD, Domain::Highlight::NORMAL_FLOAT)
          return
        end
        line = pieces[at]
        from = pieces[at + 1]
        to = pieces[at + 2]
        hang = pieces[at + 3]
        buffer = window.buffer
        decoded = @cache.fetch(buffer.line(line), tabstop)
        first = from == 0
        shift = first ? 0 : Domain::FloatWrap::LEAD + hang
        @lines.paint_text(frame, r, x + shift, decoded, to - from, from)
        frame.fill(r, x - Domain::FloatWindow::PAD, x + width + Domain::FloatWindow::PAD, Domain::Highlight::NORMAL_FLOAT)
        if buffer.styled?
          @lines.paint_tokens(frame, r, x + shift, decoded, to - from, from, buffer.style_at(line, buffer.line(line)).tokens, Domain::Highlight::FLOAT_LAYER, @plain)
        end
        return if first
        group = @plain ? Domain::Highlight::NORMAL_FLOAT : Domain::Highlight::MESSAGE_DIM + Domain::Highlight::FLOAT_LAYER
        frame.put_code(r, x, @dots ? Domain::FloatWrap::ASCII_MARK : Domain::FloatWrap::MARK, 1, group)
      end

      # The cells of a float row's text that keep its characters: all of
      # width, or, for a row of a float that is not a menu whose text is
      # wider than that, width less the cells of the cut mark (one, three
      # under option.icons ascii, which NO_COLOR does not set), so a
      # preview, which cannot scroll, shows that the line goes on. A text
      # area no wider than the mark is cut clean.
      #: (Domain::FloatWindow, Domain::DecodedLine, Integer, Integer) -> Integer
      def kept_cells(float, decoded, width, left)
        return width if float.menu? || decoded.width - left <= width
        cells = @dots ? CUT_ASCII_CELLS : 1
        width > cells ? width - cells : width
      end

      # The cut mark of a float row whose characters were kept on shown
      # cells from x: the spaces the kept cells end in
      # trimmed (never back past x), then one dim ellipsis right after the
      # last kept character, three dots under ASCII, on the last text cell
      # at the latest, after the row's tokens so none covers it. Under
      # plain (NO_COLOR) the row's own group keeps the cell. One put_code a
      # cut row, nothing allocated.
      #: (Domain::Frame, Integer, Integer, Integer) -> void
      def paint_cut(frame, r, x, shown)
        stop = x + shown
        stop -= 1 while stop > x && frame.code_at(r, stop - 1) == 32
        group = @plain ? Domain::Highlight::NORMAL_FLOAT : Domain::Highlight::MESSAGE_DIM + Domain::Highlight::FLOAT_LAYER
        if @dots
          k = 0
          while k < CUT_ASCII_CELLS
            frame.put_code(r, stop + k, 46, 1, group)
            k += 1
          end
        else
          frame.put_code(r, stop, CUT_MARK, 1, group)
        end
      end

      # A menu's selected row as design section 5 draws a selected list
      # row, the label across the text cells in PmenuLabelSel, bold on the
      # fill; the tokens and spans of the row come after it.
      #: (Domain::Frame, Integer, Integer, Integer) -> void
      def paint_label(frame, r, x, width)
        frame.fill(r, x, x + width, Domain::Highlight::POPUP_MENU_LABEL_SELECTED)
      end

      # The dim cells of a menu's selected row in their selected form: a
      # cell in PmenuExtra, which the row's tokens drew over its label
      # fill, takes PmenuExtraSel on the float layer.
      #: (Domain::Frame, Integer, Integer, Integer) -> void
      def paint_extra(frame, r, x, width)
        c = x
        while c < x + width
          if frame.hl_at(r, c) == Domain::Highlight::POPUP_MENU_EXTRA + Domain::Highlight::FLOAT_LAYER
            frame.set_hl(r, c, Domain::Highlight::POPUP_MENU_EXTRA_SELECTED + Domain::Highlight::FLOAT_LAYER)
          end
          c += 1
        end
      end

      # The bar of a menu's selected row in PmenuMarkSel, at the cell given
      # (the padding cell at the left of the text, or the first text cell
      # of a barred float, whose rows keep two cells for it), unless the
      # row marks itself: its text starts with a bar or its first cell is
      # in PmenuMarkSel (the finder's rows, a plugin's own mark).
      #: (Domain::Frame, Integer, Integer, Integer) -> void
      def paint_bar(frame, r, at, x)
        return if frame.code_at(r, x) == BAR || Domain::Highlight.base(frame.hl_at(r, x)) == Domain::Highlight::POPUP_MENU_MARK_SELECTED
        frame.put_code(r, at, @bar, 1, Domain::Highlight::POPUP_MENU_MARK_SELECTED)
      end

      # The marked columns of a float's first row in Visual, within its
      # text area of width cells from x.
      #: (Domain::Frame, Domain::FloatWindow, Integer, Integer, Integer) -> void
      def paint_mark(frame, float, r, x, width)
        left = float.window.left
        from = x + float.mark_from - left
        to = x + float.mark_to - left
        from = x if from < x
        to = x + width if to > x + width
        frame.fill(r, from, to, Domain::Highlight::VISUAL) if to > from
      end

      # The group of a float's text row: NormalFloat, or for a menu Pmenu
      # and PmenuSel on its selected row, the fill of its padding.
      #: (Domain::FloatWindow, Integer) -> Integer
      def float_group(float, row)
        return Domain::Highlight::NORMAL_FLOAT unless float.menu?
        row == float.selected ? Domain::Highlight::POPUP_MENU_SELECTED : Domain::Highlight::POPUP_MENU
      end

      # Blanks the halves of wide characters a box cuts at its edges, so
      # no cell is left holding half of one.
      #: (Domain::Frame, Integer, Integer, Integer, Integer) -> void
      def mend_edges(frame, row, left, right, cols)
        frame.blank(row, left - 1, left) if left > 0 && frame.width_at(row, left - 1) == 2
        frame.blank(row, right, right + 1) if right < cols && frame.width_at(row, right) == 0
      end

      # The border cells of one row of a float's box in FloatBorder, in
      # the float's own border style or the frame's, and, on its top
      # edge, its title from the left corner.
      #: (Domain::Frame, Domain::FloatWindow, Integer) -> void
      def paint_border_row(frame, float, r)
        left = float.box_left
        last = float.box_right - 1
        top = float.box_top
        style = float.border_style
        glyphs = style.empty? ? @border : Domain::BorderStyle.glyphs(style, @ascii)
        paint_edge(frame, r, left, last, top, float.box_bottom - 1, Domain::Highlight::FLOAT_BORDER, glyphs)
        title = float.spec.title
        paint_title(frame, r, left, last, title, Domain::Highlight::FLOAT_TITLE) if r == top && !title.empty?
        footer = float.footer
        paint_title(frame, r, left, last, footer, footer_group) if r == float.box_bottom - 1 && !footer.empty?
      end

      # The group of a footer: the dim group on the float, the title's
      # when plain.
      #: () -> Integer
      def footer_group
        @plain ? Domain::Highlight::FLOAT_TITLE : Domain::Highlight::MESSAGE_DIM + Domain::Highlight::FLOAT_LAYER
      end

      # A title (or a footer, on the bottom edge) between the corners at
      # left and last, from the cell after
      # the left corner with a blank on each side, cut to the cells between
      # the corners, in hl: FloatTitle for a float, the severity's group for
      # a notification. A last word that starts with a digit is the count
      # (`Files 2069`, `Commands 3/120`), drawn dim in MsgDim except when
      # plain. Walked by bytes, so nothing is allocated.
      #: (Domain::Frame, Integer, Integer, Integer, String, Integer) -> void
      def paint_title(frame, r, left, last, title, hl)
        room = last - left - 1
        return if room < 3
        width = Domain::DisplayWidth.text_width(title, 0) + 2
        width = room if width > room
        limit = left + width
        frame.put_code(r, left + 1, 0x20, 1, hl)
        split = count_at(title)
        if split < title.bytesize && !@plain
          named = left + 2 + Domain::DisplayWidth.text_width(title, 0) - Domain::DisplayWidth.text_width(title, split)
          stop = frame.put_within(r, left + 2, title, hl, named < limit ? named : limit)
          stop = frame.put_from(r, stop, title, split, Domain::Highlight::MESSAGE_DIM + Domain::Highlight::FLOAT_LAYER, limit) if stop == named
        else
          stop = frame.put_within(r, left + 2, title, hl, limit)
        end
        frame.put_code(r, stop, 0x20, 1, hl)
      end

      # The byte where the count of a title starts, its last word when that
      # starts with a digit and follows another word; the title's size when
      # it has none.
      #: (String) -> Integer
      def count_at(title)
        space = title.rindex(" ")
        return title.bytesize if space.nil?
        first = title.getbyte(space + 1).to_i
        first >= 48 && first <= 57 ? space + 1 : title.bytesize
      end
    end
  end
end
