require_relative "message_history"
require_relative "display_width"
require_relative "utf8"

module Carat
  module Domain
    # The notifications shown at the top right, oldest first, at most
    # LIMIT: each a one-line text, its level (MessageHistory::INFO,
    # WARNING, or ERROR), the clock time it leaves at, LIFETIMES seconds
    # by level after it came, and a serial that tells a new notice from an
    # old one at the same place. Each of one line is also kept in the message history.
    # A Struct record: mutable, with a reader and a writer per member.
    class Notices < Struct.new(:message_history, :texts, :levels, :deadlines, :serials, :serial, :failure_tasks, :failure_text, keyword_init: true)
      LIMIT = 3
      # The most rows a notice's text takes in its frame.
      ROWS = 3
      LIFETIMES = [3.0, 5.0, 8.0]
      # The most failed tasks remembered as told until the tasks are opened.
      FAILURE_TASKS = 16

      # @rbs @message_history: MessageHistory
      # @rbs @texts: Array[String]
      # @rbs @levels: Array[Integer]
      # @rbs @deadlines: Array[Float]
      # @rbs @serials: Array[Integer]
      # @rbs @serial: Integer
      # @rbs @failure_tasks: Array[String]
      # @rbs @failure_text: String

      #: (message_history: MessageHistory) -> void
      def initialize(message_history:)
        super()
        self.message_history = message_history
        self.texts = []
        self.levels = []
        self.deadlines = []
        self.serials = []
        self.serial = 0
        self.failure_tasks = []
        self.failure_text = ""
      end

      # Whether the notification of a failed task may be raised for the
      # text: not for a task (the text up to " failed: ") already told since
      # the tasks were opened, and never the text just raised twice.
      # Remembers the task and the text when it may; at most FAILURE_TASKS
      # tasks are remembered, the oldest forgotten first.
      #: (String) -> bool
      def admit_failure?(text)
        return false if text == failure_text
        stop = text.index(" failed: ")
        task = stop.nil? ? text : text[0, stop].to_s
        return false if failure_tasks.include?(task)
        failure_tasks.shift if failure_tasks.length >= FAILURE_TASKS
        failure_tasks << task
        self.failure_text = text
        true
      end

      # The tasks were opened (:tasks): each task may be told again.
      #: () -> void
      def reopen_failures
        failure_tasks.clear
        nil
      end

      # Shows a text at a level from the clock time now, replacing the
      # oldest when LIMIT show, and keeps it in the history when it is one line.
      #: (String, Integer, Float) -> void
      def add(text, level, now)
        level = MessageHistory::INFO if level < MessageHistory::INFO || level > MessageHistory::ERROR
        message_history.add(text) unless text.include?("\n")
        drop(0) if texts.length >= LIMIT
        self.serial = serial + 1
        texts << text
        levels << level
        deadlines << now + LIFETIMES[level]
        serials << serial
      end

      # Drops each notice whose time has come; answers whether any went.
      #: (Float) -> bool
      def expire(now)
        gone = false
        i = 0
        while i < texts.length
          if deadlines[i] <= now
            drop(i)
            gone = true
          else
            i += 1
          end
        end
        gone
      end

      # The seconds from now until the next notice leaves, 0.0 when one is
      # due, and LIFETIMES' longest when none shows.
      #: (Float) -> Float
      def wait(now)
        soonest = now + LIFETIMES[MessageHistory::ERROR]
        i = 0
        while i < deadlines.length
          soonest = deadlines[i] if deadlines[i] < soonest
          i += 1
        end
        soonest > now ? soonest - now : 0.0
      end

      #: () -> Integer
      def count
        texts.length
      end

      #: (Integer) -> String
      def text_at(i)
        texts[i]
      end

      #: (Integer) -> Integer
      def level_at(i)
        levels[i]
      end

      #: (Integer) -> Integer
      def serial_at(i)
        serials[i]
      end

      # The byte where the row of text that starts at byte from ends when
      # the row holds at most room cells: before the last blank that lets
      # the row fit, or, when it has none, at the cell the width runs out.
      # Trailing blanks are left out. Walked by bytes, so nothing is
      # allocated.
      #: (String, Integer, Integer) -> Integer
      def self.row_end(text, from, room)
        walk_end(text, from, room, true)
      end

      # row_end with no preference for a blank: the row is cut where the
      # width runs out, the end of the text it shows before a mark.
      #: (String, Integer, Integer) -> Integer
      def self.cut_end(text, from, room)
        walk_end(text, from, room, false)
      end

      # The byte of the next row after one that ends at stop: the first
      # byte that is not a blank.
      #: (String, Integer) -> Integer
      def self.next_start(text, stop)
        i = stop
        i += 1 while text.getbyte(i).to_i == 0x20
        i
      end

      # The rows the text takes in a frame whose text is room cells wide,
      # one to ROWS.
      #: (String, Integer) -> Integer
      def self.rows_of(text, room)
        from = 0
        rows = 1
        while rows < ROWS
          from = next_start(text, row_end(text, from, room))
          return rows if from >= text.bytesize
          rows += 1
        end
        rows
      end

      # The byte where row (0-based) of the text starts.
      #: (String, Integer, Integer) -> Integer
      def self.start_of(text, row, room)
        from = 0
        k = 0
        while k < row
          from = next_start(text, row_end(text, from, room))
          k += 1
        end
        from
      end

      # Whether the text goes on after its last row, so that row ends in
      # a mark.
      #: (String, Integer) -> bool
      def self.cut?(text, room)
        from = start_of(text, ROWS - 1, room)
        next_start(text, row_end(text, from, room)) < text.bytesize
      end

      # The byte where a row from byte from ends: at room cells, or at the
      # last blank before them when words is set and a blank lies inside
      # the row.
      #: (String, Integer, Integer, bool) -> Integer
      def self.walk_end(text, from, room, words)
        bytes = text.bytesize
        i = from
        total = 0
        space = -1
        while i < bytes
          code = text.getbyte(i).to_i
          size = 1
          if code >= 0x80
            size = Utf8.size_at(text, i, bytes)
            code = Utf8.code_at(text, i, size)
          end
          cells = DisplayWidth.control?(code) ? 1 : DisplayWidth.of(code)
          if total + cells > room
            stop = i
            stop = space if words && code != 0x20 && space > from
            return trimmed(text, from, stop)
          end
          space = i if code == 0x20
          total += cells
          i += size
        end
        trimmed(text, from, bytes)
      end

      # The byte stop, moved back over the blanks before it, not before
      # from.
      #: (String, Integer, Integer) -> Integer
      def self.trimmed(text, from, stop)
        i = stop
        i -= 1 while i > from && text.getbyte(i - 1).to_i == 0x20
        i
      end

      private

      #: (Integer) -> void
      def drop(i)
        texts.delete_at(i)
        levels.delete_at(i)
        deadlines.delete_at(i)
        serials.delete_at(i)
      end
    end
  end
end
