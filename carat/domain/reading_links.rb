module Carat
  module Domain
    # The links of a reading page: for each, its row, its start column and
    # length in code point columns (as the spans of a DocsText are), its
    # kind, whether it is the continuation of a link cut from an earlier
    # row, and its target. The kind is 0 for a link, the number n of a
    # footnote for the mark that refers to it, and minus n for the first
    # cells of the row that draws note n. A link wrapped onto more rows has
    # a piece for each row, every one after the first marked as a
    # continuation. The marks are flat integers, STRIDE to a link, and the
    # targets one string each, so a page of links allocates no object for
    # each.
    class ReadingLinks
      # @rbs @marks: Array[Integer]
      # @rbs @targets: Array[String]

      STRIDE = 5

      attr_reader :marks #: Array[Integer]
      attr_reader :targets #: Array[String]

      #: () -> void
      def initialize
        @marks = Array.new(0, 0)
        @targets = [""]
        @targets.clear
      end

      # The number of links, pieces included.
      #: () -> Integer
      def count
        @targets.length
      end

      #: (Integer) -> Integer
      def row(i)
        @marks[i * STRIDE]
      end

      # The column of the first cell of a piece.
      #: (Integer) -> Integer
      def start(i)
        @marks[i * STRIDE + 1]
      end

      # The cells of a piece.
      #: (Integer) -> Integer
      def length(i)
        @marks[i * STRIDE + 2]
      end

      #: (Integer) -> Integer
      def kind(i)
        @marks[i * STRIDE + 3]
      end

      # Whether a piece continues a link cut from an earlier row.
      #: (Integer) -> bool
      def more?(i)
        @marks[i * STRIDE + 4] == 1
      end

      #: (Integer) -> String
      def target(i)
        @targets[i]
      end

      # Adds a piece over the columns [from, to) of a row, when it holds
      # any.
      #: (Integer, Integer, Integer, Integer, String, bool) -> void
      def add(row, from, to, kind, target, more)
        return nil unless to > from
        @marks << row
        @marks << from
        @marks << to - from
        @marks << kind
        @marks << (more ? 1 : 0)
        @targets << target
        nil
      end

      # Drops the links of the rows from row on, which are the last ones
      # while rows are added in order.
      #: (Integer) -> void
      def drop(row)
        while @targets.length > 0 && @marks[(@targets.length - 1) * STRIDE] >= row
          STRIDE.times { @marks.pop }
          @targets.pop
        end
      end

      # Adds to row at the links of the source's row cut to the columns
      # [from, to), moved to start at from plus shift; a piece whose start
      # the cut dropped is a continuation.
      #: (ReadingLinks, Integer, Integer, Integer, Integer, Integer) -> void
      def copy(source, row, from, to, at, shift)
        i = 0
        while i < source.count
          if source.row(i) == row
            low = source.start(i)
            high = low + source.length(i)
            more = source.more?(i)
            if low < from
              low = from
              more = true
            end
            high = to if high > to
            add(at, low - from + shift, high - from + shift, source.kind(i), source.target(i), more) if low < high
          end
          i += 1
        end
      end

      # Moves each link right by the cells starts holds for its row.
      #: (Array[Integer]) -> void
      def shift(starts)
        i = 0
        while i < @targets.length
          @marks[i * STRIDE + 1] += starts[@marks[i * STRIDE]]
          i += 1
        end
      end

      # The link whose text covers the cell, -1 for none.
      #: (Integer, Integer) -> Integer
      def at(row, col)
        i = 0
        while i < @targets.length
          if row(i) == row && col >= start(i) && col < start(i) + length(i)
            return i
          end
          i += 1
        end
        -1
      end

      # The link that starts a stop (kind 0, no continuation) after the
      # cell in row and column order, -1 for none.
      #: (Integer, Integer) -> Integer
      def after(row, col)
        found = -1
        i = 0
        while i < @targets.length
          if stop?(i) && (row(i) > row || (row(i) == row && start(i) > col)) && (found < 0 || earlier?(i, found))
            found = i
          end
          i += 1
        end
        found
      end

      # The link that starts a stop before the cell, -1 for none.
      #: (Integer, Integer) -> Integer
      def before(row, col)
        found = -1
        i = 0
        while i < @targets.length
          if stop?(i) && (row(i) < row || (row(i) == row && start(i) < col)) && (found < 0 || earlier?(found, i))
            found = i
          end
          i += 1
        end
        found
      end

      # The row of the note numbered n, -1 for none.
      #: (Integer) -> Integer
      def note_row(n)
        i = 0
        while i < @targets.length
          return row(i) if kind(i) == -n
          i += 1
        end
        -1
      end

      private

      # Whether a piece is a stop of the link keys.
      #: (Integer) -> bool
      def stop?(i)
        kind(i) == 0 && !more?(i)
      end

      # Whether piece a starts before piece b in row and column order.
      #: (Integer, Integer) -> bool
      def earlier?(a, b)
        row(a) < row(b) || (row(a) == row(b) && start(a) < start(b))
      end
    end
  end
end
