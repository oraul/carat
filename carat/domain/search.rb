require_relative "utf8"
require_relative "buffer"
require_relative "markdown_text"
require_relative "search_pattern"
require_relative "search_budget"
require_relative "search_hit"

module Carat
  module Domain
    # Pattern search over a buffer, line by line, as pure functions: the
    # next or previous match from a position, wrapping around the buffer,
    # and the matches of one line. Columns are code points, as
    # Regexp#match takes and gives them. Every scan is paid from a
    # SearchBudget before the engine runs (the line's length, since the
    # engine finds a code point position from the line start, plus the
    # characters it may read times the pattern's size), so no search
    # outlives its budget however many matches a line has, and an error
    # of the engine stops the budget instead of reaching the editor.
    # A line that is not valid UTF-8, on which the engine raises, is
    # matched through a copy with U+FFFD for each byte that starts no
    # character, which has exactly the line's characters. In a reading
    # view a match must start inside what its row draws (drawn?): not in
    # the blanks before or after the row's text, nor on the mark of a
    # wrapped code row.
    module Search
      REPLACEMENT = "\u{FFFD}"

      # The search prompts, which the grammar reads a pattern for, and the
      # searches that complete at once; both are motions under an
      # operator.
      PROMPT_NAMES = ["search.forward", "search.backward"]
      MOTION_NAMES = ["search.next", "search.previous", "search.word_forward", "search.word_backward", "search.partial_word_forward", "search.partial_word_backward"]
      # The short descriptions of both, in the same order, for the key hints.
      PROMPT_DESCRIPTIONS = ["Search forward", "Search backward"]
      MOTION_DESCRIPTIONS = ["Next match", "Previous match", "Word under cursor forward", "Word under cursor backward", "Partial word forward", "Partial word backward"]

      BOTTOM = "search hit BOTTOM, continuing at TOP"
      TOP = "search hit TOP, continuing at BOTTOM"
      NO_PREVIOUS = "E35: No previous regular expression"
      NO_STRING = "E348: No string under cursor"
      STOPPED = "E363: search stopped, pattern too costly here"

      # Whether an action is a search.
      #: (String) -> bool
      def self.action?(name)
        name.start_with?("search.") && (PROMPT_NAMES.include?(name) || MOTION_NAMES.include?(name))
      end

      # The count-th match after (forward) or before a position, starting
      # again at the other end of the buffer when it passes one. The hit
      # says where, whether it wrapped, or why there is none.
      #: (Buffer, SearchPattern, Integer, Integer, bool, Integer, SearchBudget) -> SearchHit
      def self.find(buffer, pattern, row, col, forward, count, budget)
        hit = SearchHit.new(row: row, col: col)
        n = count > 0 ? count : 1
        while n > 0
          from_row = hit.row
          from_col = hit.col
          if forward
            step_forward(buffer, pattern, from_row, from_col, budget, hit)
          else
            step_backward(buffer, pattern, from_row, from_col, budget, hit)
          end
          if budget.stopped
            hit.status = :stopped
            return hit
          end
          return hit unless hit.found?
          n -= 1
          hit.status = :missing if n > 0
        end
        hit.status = :found
        hit
      end

      # The first row, from row from looking forward or backward and round
      # the end of the buffer, whose line the pattern matches, -1 when
      # none does or the budget ran out (the budget says which). from may
      # lie one line past either end, and is the row looked at first.
      #: (Buffer, SearchPattern, Integer, bool, SearchBudget) -> Integer
      def self.row_matching(buffer, pattern, from, forward, budget)
        lines = buffer.line_count
        at = from
        at += lines while at < 0
        at -= lines while at >= lines
        seen = 0
        while seen < lines
          text = searchable(buffer.line(at))
          found = match_at(pattern, text, text.length, 0, budget)
          return -1 if budget.stopped
          return at unless found.nil?
          at += forward ? 1 : -1
          at = 0 if at >= lines
          at = lines - 1 if at < 0
          seen += 1
        end
        -1
      end

      # The text the engine matches for a line: the line itself when it
      # is valid UTF-8, else a copy with U+FFFD for each illegal byte.
      #: (String) -> String
      def self.searchable(line)
        return line if line.valid_encoding?
        out = +""
        n = line.bytesize
        i = 0
        run = 0
        while i < n
          size = Utf8.size_at(line, i, n)
          if size == 1 && line.getbyte(i).to_i >= 0x80
            out << line.byteslice(run, i - run).to_s if i > run
            out << REPLACEMENT
            run = i + 1
          end
          i += size
        end
        out << line.byteslice(run, n - run).to_s if n > run
        out.force_encoding(Encoding::UTF_8)
      end

      # The first match in text, of length code points, starting at the
      # code point from or later, nil when there is none or the budget
      # cannot pay for the scan. The length is charged on every call and
      # never refunded: finding from costs up to the line's length on text
      # that is not ASCII (docs/spinel-notes.md), whatever the scan reads.
      # Returns the MatchData, or nil. Typed by parameter lines: Spinel
      # cannot pin MatchData, so a signature naming it is not applied.
      # @rbs pattern: SearchPattern
      # @rbs text: String
      # @rbs length: Integer
      # @rbs from: Integer
      # @rbs budget: SearchBudget
      def self.match_at(pattern, text, length, from, budget)
        return nil if from > length
        size = pattern.size
        worst = (length - from + 1) * size
        budget.charge(length + worst)
        return nil if budget.stopped
        found = pattern.regexp.match(text, from)
        used = found.nil? ? length - from + 1 : found.end(0) - from + 1
        budget.refund(worst - used * size)
        found
      rescue RegexpError, ArgumentError
        budget.stop
        nil
      end

      # The start of the last match in text, of length code points, that
      # starts before limit and that row of buffer draws, -1 when none
      # does.
      #: (SearchPattern, String, Integer, Integer, SearchBudget, Buffer, Integer) -> Integer
      def self.last_before(pattern, text, length, limit, budget, buffer, row)
        last = -1
        from = 0
        while from < limit
          found = match_at(pattern, text, length, from, budget)
          break if found.nil?
          start = found.begin(0)
          break if start >= limit
          last = start if drawn?(buffer, row, text, start)
          from = start + 1
        end
        last
      end

      # The first column of a reading view's row a match may start in: past
      # the blanks that begin the row (its margin) and, on a figure's row, a
      # wrapped code row's mark and the space after it.
      #: (String, bool) -> Integer
      def self.lo_edge(text, figure)
        size = text.bytesize
        blanks = 0
        blanks += 1 while blanks < size && text.getbyte(blanks) == 32
        return blanks unless figure
        return blanks + 2 if text.getbyte(blanks) == MarkdownText::ASCII_WRAP_MARK.getbyte(0) && text.getbyte(blanks + 1) == 32
        wide = MarkdownText::WRAP_MARK.bytesize
        return blanks + 2 if text.byteslice(blanks, wide) == MarkdownText::WRAP_MARK && text.getbyte(blanks + wide) == 32
        blanks
      end

      # The column a match of a reading view's row may not start at or
      # after: where the blanks that end the row (its padding) begin.
      #: (String) -> Integer
      def self.hi_edge(text)
        size = text.bytesize
        blanks = 0
        blanks += 1 while blanks < size && text.getbyte(size - 1 - blanks) == 32
        text.length - blanks
      end

      # Whether a match starting at col of the row's text lies in what the
      # row draws: always for a buffer that is not a reading view, else
      # from lo_edge up to hi_edge.
      #: (Buffer, Integer, String, Integer) -> bool
      def self.drawn?(buffer, row, text, col)
        return true unless buffer.reading?
        figure = row < buffer.figures.length && buffer.figures[row]
        col >= lo_edge(text, figure) && col < hi_edge(text)
      end

      # Where the match at (row, col) stands among the matches of the
      # pattern in the buffer, as [place, total], place counting from 1
      # the matches that start at or before it; [0, 0] when the budget
      # stops the count. A match is counted from every start the search
      # can reach, as the next one is looked for from begin + 1.
      #: (Buffer, SearchPattern, Integer, Integer, SearchBudget) -> Array[Integer]
      def self.tally(buffer, pattern, row, col, budget)
        place = 0
        total = 0
        at = 0
        lines = buffer.line_count
        while at < lines
          text = searchable(buffer.line(at))
          length = text.length
          from = 0
          while from <= length
            found = match_at(pattern, text, length, from, budget)
            return [0, 0] if budget.stopped
            break if found.nil?
            start = found.begin(0)
            if drawn?(buffer, at, text, start)
              total += 1
              place = total if at < row || (at == row && resting_col(start, length) <= col)
            end
            from = start + 1
          end
          at += 1
        end
        [place, total]
      end

      # The end of the match that starts at col of text, of length code
      # points, col when none does.
      #: (SearchPattern, String, Integer, Integer, SearchBudget) -> Integer
      def self.end_at(pattern, text, length, col, budget)
        found = match_at(pattern, text, length, col, budget)
        return col if found.nil? || found.begin(0) != col
        found.end(0)
      end

      # The column a normal-mode cursor takes for a match starting at
      # start on a line of length characters: a match at the line end
      # stands on the last character.
      #: (Integer, Integer) -> Integer
      def self.resting_col(start, length)
        start >= length && length > 0 ? length - 1 : start
      end

      # One search forward from (row, col) into hit: the first match whose
      # start the cursor would not already stand on, then the following
      # rows, then from the top down to the starting row.
      #: (Buffer, SearchPattern, Integer, Integer, SearchBudget, SearchHit) -> void
      def self.step_forward(buffer, pattern, row, col, budget, hit)
        lines = buffer.line_count
        at = row
        from = col + 1
        wrapped = false
        while true
          text = searchable(buffer.line(at))
          length = text.length
          found = match_at(pattern, text, length, from, budget)
          while !found.nil? && ((!wrapped && at == row && resting_col(found.begin(0), length) <= col) || !drawn?(buffer, at, text, found.begin(0)))
            found = match_at(pattern, text, length, found.begin(0) + 1, budget)
          end
          return if budget.stopped
          unless found.nil?
            hit.wrapped = true if wrapped
            hit.land(at, found.begin(0), found.end(0))
            return
          end
          break if wrapped && at == row
          at += 1
          from = 0
          if at >= lines
            at = 0
            wrapped = true
          end
        end
        hit.status = :missing
      end

      # One search backward from (row, col) into hit: the last match on
      # the starting row that starts before col, then the rows above, then
      # from the bottom up to the starting row.
      #: (Buffer, SearchPattern, Integer, Integer, SearchBudget, SearchHit) -> void
      def self.step_backward(buffer, pattern, row, col, budget, hit)
        lines = buffer.line_count
        at = row
        wrapped = false
        while true
          text = searchable(buffer.line(at))
          length = text.length
          limit = !wrapped && at == row ? col : length + 1
          start = last_before(pattern, text, length, limit, budget, buffer, at)
          return if budget.stopped
          if start >= 0
            hit.wrapped = true if wrapped
            hit.land(at, start, end_at(pattern, text, length, start, budget))
            return
          end
          break if wrapped && at == row
          at -= 1
          if at < 0
            at = lines - 1
            wrapped = true
          end
        end
        hit.status = :missing
      end
    end
  end
end
