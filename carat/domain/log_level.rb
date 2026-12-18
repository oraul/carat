require_relative "highlight"
require_relative "syntax_line"

module Carat
  module Domain
    # The level of a container's log line, and the tones and the mark it
    # gives. The level is the word ERROR, FATAL, WARN, WARNING, INFO, or
    # DEBUG found as a whole word (a run of letters, digits, and underscores
    # that is no more) wholly inside the first SCAN bytes of the line, ASCII
    # case ignored, so the Rails `E, [...] ERROR --`, the JSON
    # `"level":"WARN"`, and the logfmt `level=error` lines all have one; a
    # line with none takes the level of the line before it, so a stack
    # trace keeps its error's level. It is an integer (NONE, DEBUG, INFO,
    # WARN, ERROR), found once for each line that arrives. The tones of a
    # row (tones): the level word bold red (ERROR) or yellow (WARN), dim for
    # INFO and DEBUG, the run before it dim, and each bracketed request id
    # (8-4-4-4-12 hex) dim, never a fill; the marks of the first row of a
    # line, a red cross for ERROR and a yellow triangle for WARN, `X` and
    # `!` in ASCII. Walked by bytes, so a line costs nothing a character at
    # a time.
    module LogLevel
      NONE = 0
      DEBUG = 1
      INFO = 2
      WARN = 3
      ERROR = 4
      SCAN = 80
      ERROR_MARK = "✖"
      WARN_MARK = "▲"
      ASCII_ERROR_MARK = "X"
      ASCII_WARN_MARK = "!"
      ID_BYTES = 38
      SPACE = 32
      OPEN = 91

      # The level of the text: the one of its level word, else before.
      #: (String, Integer) -> Integer
      def self.of(text, before)
        at = word_start(text)
        return before if at < 0
        rank(text, at, word_end(text, at))
      end

      # The byte where the level word of the text starts, -1 for none.
      #: (String) -> Integer
      def self.word_start(text)
        bytes = text.bytesize
        limit = bytes < SCAN ? bytes : SCAN
        i = 0
        while i < limit
          if word_byte?(text.getbyte(i).to_i)
            to = word_end(text, i)
            return -1 if to > limit
            return i if rank(text, i, to) > NONE
            i = to
          else
            i += 1
          end
        end
        -1
      end

      # The byte after the run of word bytes that starts at from.
      #: (String, Integer) -> Integer
      def self.word_end(text, from)
        bytes = text.bytesize
        i = from
        i += 1 while i < bytes && word_byte?(text.getbyte(i).to_i)
        i
      end

      # The level a word of the bytes from up to to names, NONE when it is
      # no level word.
      #: (String, Integer, Integer) -> Integer
      def self.rank(text, from, to)
        size = to - from
        return NONE if size < 4 || size > 7
        return ERROR if size == 5 && same?(text, from, "error")
        return ERROR if size == 5 && same?(text, from, "fatal")
        return WARN if size == 4 && same?(text, from, "warn")
        return WARN if size == 7 && same?(text, from, "warning")
        return INFO if size == 4 && same?(text, from, "info")
        return DEBUG if size == 5 && same?(text, from, "debug")
        NONE
      end

      # The start of the first bracketed request id at or after from, -1
      # for none.
      #: (String, Integer) -> Integer
      def self.request_at(text, from)
        last = text.bytesize - ID_BYTES
        i = from < 0 ? 0 : from
        while i <= last
          return i if text.getbyte(i) == OPEN && request_id?(text, i)
          i += 1
        end
        -1
      end

      # The mark of the first row of a line of the level: a cross for
      # ERROR, a triangle for WARN, "" for the others.
      #: (Integer, bool) -> String
      def self.mark(level, ascii)
        return ascii ? ASCII_ERROR_MARK : ERROR_MARK if level == ERROR
        return ascii ? ASCII_WARN_MARK : WARN_MARK if level == WARN
        ""
      end

      # The group of the mark of a level: the diagnostic red or yellow.
      #: (Integer) -> Integer
      def self.mark_group(level)
        level == ERROR ? Highlight::DIAGNOSTIC_ERROR : Highlight::DIAGNOSTIC_WARN
      end

      # The tokens of one row of a line: the row is the bytes from offset of
      # the source, the level word spans the bytes ws up to we of the source
      # (ws is -1 for a line with none) and level is its level. The run
      # before the word, the word, and each request id are clipped to the
      # row; SyntaxLine::NONE when none is left. The row's string is the
      # entry's, as a style's is.
      #: (String, String, Integer, Integer, Integer, Integer) -> SyntaxLine
      def self.tones(source, row, offset, ws, we, level)
        tokens = [0]
        tokens.clear
        stop = offset + row.bytesize
        floor = 0
        if ws >= 0
          pe = ws
          pe -= 1 while pe > 0 && source.getbyte(pe - 1) == SPACE
          clip(row, offset, stop, 0, pe, Highlight::MARKUP_MINOR, tokens) if pe > 0
          clip(row, offset, stop, ws, we, word_group(level), tokens)
          floor = we
        end
        at = request_at(source, floor > offset - ID_BYTES ? floor : offset - ID_BYTES)
        while at >= 0 && at < stop
          clip(row, offset, stop, at, at + ID_BYTES, Highlight::MARKUP_MINOR, tokens)
          at = request_at(source, at + ID_BYTES)
        end
        return SyntaxLine::NONE if tokens.empty?
        SyntaxLine.new(text: row, start: 0, tokens: tokens, end_state: 0)
      end

      # The group of the level word.
      #: (Integer) -> Integer
      def self.word_group(level)
        return Highlight::MESSAGE_ERROR if level == ERROR
        return Highlight::MESSAGE_WARNING if level == WARN
        Highlight::MARKUP_MINOR
      end

      # Adds the part of the source span [from, to) that lies in the row
      # [offset, stop) to the tokens as a column, a length, and a group.
      #: (String, Integer, Integer, Integer, Integer, Integer, Array[Integer]) -> void
      def self.clip(row, offset, stop, from, to, group, tokens)
        a = from < offset ? offset : from
        b = to > stop ? stop : to
        return if a >= b
        first = columns(row, a - offset)
        tokens << first
        tokens << columns(row, b - offset) - first
        tokens << group
        nil
      end

      # The characters in the first bytes of the row.
      #: (String, Integer) -> Integer
      def self.columns(row, bytes)
        count = 0
        i = 0
        while i < bytes
          count += 1 if row.getbyte(i).to_i & 0xC0 != 0x80
          i += 1
        end
        count
      end

      # Whether the byte is a letter, a digit, or an underscore.
      #: (Integer) -> bool
      def self.word_byte?(code)
        (code >= 48 && code <= 57) || (code >= 65 && code <= 90) || (code >= 97 && code <= 122) || code == 95
      end

      # Whether the bytes of the text from at are the lower case word, ASCII
      # case ignored.
      #: (String, Integer, String) -> bool
      def self.same?(text, at, word)
        i = 0
        while i < word.bytesize
          return false unless (text.getbyte(at + i).to_i | 32) == word.getbyte(i)
          i += 1
        end
        true
      end

      # Whether a bracketed request id starts at the byte, whose `[` is
      # known to stand there: 8-4-4-4-12 hex characters and a `]`.
      #: (String, Integer) -> bool
      def self.request_id?(text, at)
        i = 1
        while i < ID_BYTES - 1
          code = text.getbyte(at + i).to_i
          if i == 9 || i == 14 || i == 19 || i == 24
            return false unless code == 45
          else
            return false unless hex?(code)
          end
          i += 1
        end
        text.getbyte(at + ID_BYTES - 1) == 93
      end

      # Whether the byte is a hexadecimal digit.
      #: (Integer) -> bool
      def self.hex?(code)
        (code >= 48 && code <= 57) || (code >= 65 && code <= 70) || (code >= 97 && code <= 102)
      end
    end
  end
end
