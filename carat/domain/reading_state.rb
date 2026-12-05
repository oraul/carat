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
    # at its end. A Struct record: mutable, with a
    # reader and a writer per member.
    class ReadingState < Struct.new(:reading, :titled, :text, :at, :indents, :stops, :digits, :prefix, :measure, :note_names, :note_texts, keyword_init: true)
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

      # The most levels of open list items: an indentation is at most 15
      # cells and each level is deeper than the one before it.
      LEVELS = 16

      #: (reading: bool, text: String, measure: Integer) -> void
      def initialize(reading:, text:, measure:)
        super(reading: reading, titled: false, text: text, at: 0, indents: Array.new(0, 0), stops: Array.new(LEVELS, -1), digits: Array.new(LEVELS, 0), prefix: "", measure: measure, note_names: Array.new(0, ""), note_texts: Array.new(0, ""))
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
