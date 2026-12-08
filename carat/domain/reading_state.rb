module Carat
  module Domain
    # What MarkdownText.parse remembers while it reads a file top to
    # bottom for a surface: reading, whether it is the reading surface
    # (the documentation floats keep their look, so none of the rest is
    # touched on one); titled, whether the first level-one heading, the
    # title, was drawn; text and at, the cleaned text and the byte where
    # the line being read starts, for the scan that finds an ordered
    # list's widest number; indents, the indentations of the list items
    # open around the next one; stops and digits, per list level, the byte
    # where that scan ended and the widest number it found; and prefix,
    # the cells before the text of the row block last drew, which a
    # wrapped row repeats as spaces; and measure, the cells prose wraps at,
    # which a centred row (the rule) reads; and note_names and note_texts,
    # the names and texts of the footnotes the file defines, in order, drawn
    # at its end; last, the kind of block the last row drawn belongs to
    # (BLOCK_TEXT to BLOCK_HEAD3, 0 for none, and for a row whose blank
    # rows after it are set another way), which tells a new block from a
    # row of the same one; and callout, whether the quote rows being read
    # belong to a callout; line, the source line being read, and
    # note_lines, the source line of each footnote's definition; and
    # item_column, the cells before the text of the top-level list item whose
    # lines are being read, 0 for none (a blank line leaves it, any other
    # line outside an item indented under 2 cells, a fence that is not the
    # item's, a table, and a footnote definition clear it), the column a
    # fenced block in that item stands on. A Struct record: mutable, with a
    # reader and a writer per member.
    class ReadingState < Struct.new(:reading, :titled, :text, :at, :indents, :stops, :digits, :prefix, :measure, :note_names, :note_texts, :last, :callout, :line, :note_lines, :item_column, keyword_init: true)
      # @rbs @reading: bool
      # @rbs @titled: bool
      # @rbs @text: String
      # @rbs @at: Integer
      # @rbs @indents: Array[Integer]
      # @rbs @stops: Array[Integer]
      # @rbs @digits: Array[Integer]
      # @rbs @prefix: String
      # @rbs @measure: Integer
      # @rbs @note_names: Array[String]
      # @rbs @note_texts: Array[String]
      # @rbs @last: Integer
      # @rbs @callout: bool
      # @rbs @line: Integer
      # @rbs @note_lines: Array[Integer]
      # @rbs @item_column: Integer

      # The most levels of open list items: an indentation is at most 15
      # cells and each level is deeper than the one before it.
      LEVELS = 16

      # The kinds of block a row can belong to, as last holds them: a
      # paragraph, a list item, a quote, a callout, and a level-three
      # heading, after which no blank row stands.
      BLOCK_TEXT = 1
      BLOCK_LIST = 2
      BLOCK_QUOTE = 3
      BLOCK_CALLOUT = 4
      BLOCK_HEAD3 = 5

      #: (reading: bool, text: String, measure: Integer) -> void
      def initialize(reading:, text:, measure:)
        super(reading: reading, titled: false, text: text, at: 0, indents: Array.new(0, 0), stops: Array.new(LEVELS, -1), digits: Array.new(LEVELS, 0), prefix: "", measure: measure, note_names: Array.new(0, ""), note_texts: Array.new(0, ""), last: 0, callout: false, line: 0, note_lines: Array.new(0, 0), item_column: 0)
      end

      # The level, counting from 0, of a list item indented by indent
      # cells: the open items it is not inside of are closed, then it
      # opens its own level.
      #: (Integer) -> Integer
      def enter(indent)
        while !indents.empty? && indents[indents.length - 1] >= indent
          indents.pop
        end
        level = indents.length
        indents << indent
        level
      end

      # Closes every open list item.
      #: () -> void
      def close_lists
        indents.clear
      end
    end
  end
end
