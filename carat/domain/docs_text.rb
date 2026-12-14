require_relative "syntax_line"
require_relative "syntax_lines"
require_relative "reading_links"
require_relative "highlight"

module Carat
  module Domain
    # Documentation laid out as rows with the spans of its markup: the
    # rows' text (texts); the spans as flat (row, start column, length, group id)
    # quads in code point columns, kept in the order they paint, so a
    # later span of a row is drawn over an earlier one; and per row the
    # language its fence names ("" outside fenced code or for a fence
    # that names none) and its fenced block's number (0 outside fenced
    # code), and whether it is a figure's row (a table or a code band,
    # which the reading surface places apart from the prose), and the
    # prefix of a row, the cells before its text as parse read it (bars,
    # spaces, a bullet or a mark, a code block's indent), which a wrapped
    # row hangs under ("" for a row with none, a figure's included), and
    # the numbers of the fenced blocks a syntax highlighter tokenized
    # (lit), which the reading surface draws with no label, and the names
    # of the footnotes in the order of their first use (notes) with whether
    # the icon set is plain (ascii), which number a reference and the marks
    # it is drawn with, and the level of the heading a row starts (headings,
    # 0 for any other row), which the reading view's winbar names its
    # section by (outline) and its heading keys step by (levels), and the
    # source line each row is drawn from (sources, 0-based as a buffer's
    # rows are), which add_row takes from line_at, the line the reader is
    # on, and, for a paragraph or quote that flows several source lines
    # into one row, the (row, column, line) triples of the columns where a
    # later line's text starts (flows), which source_at reads for a piece
    # of the row cut by wrap, and the links of the reading surface (links,
    # a ReadingLinks) with their targets and places, which move with the
    # spans, and per fenced block, in the order of their numbers, the
    # spaces its fence line is indented by, the cells of the list item's
    # text it stands in (both 0 for a block that is no item's), and the
    # source lines of its opening and its closing fence, -1 for a block no
    # fence closes (fences, four Integers per block), which the reading
    # surface's band reads.
    # MarkdownText builds one and wraps it into another; styles
    # gives a buffer its rows' tokens. A Struct record.
    class DocsText < Struct.new(:texts, :spans, :syntaxes, :blocks, :figures, :prefixes, :lit, :notes, :ascii, :headings, :sources, :flows, :line_at, :links, :fences, keyword_init: true)
      # @rbs @texts: Array[String]
      # @rbs @spans: Array[Integer]
      # @rbs @syntaxes: Array[String]
      # @rbs @blocks: Array[Integer]
      # @rbs @figures: Array[bool]
      # @rbs @prefixes: Array[String]
      # @rbs @lit: Array[Integer]
      # @rbs @notes: Array[String]
      # @rbs @ascii: bool
      # @rbs @headings: Array[Integer]
      # @rbs @sources: Array[Integer]
      # @rbs @flows: Array[Integer]
      # @rbs @line_at: Integer
      # @rbs @links: ReadingLinks
      # @rbs @fences: Array[Integer]

      SUPERSCRIPTS = ["⁰", "¹", "²", "³", "⁴", "⁵", "⁶", "⁷", "⁸", "⁹"]

      #: () -> void
      def initialize
        super()
        self.texts = []
        self.spans = Array.new(0, 0)
        self.syntaxes = []
        self.blocks = Array.new(0, 0)
        self.figures = Array.new(0, false)
        self.prefixes = []
        self.lit = Array.new(0, 0)
        self.notes = []
        self.ascii = false
        self.headings = Array.new(0, 0)
        self.sources = Array.new(0, 0)
        self.flows = Array.new(0, 0)
        self.line_at = 0
        self.links = ReadingLinks.new
        self.fences = Array.new(0, 0)
      end

      # Records the indent of the fence line that opens the next fenced
      # block and the cells of the item text it stands in, 0 and 0 for a
      # block outside an item, and the source line of that fence line; the
      # block has no closing fence line yet (note_fence_close).
      #: (Integer, Integer, Integer) -> void
      def note_fence(strip, column, line)
        fences << strip
        fences << column
        fences << line
        fences << -1
      end

      # Records the source line of the fence line that closes the last
      # fenced block noted.
      #: (Integer) -> void
      def note_fence_close(line)
        fences[fences.length - 1] = line if fences.length > 0
      end

      # The spaces the fence line of the fenced block of that number is
      # indented by when the block is in a list item, else 0.
      #: (Integer) -> Integer
      def fence_strip(block)
        at = (block - 1) * 4
        at >= 0 && at < fences.length ? fences[at] : 0
      end

      # The cells before the text of the list item the fenced block of that
      # number stands in, 0 for a block that is in none.
      #: (Integer) -> Integer
      def fence_column(block)
        at = (block - 1) * 4 + 1
        at >= 1 && at < fences.length ? fences[at] : 0
      end

      # The source line of the fence line that opens the fenced block of
      # that number, -1 for no such block.
      #: (Integer) -> Integer
      def fence_open(block)
        at = (block - 1) * 4 + 2
        at >= 2 && at < fences.length ? fences[at] : -1
      end

      # The source line of the fence line that closes the fenced block of
      # that number, -1 for a block no fence closes.
      #: (Integer) -> Integer
      def fence_close(block)
        at = (block - 1) * 4 + 3
        at >= 3 && at < fences.length ? fences[at] : -1
      end

      # The number of rows.
      #: () -> Integer
      def count
        texts.length
      end

      #: (Integer) -> String
      def line(row)
        texts[row]
      end

      # The language the fence of a row's block names, "" for none.
      #: (Integer) -> String
      def syntax(row)
        syntaxes[row]
      end

      # The number of a row's fenced block, 0 outside fenced code.
      #: (Integer) -> Integer
      def block(row)
        blocks[row]
      end

      # Adds a row and returns its index.
      #: (String, String, Integer) -> Integer
      def add_row(text, syntax, block)
        texts << text
        syntaxes << syntax
        blocks << block
        figures << false
        prefixes << ""
        headings << 0
        sources << line_at
        texts.length - 1
      end

      # The source line of a row.
      #: (Integer) -> Integer
      def source(row)
        sources[row]
      end

      # The first row drawn from the greatest source line at most line, a
      # blank row left out (it stands before the block whose line it
      # carries), 0 when no row is drawn from any.
      #: (Integer) -> Integer
      def row_of_line(line)
        found = 0
        best = -1
        row = 0
        while row < texts.length
          from = sources[row]
          if from <= line && from > best && !texts[row].empty?
            best = from
            found = row
          end
          row += 1
        end
        found
      end

      # Records that the text added to row from column col on came from
      # source line line.
      #: (Integer, Integer, Integer) -> void
      def note_flow(row, col, line)
        flows << row
        flows << col
        flows << line
      end

      # The source line of the piece of row that starts at column col: the
      # line of the last flow triple of the row at or before the column,
      # the row's own line when none. A binary search, the triples being in
      # the order of their rows and columns.
      #: (Integer, Integer) -> Integer
      def source_at(row, col)
        low = 0
        high = flows.length / 3
        while low < high
          mid = (low + high) / 2
          at = mid * 3
          if flows[at] < row || (flows[at] == row && flows[at + 1] <= col)
            low = mid + 1
          else
            high = mid
          end
        end
        return sources[row] if low == 0 || flows[(low - 1) * 3] != row
        flows[(low - 1) * 3 + 2]
      end

      # Whether a row is a heading's (the first row of a wrapped one).
      #: (Integer) -> bool
      def heading?(row)
        headings[row] > 0
      end

      # The level of the heading a row starts, 1 to 6, 0 for any other row.
      #: (Integer) -> Integer
      def level(row)
        headings[row]
      end

      # Marks a row as the first row of a heading of the level.
      #: (Integer, Integer) -> void
      def mark_heading(row, level)
        headings[row] = level
      end

      # One level per row for Buffer#levels: the level of the heading a row
      # starts, 0 for every other row.
      #: () -> Array[Integer]
      def levels
        out = Array.new(0, 0)
        row = 0
        while row < texts.length
          out << headings[row]
          row += 1
        end
        out
      end

      # One string per row for Buffer#outline: a heading's row without its
      # margin or lead, "" for every other row.
      #: () -> Array[String]
      def outline
        out = [""]
        out.clear
        row = 0
        while row < texts.length
          out << (headings[row] > 0 ? texts[row].strip : "")
          row += 1
        end
        out
      end

      # The prefix of a row, "" for a row with none.
      #: (Integer) -> String
      def prefix(row)
        prefixes[row]
      end

      # Gives a row its prefix, the cells before its text.
      #: (Integer, String) -> void
      def set_prefix(row, text)
        prefixes[row] = text
      end

      # Records that the highlighter tokenized the fenced block of that
      # number.
      #: (Integer) -> void
      def mark_lit(block)
        lit << block unless lit?(block)
        nil
      end

      # Whether the highlighter tokenized the fenced block of that number.
      #: (Integer) -> bool
      def lit?(block)
        lit.include?(block)
      end

      # The number of the footnote named name, 1 for the first name used:
      # a name not used before is added.
      #: (String) -> Integer
      def note_number(name)
        found = notes.index(name)
        return found.to_i + 1 unless found.nil?
        notes << name
        notes.length
      end

      # The mark of footnote number n: its digits as superscripts, or a
      # caret and the digits when the icon set is plain.
      #: (Integer) -> String
      def note_mark(n)
        out = ascii ? +"^" : +""
        digits = n.to_s
        i = 0
        while i < digits.length
          digit = digits.getbyte(i).to_i - 0x30
          out << (ascii ? digits[i].to_s : SUPERSCRIPTS[digit])
          i += 1
        end
        out
      end

      # Whether a row is a figure's: a table row or a code band row.
      #: (Integer) -> bool
      def figure?(row)
        figures[row]
      end

      # Makes the rows from row on figure rows.
      #: (Integer) -> void
      def mark_figures(row)
        i = row
        while i < figures.length
          figures[i] = true
          i += 1
        end
      end

      # Starts each non-empty row with as many spaces as starts holds for
      # it (one count per row, 0 for a row that stays) and moves its spans
      # right by as many, in one pass over the spans.
      #: (Array[Integer]) -> void
      def shift_rows(starts)
        row = 0
        while row < texts.length
          cells = starts[row]
          texts[row] = (" " * cells) + texts[row] if cells > 0 && !texts[row].empty?
          row += 1
        end
        i = 0
        while i + 3 < spans.length
          spans[i + 1] += starts[spans[i]]
          i += 4
        end
        links.shift(starts)
      end

      # Joins text to the end of the last row, in place: a flowing
      # paragraph or quote adds a line at a time, so the row is grown, not
      # copied at each line.
      #: (String) -> void
      def append_to_last(text)
        texts[texts.length - 1] << text
      end

      # Adds a span of the row over the columns [from, to), when it holds
      # any.
      #: (Integer, Integer, Integer, Integer) -> void
      def add_span(row, from, to, group)
        return nil unless to > from
        spans << row
        spans << from
        spans << to - from
        spans << group
        nil
      end

      # Drops the spans of the rows from row on, which are the last ones
      # while rows are added in order.
      #: (Integer) -> void
      def drop_spans(row)
        while spans.length >= 4 && spans[spans.length - 4] >= row
          4.times { spans.pop }
        end
        links.drop(row)
      end

      # Adds to row at the spans of the source's row cut to the columns
      # [from, to), moved to start at from plus shift.
      #: (DocsText, Integer, Integer, Integer, Integer, Integer) -> void
      def copy_spans(source, row, from, to, at, shift)
        copy_spans_in(source, row, from, to, at, shift, 0)
      end

      # copy_spans with layer added to the group of each span below
      # Highlight::COUNT, as a code band's tokens take the band layer, so
      # they keep the band's ground.
      #: (DocsText, Integer, Integer, Integer, Integer, Integer, Integer) -> void
      def copy_spans_in(source, row, from, to, at, shift, layer)
        quads = source.spans
        i = 0
        while i + 3 < quads.length
          if quads[i] == row
            low = quads[i + 1]
            high = low + quads[i + 2]
            low = from if low < from
            high = to if high > to
            group = quads[i + 3]
            group += layer if group < Highlight::COUNT
            add_span(at, low - from + shift, high - from + shift, group) if low < high
          end
          i += 4
        end
        links.copy(source.links, row, from, to, at, shift)
      end

      # Adds a link of the row over the columns [from, to), of the kind
      # ReadingLinks gives it, when it holds any.
      #: (Integer, Integer, Integer, Integer, String) -> void
      def add_link(row, from, to, kind, target)
        links.add(row, from, to, kind, target, false)
        nil
      end

      # Drops the empty rows at the end and their spans.
      #: () -> void
      def trim
        while !texts.empty? && texts[texts.length - 1].empty?
          texts.pop
          syntaxes.pop
          blocks.pop
          figures.pop
          prefixes.pop
          headings.pop
          sources.pop
        end
        drop_spans(texts.length)
      end

      # The spans of a row as (start column, length, group id) triples.
      #: (Integer) -> Array[Integer]
      def tokens_of(row)
        out = Array.new(0, 0)
        quads = spans
        i = 0
        while i + 3 < quads.length
          if quads[i] == row
            out << quads[i + 1]
            out << quads[i + 2]
            out << quads[i + 3]
          end
          i += 4
        end
        out
      end

      # A SyntaxLine per row, of the row's own string and its tokens, for
      # Buffer#styles.
      #: () -> SyntaxLines
      def styles
        out = SyntaxLines.new
        row = 0
        while row < texts.length
          out.add(SyntaxLine.new(text: texts[row], start: 0, tokens: tokens_of(row), end_state: 0))
          row += 1
        end
        out
      end
    end
  end
end
