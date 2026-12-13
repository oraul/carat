require_relative "../domain/syntax_line"
require_relative "../domain/diagnostic"

module Carat
  module Adapters
    # What each window row segment of one frame shows, kept beside the
    # frame by the frame presenter so it can tell which segments to paint
    # and which rows changed. A segment is the part of a frame row inside
    # one window, indexed row * slots + the window's place in the layout
    # order, slots being at least the number of windows. For each
    # it keeps every input of its cells: the line string it drew (compared
    # by identity, since lines are never changed in place; TILDE for a row
    # past the end of the buffer, BLANK for one in a sidebar, UNSET for nothing painted), the window's
    # horizontal scroll, width, and gutter width, the line number, the
    # sign shown and its highlight group, the selected display columns
    # and the line end cell, the cursor's column on the cursor row, the
    # highlight layer it was lifted onto (0 for none), the syntax entry
    # whose tokens it was painted with (by identity, SyntaxLine::NONE for
    # none), and the stamp of the search highlighting it shows (0 for
    # none), the key of its indent guides (0 for none, IndentGuides#key), the
    # columns of the matching brackets it shows (0 for none), the diagnostic
    # of its row (by identity, Diagnostic::NONE for none);
    # and, to recognize a scroll, the window id and its first visible row.
    class PaintedRows
      UNSET = String.new("unset")
      TILDE = String.new("tilde")
      BLANK = String.new("blank")

      attr_reader :size #: Integer
      attr_reader :slots #: Integer

      # @rbs @lines: Array[String]
      # @rbs @lefts: Array[Integer]
      # @rbs @widths: Array[Integer]
      # @rbs @gutters: Array[Integer]
      # @rbs @numbers: Array[Integer]
      # @rbs @signs: Array[String]
      # @rbs @sign_groups: Array[Integer]
      # @rbs @sel_froms: Array[Integer]
      # @rbs @sel_tos: Array[Integer]
      # @rbs @sel_ends: Array[Integer]
      # @rbs @cursors: Array[Integer]
      # @rbs @layers: Array[Integer]
      # @rbs @owners: Array[Integer]
      # @rbs @tops: Array[Integer]
      # @rbs @syntaxes: Array[untyped] # a list of program objects behind a typed reader
      # @rbs @searches: Array[Integer]
      # @rbs @guides: Array[Integer]
      # @rbs @pairs: Array[Integer]
      # @rbs @diagnostics: Array[untyped] # a list of program objects behind a typed reader

      #: (rows: Integer, slots: Integer) -> void
      def initialize(rows:, slots:)
        size = rows * slots
        @size = size
        @slots = slots
        @lines = Array.new(size, UNSET)
        @lefts = Array.new(size, 0)
        @widths = Array.new(size, 0)
        @gutters = Array.new(size, 0)
        @numbers = Array.new(size, 0)
        @signs = Array.new(size, "")
        @sign_groups = Array.new(size, 0)
        @sel_froms = Array.new(size, 0)
        @sel_tos = Array.new(size, 0)
        @sel_ends = Array.new(size, 0)
        @cursors = Array.new(size, 0)
        @layers = Array.new(size, 0)
        @owners = Array.new(size, 0)
        @tops = Array.new(size, 0)
        @syntaxes = Array.new(size, Domain::SyntaxLine::NONE)
        @searches = Array.new(size, 0)
        @guides = Array.new(size, 0)
        @pairs = Array.new(size, 0)
        @diagnostics = Array.new(size, Domain::Diagnostic::NONE)
      end

      # The segment of a frame row in the window at a place of the layout
      # order.
      #: (Integer, Integer) -> Integer
      def index(row, slot)
        row * @slots + slot
      end

      # Forgets every segment, as after the geometry changed.
      #: () -> void
      def invalidate
        i = 0
        while i < @size
          @lines[i] = UNSET
          i += 1
        end
      end

      # Forgets the segments of one frame row, as after a float covered it.
      #: (Integer) -> void
      def forget(row)
        i = row * @slots
        last = i + @slots
        while i < last
          @lines[i] = UNSET
          i += 1
        end
      end

      # Whether segment i shows exactly this.
      #: (Integer, String, Integer, Integer, Integer, Integer, String, Integer, Integer, Integer, Integer, Integer, Integer, Domain::SyntaxLine, Integer, Integer, Integer, Domain::Diagnostic) -> bool
      def same?(i, line, left, width, gutter, number, sign, sign_group, sel_from, sel_to, sel_end, cursor, layer, syntax, search, guide, pair, diagnostic)
        @lines[i].equal?(line) && @lefts[i] == left && @widths[i] == width && @gutters[i] == gutter &&
          @numbers[i] == number && @sel_froms[i] == sel_from && @sel_tos[i] == sel_to && @sel_ends[i] == sel_end &&
          @cursors[i] == cursor && @layers[i] == layer && @signs[i] == sign && @sign_groups[i] == sign_group && syntax_at(i).equal?(syntax) && @searches[i] == search &&
          @guides[i] == guide && @pairs[i] == pair && diagnostic_at(i).equal?(diagnostic)
      end

      # The diagnostic segment i was painted with.
      #: (Integer) -> Domain::Diagnostic
      def diagnostic_at(i)
        @diagnostics[i]
      end

      # The syntax entry segment i was painted with.
      #: (Integer) -> Domain::SyntaxLine
      def syntax_at(i)
        @syntaxes[i]
      end

      # Records what segment i shows.
      #: (Integer, String, Integer, Integer, Integer, Integer, String, Integer, Integer, Integer, Integer, Integer, Integer, Domain::SyntaxLine, Integer, Integer, Integer, Domain::Diagnostic) -> void
      def store(i, line, left, width, gutter, number, sign, sign_group, sel_from, sel_to, sel_end, cursor, layer, syntax, search, guide, pair, diagnostic)
        @lines[i] = line
        @lefts[i] = left
        @widths[i] = width
        @gutters[i] = gutter
        @numbers[i] = number
        @signs[i] = sign
        @sign_groups[i] = sign_group
        @sel_froms[i] = sel_from
        @sel_tos[i] = sel_to
        @sel_ends[i] = sel_end
        @cursors[i] = cursor
        @layers[i] = layer
        @syntaxes[i] = syntax
        @searches[i] = search
        @guides[i] = guide
        @pairs[i] = pair
        @diagnostics[i] = diagnostic
        nil
      end

      # Records which window painted segment i and its first visible row.
      #: (Integer, Integer, Integer) -> void
      def place(i, owner, top)
        @owners[i] = owner
        @tops[i] = top
      end

      #: (Integer) -> bool
      def painted?(i)
        !@lines[i].equal?(UNSET)
      end

      #: (Integer) -> Integer
      def owner(i)
        @owners[i]
      end

      #: (Integer) -> Integer
      def top(i)
        @tops[i]
      end
    end
  end
end
