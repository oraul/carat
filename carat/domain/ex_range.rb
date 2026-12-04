require_relative "selection"
require_relative "messages"
require_relative "range_finder"
require_relative "utf8"
require_relative "vim_pattern"

module Carat
  module Domain
    # The lines a command line's range names, as rows from first to last,
    # whether a range was typed, and the error that refused it ("" when
    # none). resolve reads the range as ExGrammar kept it: "%" for every
    # line, or one address or two joined by "," or ";", each an address
    # (".", "$", a line number, "'<" or "'>" (the window's last visual
    # selection), a pattern between "/" or "?", or empty for the cursor
    # line) and any "+N" or "-N" offsets after it. Line 0 is line 1, as
    # for every command Carat has. addresses is how many addresses the
    # range typed, as Neovim's addr_count reads for the checks Carat has:
    # 0 for none, 1, or 2 for "%" or two or more. A Data value.
    class ExRange < Data.define(:first, :last, :given, :error, :addresses)
      # @rbs @first: Integer
      # @rbs @last: Integer
      # @rbs @given: bool
      # @rbs @error: String
      # @rbs @addresses: Integer

      INVALID = Messages::E16
      BACKWARDS = "E493: Backwards range given"
      NO_MARK = "E20: Mark not set"
      UNREAD = "Not implemented: "
      # A line number is read up to this, which no buffer reaches.
      MAX_NUMBER = 1_000_000_000

      #: () -> bool
      def ok?
        error.empty?
      end

      #: (String) -> ExRange
      def self.refused(message)
        ExRange.new(first: 0, last: 0, given: true, error: message, addresses: 0)
      end

      # The range of text on a buffer of line_count lines with the cursor
      # on row, selection being the window's last visual selection. An
      # address term refuses as unread answers "Not implemented: range"
      # with the whole range.
      #: (String, Integer, Integer, Selection) -> ExRange
      def self.resolve(text, row, line_count, selection)
        resolve_with(text, row, line_count, selection, RangeFinder::OFF)
      end

      # As resolve, reading "/pat/" and "?pat?" addresses through finder.
      #: (String, Integer, Integer, Selection, RangeFinder) -> ExRange
      def self.resolve_with(text, row, line_count, selection, finder)
        return ExRange.new(first: row, last: row, given: false, error: "", addresses: 0) if text.empty?
        return ExRange.new(first: 0, last: line_count - 1, given: true, error: "", addresses: 2) if text == "%"
        numbers = Array.new(0, 0)
        cursor = row + 1
        start = 0
        size = text.bytesize
        while start <= size
          stop = term_end(text, start)
          piece = Utf8.trim(text.byteslice(start, stop - start).to_s)
          # "%" is a range of its own, not an address, as in Neovim.
          return refused("#{UNREAD}range #{text}") if piece.start_with?("%")
          line = term(piece, cursor, line_count, selection, finder)
          return refused(line.error.start_with?(UNREAD) ? "#{UNREAD}range #{text}" : line.error) unless line.ok?
          numbers << line.first
          # A ";" moves the cursor to the address before the next is read.
          cursor = line.first if stop < size && text.getbyte(stop) == 59
          start = stop + 1
        end
        low = numbers.length > 1 ? numbers[numbers.length - 2].to_i : numbers[0].to_i
        high = numbers[numbers.length - 1].to_i
        return refused(BACKWARDS) if low > high
        ExRange.new(first: low > 0 ? low - 1 : 0, last: high > 0 ? high - 1 : 0, given: true, error: "", addresses: numbers.length > 1 ? 2 : 1)
      end

      # The byte where the term of text that starts at start ends: the
      # next "," or ";" that no pattern or mark holds, or the end.
      #: (String, Integer) -> Integer
      def self.term_end(text, start)
        size = text.bytesize
        i = start
        while i < size
          byte = text.getbyte(i).to_i
          return i if byte == 44 || byte == 59
          if byte == 47 || byte == 63
            i += 2 + VimPattern.pattern_end(text.byteslice(i + 1, size - i - 1).to_s, byte)
          else
            i += byte == 39 ? 2 : 1
          end
        end
        size
      end

      # The 1-based line one term names with the cursor on line cursor,
      # in first and last (0 is above the first line): an address (empty
      # for the cursor line, a pattern finder reads), then any number of
      # offsets, "+N" and "-N" (a sign alone is one), each counted from
      # what came before. A refusal is E20 for a visual mark with no
      # selection and for a named mark "'a" to "'z", none of which is set
      # yet, E16 for a line before the first or past the last and for text
      # that is not an address, and "Not implemented" for numbers joined
      # by blanks, which Neovim adds, and for any other mark.
      #: (String, Integer, Integer, Selection, RangeFinder) -> ExRange
      def self.term(text, cursor, line_count, selection, finder)
        n = text.bytesize
        first = n > 0 ? text.getbyte(0).to_i : 0
        line = cursor
        i = 0
        if first == 46
          i = 1
        elsif first == 36
          line = line_count
          i = 1
        elsif first == 39
          letter = n > 1 ? text.getbyte(1).to_i : 0
          # The editor sets no named mark yet, so one is never set.
          return refused(NO_MARK) if letter >= 97 && letter <= 122
          return refused("#{UNREAD}address #{text}") unless letter == 60 || letter == 62
          return refused(NO_MARK) unless selection.active?
          mark = text.getbyte(1) == 60 ? selection.top + 1 : selection.bottom + 1
          line = mark > line_count ? line_count : mark
          i = 2
        elsif first == 47 || first == 63
          return refused("#{UNREAD}address #{text}") unless finder.enabled
          rest = text.byteslice(1, n - 1).to_s
          stop = VimPattern.pattern_end(rest, first)
          hit = finder.find(rest.byteslice(0, stop).to_s, cursor, first == 47)
          return refused(hit.error) unless hit.ok?
          line = hit.line
          i = 1 + stop + (stop < rest.bytesize ? 1 : 0)
        elsif first >= 48 && first <= 57
          i = digits_end(text, 0)
          line = line_number(text.byteslice(0, i).to_s)
          j = skip_blanks(text, i)
          return refused("#{UNREAD}address #{text}") if j < n && text.getbyte(j).to_i >= 48 && text.getbyte(j).to_i <= 57
        end
        while i < n
          i = skip_blanks(text, i)
          break if i >= n
          sign = text.getbyte(i).to_i
          return refused(INVALID) unless sign == 43 || sign == 45
          i += 1
          stop = digits_end(text, i)
          amount = stop > i ? line_number(text.byteslice(i, stop - i).to_s) : 1
          line += sign == 43 ? amount : -amount
          i = stop
        end
        return refused(INVALID) if line < 0 || line > line_count
        ExRange.new(first: line, last: line, given: true, error: "", addresses: 1)
      end

      # The byte after the run of decimal digits of text from byte i.
      #: (String, Integer) -> Integer
      def self.digits_end(text, i)
        j = i
        j += 1 while j < text.bytesize && text.getbyte(j).to_i >= 48 && text.getbyte(j).to_i <= 57
        j
      end

      # The byte after the run of blanks of text from byte i.
      #: (String, Integer) -> Integer
      def self.skip_blanks(text, i)
        j = i
        j += 1 while j < text.bytesize && (text.getbyte(j) == 32 || text.getbyte(j) == 9)
        j
      end

      # The target address of :m, :co, and :t as the row the lines are put
      # at, in first and last: the row below the line the address names,
      # so 0 is above the first line, the same base as resolve's rows.
      # Empty text is E16; the rest is what line_of answers.
      #: (String, Integer, Integer, Selection) -> ExRange
      def self.target(text, row, line_count, selection)
        address_text = Utf8.trim(text)
        return refused(INVALID) if address_text.empty?
        line_of(address_text, row, line_count, selection)
      end

      # The one reading of a single address, for resolve and target: the
      # 1-based line it names in first and last (empty text is the
      # cursor line), or its refusal: E20 for an unset visual mark, E16
      # past the last line or for text that is not an address, and "Not
      # implemented: address" for an address Carat does not read: an
      # offset, a ";", a pattern, another mark, or numbers joined by
      # blanks, which Neovim adds.
      #: (String, Integer, Integer, Selection) -> ExRange
      def self.line_of(text, row, line_count, selection)
        number = address(text, row, line_count, selection)
        return refused(NO_MARK) if number == -2
        return refused(unread?(text) ? "#{UNREAD}address #{text}" : INVALID) if number < 0
        return refused(INVALID) if number > line_count
        ExRange.new(first: number, last: number, given: true, error: "", addresses: 1)
      end

      # Whether text, which address could not read, is an address Neovim
      # reads and Carat does not.
      #: (String) -> bool
      def self.unread?(text)
        return true if text.include?("+") || text.include?("-") || text.include?(";")
        return true if text.start_with?("/") || text.start_with?("?") || text.start_with?("'")
        digits = false
        i = 0
        while i < text.bytesize
          byte = text.getbyte(i).to_i
          return false unless (byte >= 48 && byte <= 57) || byte == 32 || byte == 9
          digits = true if byte >= 48 && byte <= 57
          i += 1
        end
        digits
      end

      # The range a count after a line command names, as Neovim's: from
      # the last row, count rows, stopping at the buffer's last row.
      #: (Integer, Integer) -> ExRange
      def counted(count, line_count)
        stop = last + count - 1
        stop = line_count - 1 if stop > line_count - 1
        ExRange.new(first: last, last: stop, given: true, error: "", addresses: addresses)
      end

      # The line number one address names, -2 for a mark that is not set,
      # -1 for an address Carat does not read.
      #: (String, Integer, Integer, Selection) -> Integer
      def self.address(text, row, line_count, selection)
        return row + 1 if text.empty? || text == "."
        return line_count if text == "$"
        if text == "'<" || text == "'>"
          return -2 unless selection.active?
          mark = text == "'<" ? selection.top + 1 : selection.bottom + 1
          return mark > line_count ? line_count : mark
        end
        line_number(text)
      end

      # The decimal number text holds, -1 when it holds anything else.
      #: (String) -> Integer
      def self.line_number(text)
        value = 0
        i = 0
        n = text.bytesize
        while i < n
          byte = text.getbyte(i).to_i
          return -1 if byte < 48 || byte > 57
          value = value * 10 + (byte - 48) if value < MAX_NUMBER
          i += 1
        end
        value
      end
    end
  end
end
