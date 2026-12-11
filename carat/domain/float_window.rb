require_relative "window"
require_relative "float_spec"
require_relative "border_style"

module Carat
  module Domain
    # A window drawn over the layout of its tab page, with the spec that
    # places it. The window's rectangle is the float's text area, set by
    # place at every arrange; PAD columns of padding stand on its left
    # and its right, and the border, when the spec asks for one and the
    # border style draws an edge, takes edge cells around that. A float
    # that is a menu (the completion popup) has its selected row in
    # selected, drawn in PmenuSel and its other rows in Pmenu; any other
    # float has -1 there. A float may mark the display columns mark_from
    # up to mark_to of its buffer's first row (the active parameter of a
    # signature), drawn in Visual; -1 for none. style_count counts the
    # styles and border styles a plugin gave the float (style_float and
    # set_float_border), so the presenter's float key moves when only
    # the styles changed. border_style is the border style a plugin gave
    # the float, "" for option.winborder. A centered float (the palette)
    # has its column computed by place from its box at every arrange, so
    # it is centered at show and after a resize, the spec's column
    # unused. A modal float (the palette, a plugin float attached to a
    # prompt) has the screen behind it dimmed; every other float does not.
    # footer is the text a plugin gave the bottom edge (set_float_footer),
    # "" for none. A barred float (the palette) keeps the two cells at the
    # left of every row's text for the selected row's bar, so the painter
    # draws that bar in the first of them, the mark column, and not in the
    # padding cell. A wrapping float (wrap, a plugin's open_float option)
    # shows a line longer than its text room on further rows, the
    # FloatWrap rules: pieces holds the rows from the window's top, four
    # integers a row (line, first display column, column after the last,
    # hang), built again by FloatWrap when the buffer, the top, the size,
    # or the tabstop in piece_key changed, so a frame builds nothing;
    # NO_PIECES until the first build.
    # A Struct record: mutable, with a reader and a writer per
    # member.
    class FloatWindow < Struct.new(:window, :spec, :selected, :mark_from, :mark_to, :edge, :centered, :style_count, :border_style, :modal, :footer, :barred, :wrap, :pieces, :piece_key, keyword_init: true)
      # The columns of padding on each side of the text area.
      PAD = 1
      # The empty pair every float starts with as its pieces and key, one
      # array shared and never written to: FloatWrap gives a wrapping float
      # its own pair when it first builds the float's rows, so a float that
      # does not wrap, one the palette and the popup make a key, allocates
      # no array for them.
      NO_PIECES = Array.new(0, 0)
      # The cells an editor-anchored box keeps from each side of the area
      # it is placed in, when the area holds the box and its margin; a
      # cursor-anchored box follows its anchor cell to the area's edge,
      # except that its right border, when it has one, keeps MARGIN cells
      # from the edge: the box moves left to cols - 2.
      MARGIN = 1

      # @rbs @window: Window
      # @rbs @spec: FloatSpec
      # @rbs @selected: Integer
      # @rbs @mark_from: Integer
      # @rbs @mark_to: Integer
      # @rbs @edge: Integer
      # @rbs @centered: bool
      # @rbs @style_count: Integer
      # @rbs @border_style: String
      # @rbs @modal: bool
      # @rbs @footer: String
      # @rbs @barred: bool
      # @rbs @wrap: bool
      # @rbs @pieces: Array[Integer]
      # @rbs @piece_key: Array[Integer]

      #: (window: Window, spec: FloatSpec) -> void
      def initialize(window:, spec:)
        super(window: window, spec: spec, selected: -1, mark_from: -1, mark_to: -1, edge: spec.edge, centered: false, style_count: 0, border_style: "", modal: false, footer: "", barred: false, wrap: false, pieces: NO_PIECES, piece_key: NO_PIECES)
      end

      # The columns a box's frame takes beside its text: the padding on
      # each side and, with an edge of one cell, the border on each side.
      #: (Integer) -> Integer
      def self.frame_width(edge)
        2 * (edge + PAD)
      end

      # The widest text a bordered float can show on a screen of cols
      # columns: the screen less its margin and its frame, the border
      # counted when the style draws an edge. Every float sized to the
      # screen asks this, so place never cuts a row it laid out.
      #: (Integer, String) -> Integer
      def self.text_room(cols, style)
        cols - 2 * MARGIN - frame_width(BorderStyle.edged?(style) ? 1 : 0)
      end

      # The column offset of a cursor popup's box from its anchor cell,
      # the minus of the cells before its first text column (the border
      # when the float has one, then the padding), so that column is the
      # cursor's.
      #: (Integer) -> Integer
      def self.anchor_col(edge)
        -(edge + PAD)
      end

      # The border style the float draws: its own, or winborder when it
      # has none.
      #: (String) -> String
      def style_under(winborder)
        border_style.empty? ? winborder : border_style
      end

      # Whether the float marks columns of its first row.
      #: () -> bool
      def marked?
        mark_from >= 0 && mark_to > mark_from
      end

      # Whether the float is a menu with a selected row.
      #: () -> bool
      def menu?
        selected >= 0
      end

      #: () -> Integer
      def id
        window.id
      end

      # Places the box with its corner at the spec's offset from the
      # anchor cell (top, left), or centered when the float is, inside
      # rows by cols cells, less MARGIN on each side for an editor-anchored
      # box, with an edge when the spec asks for a border and edged (the
      # border style draws one): its size is cut to fit first, then its
      # corner moved in, so the whole box shows whenever the area holds a
      # one-cell text area, its padding, and its border.
      #: (Integer, Integer, Integer, Integer, bool) -> void
      def place(top, left, rows, cols, edged)
        self.edge = edged ? spec.edge : 0
        margin = spec.cursor_anchored? ? 0 : MARGIN
        right = spec.cursor_anchored? && edge > 0 ? MARGIN : margin
        frame = FloatWindow.frame_width(edge)
        height = fit(spec.height, rows - 2 * margin - 2 * edge)
        width = fit(spec.width, cols - margin - right - frame)
        box_col = centered ? (cols - width - frame) / 2 : left + spec.col
        box_row = shift(top + spec.row, height + 2 * edge, rows, margin, margin)
        box_col = shift(box_col, width + frame, cols, margin, right)
        window.row = box_row + edge
        window.col = box_col + edge + PAD
        window.height = height
        window.width = width
      end

      # Whether the box has a border drawn around it.
      #: () -> bool
      def edged?
        edge > 0
      end

      # The first screen row of the box, border included.
      #: () -> Integer
      def box_top
        window.row - edge
      end

      # The screen row after the box.
      #: () -> Integer
      def box_bottom
        window.row + window.height + edge
      end

      # The first screen column of the box, border and padding included.
      #: () -> Integer
      def box_left
        window.col - edge - PAD
      end

      # The screen column after the box.
      #: () -> Integer
      def box_right
        window.col + window.width + edge + PAD
      end

      private

      #: (Integer, Integer) -> Integer
      def fit(size, room)
        return 1 if room < 1
        size > room ? room : size
      end

      # The corner at moved in so a box of size cells lies inside room
      # less margin before it and after it, or inside room when it cannot
      # hold the box and its margins.
      #: (Integer, Integer, Integer, Integer, Integer) -> Integer
      def shift(at, size, room, margin, after)
        fits = size + margin + after <= room
        low = fits ? margin : 0
        high = room - (fits ? after : 0)
        at = high - size if at + size > high
        at < low ? low : at
      end
    end
  end
end
