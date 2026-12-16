require_relative "syntax_line"

module Carat
  module Domain
    # The styles of a documentation buffer's rows, one SyntaxLine each,
    # in row order: a list class in place of a bare array shared by
    # reference, so Buffer#styles holds one class with a typed reader and
    # no caller casts an element.
    class SyntaxLines
      # @rbs @items: Array[untyped] # a list of program objects behind a typed reader

      #: () -> void
      def initialize
        @items = []
      end

      # The number of styles.
      #: () -> Integer
      def count
        @items.length
      end

      # Whether the list holds no style.
      #: () -> bool
      def empty?
        @items.empty?
      end

      # The style of a row.
      #: (Integer) -> SyntaxLine
      def at(row)
        @items[row]
      end

      # Adds a style after the last.
      #: (SyntaxLine) -> void
      def add(line)
        @items << line
        nil
      end

      # Adds a style before the first.
      #: (SyntaxLine) -> void
      def insert_first(line)
        @items.insert(0, line)
        nil
      end

      # The styles of every buffer drawn plain: one empty list, shared, so
      # a buffer and a float refilled with no style cost no list. Nothing
      # adds to it; a style source builds a list of its own.
      NONE = SyntaxLines.new
    end
  end
end
