require_relative "log_wrap"

module Carat
  module Domain
    # The page of a container's logs: the cleaned source lines the job
    # wrote, at most LIMIT of them, and the rows of the buffer they wrap
    # into for a window whose text takes width cells (LogWrap), which is 0
    # for a buffer that holds no page. The page keeps the source of each
    # row (row_source) and the first row of each source (starts), so a
    # continuation row is known, and the cursor of a rebuild stays on the
    # same source line. A source arriving is added and its rows come back
    # to be spliced in at the end of the buffer (add); trim says how many
    # rows the oldest sources held, which the caller drops from the
    # buffer's start: past LIMIT sources the oldest TRIM go, and past
    # ROW_LIMIT rows (a narrow width) the oldest go until ROW_LIMIT less
    # ROW_SLACK rows are left. A row of a source that fits shares the
    # source's string. A Struct record: mutable, with a reader and a writer
    # per member.
    class LogPage < Struct.new(:texts, :row_source, :starts, :width, keyword_init: true)
      LIMIT = 10_000
      TRIM = 1000
      ROW_LIMIT = 40_000
      ROW_SLACK = 4000

      # @rbs @texts: Array[String]
      # @rbs @row_source: Array[Integer]
      # @rbs @starts: Array[Integer]
      # @rbs @width: Integer

      # Every member is stored through its writer after super(), so an
      # empty list takes its pinned type (docs/spinel-notes.md, Records).
      #: (width: Integer) -> void
      def initialize(width:)
        super()
        self.texts = [""]
        texts.clear
        self.row_source = []
        self.starts = []
        self.width = width
      end

      # Whether the buffer holds a page: its window's text width is known.
      #: () -> bool
      def shown?
        width > 0
      end

      # The rows the page holds.
      #: () -> Integer
      def row_count
        row_source.length
      end

      # The source lines the page holds.
      #: () -> Integer
      def source_count
        texts.length
      end

      # Whether the row continues the source of the row above it, which
      # carries the wrap mark in the mark column.
      #: (Integer) -> bool
      def continued?(row)
        row > 0 && row < row_source.length && row_source[row] == row_source[row - 1]
      end

      # The source line of the row: the last one for a row past the page, 0
      # for a page with none.
      #: (Integer) -> Integer
      def source_at(row)
        return 0 if row_source.empty?
        return row_source[row_source.length - 1] if row >= row_source.length
        row < 0 ? row_source[0] : row_source[row]
      end

      # The first row of the source line: past the last row for a source
      # the page does not hold.
      #: (Integer) -> Integer
      def row_of(source)
        return row_source.length if source >= starts.length
        source < 0 ? 0 : starts[source]
      end

      # Adds the cleaned source line and answers its rows, which the caller
      # splices in at the end of the buffer and does not change.
      #: (String) -> Array[String]
      def add(text)
        rows = LogWrap.rows(text, width)
        source = texts.length
        starts << row_source.length
        texts << text
        k = 0
        while k < rows.length
          row_source << source
          k += 1
        end
        rows
      end

      # Drops the oldest sources the limits ask for and answers the rows
      # they held, 0 when the page is within them. The newest source stays.
      #: () -> Integer
      def trim
        count = 0
        if texts.length > LIMIT
          count = TRIM
          count = texts.length - 1 if count >= texts.length
        end
        if row_source.length - rows_before(count) > ROW_LIMIT
          goal = ROW_LIMIT - ROW_SLACK
          count = 1 if count == 0
          while count < texts.length - 1 && row_source.length - rows_before(count) > goal
            count += 1
          end
        end
        return 0 if count <= 0
        drop(count)
      end

      # Wraps every source again for a window of room text cells and
      # answers the rows (one empty row for a page with none), the oldest
      # sources dropped when the rows pass ROW_LIMIT.
      #: (Integer) -> Array[String]
      def rebuild(room)
        self.width = room
        rows = [""]
        rows.clear
        firsts = [0]
        firsts.clear
        owners = [0]
        owners.clear
        i = 0
        while i < texts.length
          firsts << rows.length
          each = LogWrap.rows(texts[i], room)
          j = 0
          while j < each.length
            rows << each[j]
            owners << i
            j += 1
          end
          i += 1
        end
        self.starts = firsts
        self.row_source = owners
        dropped = trim
        rows << "" if rows.empty?
        return rows if dropped == 0
        rows[dropped, rows.length - dropped]
      end

      private

      # The rows the first count sources hold.
      #: (Integer) -> Integer
      def rows_before(count)
        return 0 if count <= 0
        count < starts.length ? starts[count] : row_source.length
      end

      # Forgets the oldest count sources and answers their rows.
      #: (Integer) -> Integer
      def drop(count)
        rows = rows_before(count)
        self.texts = texts[count, texts.length - count]
        firsts = [0]
        firsts.clear
        i = count
        while i < starts.length
          firsts << starts[i] - rows
          i += 1
        end
        owners = [0]
        owners.clear
        i = rows
        while i < row_source.length
          owners << row_source[i] - count
          i += 1
        end
        self.starts = firsts
        self.row_source = owners
        rows
      end
    end
  end
end
