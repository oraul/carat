require_relative "container"
require_relative "display_width"
require_relative "highlight"
require_relative "job_listener"
require_relative "syntax_line"
require_relative "syntax_lines"
require_relative "utf8"

module Carat
  module Domain
    # What owns a container request: it hears each container of a list as
    # found, in the order the tool listed them, and then, once, done, with
    # the reason the request failed or "" when it went well; a list and a
    # start, stop, or restart end with done. The logs of a container end
    # as a job does, line by line and then ended, so this is a JobListener
    # and a logs request reuses the job's streaming. Every call is made on
    # the editor thread, between keys. The text of a container is raw: its
    # owner cleans it where it shows it. The classes of a container's logs
    # are nested here, in the one file that no domain test loads: LogWrap and
    # LogLevel (the rules), LogHead, PanelHead and LogPage (the state of a
    # log tab and of a panel's head row), and the LogViews store that keeps
    # them per buffer id.
    class ContainerListener < JobListener
      # Takes one container of a list.
      # @rbs container: Container
      def found(container)
      end

      # Takes the end of a list, a start, a stop, or a restart: the reason
      # it failed ("" when it did not).
      # @rbs failure: String
      def done(failure)
      end

      # The wrap rule of a container's log page: a log line is never cut, it
      # wraps at the last text cell. The row ends after the last space of the
      # last REACH cells of the width, else after the last of / : , ( in
      # them (a colon followed by a colon is no break, so a break never falls
      # inside ::), else at the cell; a wide character is never split (it
      # starts the next row), and a combining mark stays with its character.
      # A line that fits is its own row, the source string itself. Walked by
      # bytes, so a row costs nothing a character at a time.
      module LogWrap
        REACH = 16
        SPACE = 32
        COLON = 58
        SLASH = 47
        COMMA = 44
        PAREN = 40

        # The rows of the text for a window whose text takes width cells (at
        # least one): the text itself in a list of one when it fits.
        #: (String, Integer) -> Array[String]
        def self.rows(text, width)
          out = [text]
          bytes = text.bytesize
          return out if bytes <= width
          room = width < 1 ? 1 : width
          out.clear
          from = 0
          while from < bytes
            stop = row_end(text, from, room)
            out << (from == 0 && stop == bytes ? text : text.byteslice(from, stop - from).to_s)
            from = stop
          end
          out
        end

        # The code points of the bytes from from to upto, exclusive: the bytes
        # that are no continuation of a character.
        #: (String, Integer, Integer) -> Integer
        def self.chars(text, from, upto)
          n = 0
          i = from
          while i < upto
            n += 1 if (text.getbyte(i).to_i & 0xC0) != 0x80
            i += 1
          end
          n
        end

        # The byte where the row that starts at byte from ends, exclusive:
        # the text's size when what is left fits, else after the break the
        # rule gives, at least one character on.
        #: (String, Integer, Integer) -> Integer
        def self.row_end(text, from, width)
          bytes = text.bytesize
          reach = width - REACH
          i = from
          cells = 0
          space = -1
          mark = -1
          while i < bytes
            code = text.getbyte(i).to_i
            size = 1
            if code >= 0x80
              size = Utf8.size_at(text, i, bytes)
              code = Utf8.code_at(text, i, size)
            end
            step = DisplayWidth.control?(code) ? 1 : DisplayWidth.of(code)
            break if cells + step > width && i > from
            if cells >= reach
              if code == SPACE
                space = i + size
              elsif code == SLASH || code == COMMA || code == PAREN
                mark = i + size
              elsif code == COLON && text.getbyte(i + 1).to_i != COLON
                mark = i + size
              end
            end
            i += size
            cells += step
          end
          return bytes if i >= bytes
          return space if space >= 0
          return mark if mark >= 0
          i
        end
      end

      # The text of a log filter: one literal, ASCII smartcase, which a line
      # holds when it holds the text's bytes (an ASCII capital in the text makes
      # the scan case-sensitive, else an ASCII capital of the line matches its
      # lowercase letter; no other byte is folded). The scan of a line is charged
      # its bytes times the text's length to a search budget (cost), so a text a
      # budget cannot pay for stops the filter before it runs. Walked by bytes,
      # allocating nothing.
      module LogFilter
        CAPITAL_FIRST = 65
        CAPITAL_LAST = 90
        CASE_GAP = 32

        # Whether the text has no ASCII capital, so the scan folds the case.
        #: (String) -> bool
        def self.folded?(pattern)
          i = 0
          size = pattern.bytesize
          while i < size
            code = pattern.getbyte(i).to_i
            return false if code >= CAPITAL_FIRST && code <= CAPITAL_LAST
            i += 1
          end
          true
        end

        # Whether the line holds the text, its case folded when folded says
        # so; the empty text is held by every line.
        #: (String, String, bool) -> bool
        def self.found?(line, pattern, folded)
          size = pattern.bytesize
          return true if size == 0
          last = line.bytesize - size
          return false if last < 0
          first = fold(pattern.getbyte(0).to_i, folded)
          i = 0
          while i <= last
            return true if fold(line.getbyte(i).to_i, folded) == first && same_at?(line, i, pattern, folded)
            i += 1
          end
          false
        end

        # The units a scan of the line for the text is charged: the line's
        # bytes times the text's, a unit a byte for the empty text.
        #: (String, String) -> Integer
        def self.cost(line, pattern)
          size = pattern.bytesize
          line.bytesize * (size == 0 ? 1 : size)
        end

        # Whether the text's bytes after its first are the line's from at + 1.
        #: (String, Integer, String, bool) -> bool
        def self.same_at?(line, at, pattern, folded)
          size = pattern.bytesize
          k = 1
          while k < size
            return false if fold(line.getbyte(at + k).to_i, folded) != fold(pattern.getbyte(k).to_i, folded)
            k += 1
          end
          true
        end

        # The byte, an ASCII capital as its lowercase letter when folded.
        #: (Integer, bool) -> Integer
        def self.fold(code, folded)
          folded && code >= CAPITAL_FIRST && code <= CAPITAL_LAST ? code + CASE_GAP : code
        end

        # The run of token characters (an ASCII letter or digit, or one of
        # . : / _ -) that the cell at code point col of the text stands in,
        # "" when the cell is none: the placeholder of the filter prompt, a
        # request id or `client.rb:88` whole, never its brackets or quotes.
        #: (String, Integer) -> String
        def self.token_at(text, col)
          LogToken.find(text, col).text
        end

        # Whether the byte is one of a token: an ASCII letter or digit, or
        # one of . : / _ -.
        #: (Integer) -> bool
        def self.token_byte?(code)
          return true if code >= 48 && code <= 57
          return true if code >= CAPITAL_FIRST && code <= CAPITAL_LAST
          return true if code >= 97 && code <= 122
          code == 46 || code == 58 || code == 47 || code == 95 || code == 45
        end
      end

      # The place a log line names: the path and the line of a path:line in a
      # source line (path "" and line 0 for none). The token under the cursor
      # (LogToken) is read first, else the first token of
      # the line that holds one. A token holds a place where a colon follows a
      # path and precedes 1 to 9 digits (a line, at least 1) that no letter,
      # underscore, or slash follows, so `client.rb:88:in` and `a.rb:3:5` read
      # their path and line and a column or a name after them is left. A path
      # is the run of token bytes without a colon before that colon, and is one
      # when it holds a slash and a letter or digit, or its last name has an
      # extension of at most EXT_BYTES letters, digits, or underscores with a
      # letter in it, so `08:14:12` and `2.7.1:3` are none. Walked by bytes.
      # A Struct record: mutable, with a reader and a writer per member.
      class LogPlace < Struct.new(:path, :line, keyword_init: true)
        LINE_DIGITS = 9
        EXT_BYTES = 10

        # @rbs @path: String
        # @rbs @line: Integer

        #: (path: String, line: Integer) -> void
        def initialize(path:, line:)
          super()
          self.path = path
          self.line = line
        end

        # Whether the place names a path and a line.
        #: () -> bool
        def found?
          line > 0
        end

        # The place at the cell at code point col of the text: the token
        # under it, else the first place of the text.
        #: (String, Integer) -> LogPlace
        def self.find(text, col)
          size = text.bytesize
          under = LogToken.find(text, col)
          if under.found?
            place = in_token(under.text, 0, under.text.bytesize)
            return place if place.found?
          end
          i = 0
          while i < size
            if LogFilter.token_byte?(text.getbyte(i).to_i)
              stop = i
              stop += 1 while stop < size && LogFilter.token_byte?(text.getbyte(stop).to_i)
              first = in_token(text, i, stop)
              return first if first.found?
              i = stop
            else
              i += 1
            end
          end
          LogPlace.new(path: "", line: 0)
        end

        # The first place of the token that runs from byte from to byte upto,
        # exclusive.
        #: (String, Integer, Integer) -> LogPlace
        def self.in_token(text, from, upto)
          segment = from
          i = from
          while i < upto
            if text.getbyte(i).to_i == 58
              line = line_after(text, i + 1, upto)
              return LogPlace.new(path: text.byteslice(segment, i - segment).to_s, line: line) if line > 0 && path?(text, segment, i)
              segment = i + 1
            end
            i += 1
          end
          LogPlace.new(path: "", line: 0)
        end

        # The line the digits from byte from name, 0 when there are none, more
        # than LINE_DIGITS, none above zero, or a letter, underscore, or slash
        # follows them before byte upto.
        #: (String, Integer, Integer) -> Integer
        def self.line_after(text, from, upto)
          i = from
          number = 0
          while i < upto && text.getbyte(i).to_i >= 48 && text.getbyte(i).to_i <= 57
            number = number * 10 + text.getbyte(i).to_i - 48
            i += 1
          end
          return 0 if i == from || i - from > LINE_DIGITS
          if i < upto
            code = text.getbyte(i).to_i
            return 0 if code == 95 || code == 47 || (code >= 65 && code <= 90) || (code >= 97 && code <= 122)
          end
          number
        end

        # Whether the bytes from from to upto, exclusive, are a path: one with
        # a slash and a letter or digit, or whose last name has an extension
        # with a letter in it.
        #: (String, Integer, Integer) -> bool
        def self.path?(text, from, upto)
          slash = false
          alnum = false
          dot = -1
          i = from
          while i < upto
            code = text.getbyte(i).to_i
            if code == 47
              slash = true
              dot = -1
            elsif code == 46
              dot = i
            elsif code != 45
              alnum = true
            end
            i += 1
          end
          return false unless alnum
          return true if slash
          extension?(text, dot, upto)
        end

        # Whether the bytes after the dot at byte dot, up to byte upto, are
        # an extension: 1 to EXT_BYTES letters, digits, or underscores, a
        # letter among them.
        #: (String, Integer, Integer) -> bool
        def self.extension?(text, dot, upto)
          return false if dot < 0 || upto - dot - 1 < 1 || upto - dot - 1 > EXT_BYTES
          letter = false
          i = dot + 1
          while i < upto
            code = text.getbyte(i).to_i
            return false if code == 45
            letter = true if (code >= 65 && code <= 90) || (code >= 97 && code <= 122)
            i += 1
          end
          letter
        end
      end

      # The token the log's token search reads: the run of token bytes (LogFilter:
      # an ASCII letter or digit, or one of . : / _ -) the cell under the cursor
      # stands in, in the source line, so brackets and quotes are no part of it
      # and a request id or `client.rb:88:in` is one token; a cell that is no
      # token cell names none (text "" and from -1). from is the code point
      # column of its first cell. Walked by bytes. A Struct record: mutable,
      # with a reader and a writer per member.
      class LogToken < Struct.new(:text, :from, keyword_init: true)
        # @rbs @text: String
        # @rbs @from: Integer

        #: (text: String, from: Integer) -> void
        def initialize(text:, from:)
          super()
          self.text = text
          self.from = from
        end

        # Whether the cell names a token.
        #: () -> bool
        def found?
          from >= 0
        end

        # The token the cell at code point col of the text stands in.
        #: (String, Integer) -> LogToken
        def self.find(text, col)
          return LogToken.new(text: "", from: -1) if col < 0 || col >= text.length
          at = text[0, col].to_s.bytesize
          return LogToken.new(text: "", from: -1) unless LogFilter.token_byte?(text.getbyte(at).to_i)
          size = text.bytesize
          from = at
          from -= 1 while from > 0 && LogFilter.token_byte?(text.getbyte(from - 1).to_i)
          upto = at
          upto += 1 while upto < size && LogFilter.token_byte?(text.getbyte(upto).to_i)
          LogToken.new(text: text.byteslice(from, upto - from).to_s, from: text.byteslice(0, from).to_s.length)
        end
      end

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

        # The start of the first bracketed request id at or after from and
        # before stop, -1 for none: the scan ends at the row's end, so a long
        # line costs each of its rows its own bytes, not the rest of the line.
        #: (String, Integer, Integer) -> Integer
        def self.request_at(text, from, stop)
          last = text.bytesize - ID_BYTES
          last = stop - 1 if stop - 1 < last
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
          at = request_at(source, floor > offset - ID_BYTES ? floor : offset - ID_BYTES, stop)
          while at >= 0 && at < stop
            clip(row, offset, stop, at, at + ID_BYTES, Highlight::MARKUP_MINOR, tokens)
            at = request_at(source, at + ID_BYTES, stop)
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

      # What the head row of a log tab says besides the container's name,
      # which is the buffer's title: kind, the word the status bar names the
      # buffer's type with (`logs`, "" for a buffer with no head row), state,
      # the container's state as the host's last list gave it, and follow,
      # the view's follow state: FOLLOWING while the cursor is on the last
      # row, PAUSED when a motion left it, ENDED once the job ended; fresh,
      # the source lines that arrived since the pause, and news, its text
      # (`3 new`, "" for none); the filter readout, filter, the text of the
      # page's filter, and counts, the sources shown over the sources kept
      # (`11/38`), both "" when no filter is on; container, the id of the
      # container the log follows, and working, whether a restart asked from
      # the log runs (the state then reads restarting and a dim … follows it).
      # ArrangeView settles the state after every key
      # (settle), the log view counts a line arriving (arrived), and both set
      # the strings only when the state or the count changes, so painting the
      # head allocates nothing. A buffer that is no log has the shared
      # LogViews::NO_HEAD, which is never changed. A Struct record: mutable,
      # with a reader and a writer per member.
      class LogHead < Struct.new(:kind, :state, :follow, :fresh, :news, :filter, :counts, :container, :working, keyword_init: true)
        FOLLOWING = "following"
        PAUSED = "paused"
        ENDED = "ended"
        NO_NEWS = ""

        # @rbs @kind: String
        # @rbs @state: String
        # @rbs @follow: String
        # @rbs @fresh: Integer
        # @rbs @news: String
        # @rbs @filter: String
        # @rbs @counts: String
        # @rbs @container: String
        # @rbs @working: bool

        #: (kind: String, state: String, follow: String) -> void
        def initialize(kind:, state:, follow:)
          super()
          self.kind = kind
          self.state = state
          self.follow = follow
          self.fresh = 0
          self.news = NO_NEWS
          self.filter = ""
          self.counts = ""
          self.container = ""
          self.working = false
        end

        # Sets the filter readout from the page: its text, and the sources it
        # shows over the sources it keeps (`11/38`), both empty when no
        # filter is on. The strings are made here, when the page changes,
        # never when the head is painted.
        #: (String, Integer, Integer) -> void
        def read(text, shown, kept)
          self.filter = text.dup
          self.counts = text.empty? ? "" : "#{shown}/#{kept}"
        end

        # Whether the head row shows a filter readout.
        #: () -> bool
        def filtering?
          !filter.empty?
        end

        # The follow state after a key or a change: following when the cursor
        # is on the last row, with the count of new lines reset, else paused;
        # an ended job stays ended.
        #: (bool) -> void
        def settle(on_last)
          return if follow == ENDED
          if on_last
            return if follow == FOLLOWING
            self.follow = FOLLOWING
            self.fresh = 0
            self.news = NO_NEWS
          else
            self.follow = PAUSED if follow != PAUSED
          end
        end

        # A source line arrived: counted when the view is paused.
        #: () -> void
        def arrived
          return unless follow == PAUSED
          self.fresh = fresh + 1
          self.news = "#{fresh} new"
        end

        # Whether the head row shows the count of new lines after the
        # follow state.
        #: () -> bool
        def counting?
          fresh > 0 && follow == PAUSED
        end

        # Whether the head row is drawn: the buffer is a log.
        #: () -> bool
        def shown?
          !kind.empty?
        end
      end

      # What the head row of a plugin's list panel says besides its title: the
      # count, dim, two cells after the title, and the keys, hints right-aligned
      # to the last text cell. A hint is one entry of the list the plugin gave,
      # its key and its label split at the first space, with the cells the two
      # take and the one between them, measured once when the plugin sets the
      # head, so painting the head allocates nothing. The head is set only by a
      # request of the plugin (set), never per key or per frame. A buffer that
      # holds no list has the shared LogViews::NO_PANEL, which is never changed.
      # A Struct record: mutable, with a reader and a writer per member.
      class PanelHead < Struct.new(:tally, :hint_keys, :hint_labels, :hint_cells, keyword_init: true)
        # The hints a head holds at most, and the bytes of one hint and of the
        # count.
        MAX_HINTS = 8
        MAX_HINT_BYTES = 40
        MAX_COUNT_BYTES = 12

        # @rbs @tally: String
        # @rbs @hint_keys: Array[String]
        # @rbs @hint_labels: Array[String]
        # @rbs @hint_cells: Array[Integer]

        # The empty lists are stored through the writers, so their element
        # types are the pinned ones.
        #: () -> void
        def initialize
          super()
          self.tally = ""
          self.hint_keys = [""]
          self.hint_keys.clear
          self.hint_labels = [""]
          self.hint_labels.clear
          self.hint_cells = [0]
          self.hint_cells.clear
        end

        # Whether the head row is drawn: the head holds a hint.
        #: () -> bool
        def shown?
          !hint_keys.empty?
        end

        # The reason the count and hints are refused, "" when they are plain:
        # a hint is text of at most MAX_HINT_BYTES bytes with no control
        # character, there are at most MAX_HINTS of them, and the count is at
        # most MAX_COUNT_BYTES bytes of the same kind.
        #: (String, Array[String]) -> String
        def self.refusal(count, hints)
          return "Too many hints: at most #{MAX_HINTS}" if hints.length > MAX_HINTS
          return "The count is plain text of at most #{MAX_COUNT_BYTES} bytes" unless plain?(count, MAX_COUNT_BYTES)
          i = 0
          while i < hints.length
            return "A hint is plain text of at most #{MAX_HINT_BYTES} bytes" unless plain?(hints[i].to_s, MAX_HINT_BYTES)
            i += 1
          end
          ""
        end

        # Whether the text is at most the bytes long with no control byte.
        #: (String, Integer) -> bool
        def self.plain?(text, limit)
          return false if text.bytesize > limit
          i = 0
          while i < text.bytesize
            code = text.getbyte(i).to_i
            return false if code < 32 || code == 127
            i += 1
          end
          true
        end

        # Sets the count and the hints, each hint a key and its label split at
        # the first space, and keeps the cells of each; the plugin's request
        # checked them with refusal first.
        #: (String, Array[String]) -> void
        def set(count_text, hints)
          self.tally = count_text
          hint_keys.clear
          hint_labels.clear
          hint_cells.clear
          i = 0
          while i < hints.length
            hint = hints[i].to_s
            space = hint.index(" ")
            key = space.nil? ? hint : hint[0, space].to_s
            label = space.nil? ? "" : hint[space + 1, hint.length].to_s
            hint_keys << key
            hint_labels << label
            width = DisplayWidth.text_width(key, 0)
            width += 1 + DisplayWidth.text_width(label, 0) unless label.empty?
            hint_cells << width
            i += 1
          end
        end
      end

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
      # source's string. Each source has its level (LogLevel, found once when
      # it arrives, a line with none taking the one before it) and each row its
      # tones (SyntaxLine, built when the row is: the level word, the run
      # before it, and a request id, SyntaxLine::NONE for a row with none), so
      # a frame only reads them. A Struct record: mutable, with a reader and a writer
      # per member.
      class LogPage < Struct.new(:texts, :row_source, :starts, :width, :ranks, :tones, :heads, :shows, :plan, :filter, :folded, :visible, :wanted, :anchor, keyword_init: true)
        LIMIT = 10_000
        TRIM = 1000
        ROW_LIMIT = 40_000
        ROW_SLACK = 4000
        ARRIVAL = 65_536

        # @rbs @texts: Array[String]
        # @rbs @row_source: Array[Integer]
        # @rbs @starts: Array[Integer]
        # @rbs @width: Integer
        # @rbs @ranks: Array[Integer]
        # @rbs @tones: SyntaxLines
        # @rbs @heads: Array[Integer]
        # @rbs @shows: Array[bool]
        # @rbs @plan: Array[bool]
        # @rbs @filter: String
        # @rbs @folded: bool
        # @rbs @visible: Integer
        # @rbs @wanted: String
        # @rbs @anchor: Integer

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
          self.ranks = []
          self.tones = SyntaxLines.new
          self.heads = [0]
          heads.clear
          self.shows = [true]
          shows.clear
          self.plan = [true]
          plan.clear
          self.filter = ""
          self.folded = true
          self.visible = 0
          self.wanted = ""
          self.anchor = 0
        end

        # Keeps the text a plugin asked the page to filter by, which the
        # frame's task shows (a text other than the filter the page shows).
        #: (String) -> void
        def want(text)
          self.wanted = text
          nil
        end

        # Whether the text asked for is not the filter the page shows.
        #: () -> bool
        def asked?
          wanted != filter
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

        # The level of the line whose first row the row is, NONE for any
        # other row (a continuation row, a row past the page).
        #: (Integer) -> Integer
        def rank_at(row)
          return LogLevel::NONE if row < 0 || row >= row_source.length || continued?(row)
          ranks[row_source[row]]
        end

        # The source line of the row: the last one for a row past the page.
        # A page that shows no row (no line yet, or a filter no record
        # holds) answers the source its cursor stood on when it emptied
        # (keep), 0 when none: a source no row shows, which no key may read
        # as the line under the cursor (shown_count says so).
        #: (Integer) -> Integer
        def source_at(row)
          return (anchor < texts.length ? anchor : 0) if row_source.empty?
          return row_source[row_source.length - 1] if row >= row_source.length
          row < 0 ? row_source[0] : row_source[row]
        end

        # Notes the source the cursor stood on when the page showed no row,
        # so the page that shows rows again puts it back there.
        #: (Integer) -> void
        def keep(source)
          self.anchor = source < 0 ? 0 : source
          nil
        end

        # The first row of the source line: past the last row for a source
        # the page does not hold.
        #: (Integer) -> Integer
        def row_of(source)
          return row_source.length if source >= starts.length
          source < 0 ? 0 : starts[source]
        end

        # The column of the cell at row and col in its source line, in code
        # points: col and the characters of the rows of the source before row,
        # counted by the wrap rule, so a token a wrap split over rows is read
        # whole. Allocates nothing.
        #: (Integer, Integer, Integer) -> Integer
        def source_col(source, row, col)
          return col if source < 0 || source >= texts.length
          text = texts[source]
          room = width < 1 ? 1 : width
          bytes = text.bytesize
          total = col
          at = row_of(source)
          from = 0
          while at < row && from < bytes
            stop = LogWrap.row_end(text, from, room)
            total += LogWrap.chars(text, from, stop)
            from = stop
            at += 1
          end
          total
        end

        # Adds the cleaned source line and answers its rows, which the caller
        # splices in at the end of the buffer and does not change. Under a
        # filter the line is tested as it comes: the first line of a record
        # shows the record when it holds the text, a later line of a record
        # shown joins it, and a later line of a record hidden that holds the
        # text shows the record whole, the rows of the hidden lines before it
        # coming first; any other line holds no rows. A line is scanned no
        # more than ARRIVAL units (LogFilter.cost) are worth, as no search
        # budget is paid here, in the frame loop: a costlier line is not
        # scanned and counts as a hit, so it is never lost and no burst of
        # long lines stalls a key or a frame.
        #: (String) -> Array[String]
        def add(text)
          source = texts.length
          before = ranks.empty? ? LogLevel::NONE : ranks[ranks.length - 1]
          head = (LogLevel.word_start(text) >= 0 || before == LogLevel::NONE) ? source : heads[source - 1]
          first = source
          show = true
          unless filter.empty?
            paid = LogFilter.cost(text, filter) <= ARRIVAL
            if head == source
              show = !paid || LogFilter.found?(text, filter, folded)
            elsif !shows[source - 1]
              show = !paid || LogFilter.found?(text, filter, folded)
              first = head if show
            end
          end
          texts << text
          ranks << LogLevel.of(text, before)
          heads << head
          shows << show
          starts << row_source.length
          return put(source) if show && first == source
          rows = [""]
          rows.clear
          return rows unless show
          k = first
          while k <= source
            shows[k] = true
            starts[k] = row_source.length
            each = put(k)
            j = 0
            while j < each.length
              rows << each[j]
              j += 1
            end
            k += 1
          end
          rows
        end

        # The source's record: the first source of the record it is in.
        #: (Integer) -> Integer
        def record_of(source)
          source < 0 || source >= heads.length ? source : heads[source]
        end

        # Whether the source holds rows: a filter shows its record.
        #: (Integer) -> bool
        def source_shown?(source)
          source >= 0 && source < shows.length && shows[source]
        end

        # The first source of the count-th shown record of the level after
        # the source (forward), or before the source's own record (back), -1
        # when there is none. A record of a level is one whose first line
        # holds that level word, the lines after it with none part of it, so
        # a stack trace is skipped whole; a count past the last record lands
        # on it. A source past the page is scanned from its end. An integer
        # scan over the kept levels and flags, nothing allocated.
        #: (Integer, Integer, bool, Integer) -> Integer
        def jump(source, level, forward, count)
          last = texts.length - 1
          source = last if source > last
          want = count < 1 ? 1 : count
          found = -1
          i = forward ? source + 1 : record_of(source) - 1
          while i >= 0 && i <= last && want > 0
            if heads[i] == i && ranks[i] == level && shows[i]
              found = i
              want -= 1
            end
            i += forward ? 1 : -1
          end
          found
        end

        # The sources the page shows.
        #: () -> Integer
        def shown_count
          visible
        end

        # The sources the plan has decided.
        #: () -> Integer
        def planned
          plan.length
        end

        # Starts a plan of a filter: no source is decided.
        #: () -> void
        def plan_start
          self.plan = [true]
          plan.clear
          nil
        end

        # Decides the next records of the plan for the text, about count
        # sources of them whole, each record shown when a line of it holds the
        # text; a line is charged its bytes times the text's from left, the
        # units still to spend, until a hit ends the record's scan. A plan
        # that stands inside a record, the lines that arrived after a slice
        # decided its head, goes on with the record: a head that was shown is
        # not scanned again, and a new line that hits flips the lines of the
        # record decided before it to shown. Answers the units left, -1 when
        # a scan could not be paid for and the plan stopped there.
        #: (String, Integer, Integer) -> Integer
        def plan_slice(text, count, left)
          fold = LogFilter.folded?(text)
          stop = plan.length + count
          while plan.length < texts.length && plan.length < stop
            start = plan.length
            first = heads[start]
            last = start
            last += 1 while last + 1 < texts.length && heads[last + 1] == first
            hit = first < start && plan[first]
            k = start
            while k <= last && !hit
              units = LogFilter.cost(texts[k], text)
              return -1 if units > left
              left -= units
              hit = LogFilter.found?(texts[k], text, fold)
              k += 1
            end
            k = first
            while k < start && hit
              plan[k] = true
              k += 1
            end
            k = start
            while k <= last
              plan << hit
              k += 1
            end
          end
          left
        end

        # Shows the sources the finished plan decided and the filter's text,
        # and answers the rows for a window of room text cells, as rebuild
        # does.
        #: (Integer, String) -> Array[String]
        def refilter(room, text)
          self.filter = text
          self.folded = LogFilter.folded?(text)
          self.shows = plan
          self.plan = [true]
          plan.clear
          count_shown
          rebuild(room)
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
          none = [""]
          none.clear
          self.tones = SyntaxLines.new
          i = 0
          while i < texts.length
            firsts << rows.length
            each = shows[i] ? LogWrap.rows(texts[i], room) : none
            tone(texts[i], each, ranks[i]) if shows[i]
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

        # The rows of the source, wrapped for the page's width, put at the end
        # of the page: its rows' owners, and their tones.
        #: (Integer) -> Array[String]
        def put(source)
          each = LogWrap.rows(texts[source], width)
          tone(texts[source], each, ranks[source])
          j = 0
          while j < each.length
            row_source << source
            j += 1
          end
          self.visible = visible + 1
          each
        end

        # Counts the sources the page shows.
        #: () -> void
        def count_shown
          n = 0
          i = 0
          while i < shows.length
            n += 1 if shows[i]
            i += 1
          end
          self.visible = n
        end

        # Adds the tones of the rows of a source of the level, one entry a
        # row, each row's bytes counted from the source's start.
        #: (String, Array[String], Integer) -> void
        def tone(text, rows, level)
          ws = LogLevel.word_start(text)
          we = ws < 0 ? -1 : LogLevel.word_end(text, ws)
          offset = 0
          k = 0
          while k < rows.length
            tones.add(LogLevel.tones(text, rows[k], offset, ws, we, level))
            offset += rows[k].bytesize
            k += 1
          end
        end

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
          self.anchor = anchor > count ? anchor - count : 0
          self.texts = texts[count, texts.length - count]
          self.ranks = ranks[count, ranks.length - count]
          self.shows = shows[count, shows.length - count]
          if plan.length > count
            self.plan = plan[count, plan.length - count]
          else
            self.plan = [true]
            plan.clear
          end
          moved = [0]
          moved.clear
          i = count
          while i < heads.length
            first = heads[i] - count
            moved << (first < 0 ? 0 : first)
            i += 1
          end
          self.heads = moved
          count_shown
          kept = SyntaxLines.new
          i = rows
          while i < tones.count
            kept.add(tones.at(i))
            i += 1
          end
          self.tones = kept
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

      # The log state of the buffers, kept per buffer id: the head, the page,
      # and the panel head a buffer would otherwise hold, so the buffer
      # requires none of them (a domain test loads the buffer, not the log
      # classes, and Spinel analyzes every method of every file a program
      # loads). The buffer says only whether it is a log (Buffer#logged) or a
      # panel with a head row (Buffer#paneled); whoever builds the state (the
      # container requests, the window requests) keeps it here, and whoever
      # paints it or settles it (ArrangeView, the log rebuild, the frame
      # presenter) reads it by the buffer's id. An id that was never kept
      # answers the shared NO_HEAD, NO_PAGE, or NO_PANEL, which draw nothing
      # and are never changed. The builders forget the ids of buffers that
      # were closed: the container requests when the plugin cancels a job
      # (it does as a log's buffer closes) and when a log opens, the window
      # requests when a panel opens, so a closed log's page is held only
      # until the plugin's buffer_close event is served. A few logs at most, so
      # a lookup is a short scan that allocates nothing.
      class LogViews
        # The head of every buffer that is no log, shared.
        NO_HEAD = LogHead.new(kind: "", state: "", follow: "")
        # The page of every buffer that is no log, shared.
        NO_PAGE = LogPage.new(width: 0)
        # The head of every buffer that is no list panel, shared.
        NO_PANEL = PanelHead.new

        # @rbs @log_ids: Array[Integer]
        # @rbs @heads: Array[LogHead]
        # @rbs @pages: Array[LogPage]
        # @rbs @panel_ids: Array[Integer]
        # @rbs @panels: Array[PanelHead]

        #: () -> void
        def initialize
          @log_ids = [0]
          @log_ids.clear
          @heads = [NO_HEAD]
          @heads.pop
          @pages = [NO_PAGE]
          @pages.pop
          @panel_ids = [0]
          @panel_ids.clear
          @panels = [NO_PANEL]
          @panels.pop
        end

        # The head row of the log in the buffer with the id, NO_HEAD for none.
        #: (Integer) -> LogHead
        def head_of(id)
          at = @log_ids.index(id)
          at.nil? ? NO_HEAD : @heads[at]
        end

        # The page of the log in the buffer with the id, NO_PAGE for none.
        #: (Integer) -> LogPage
        def page_of(id)
          at = @log_ids.index(id)
          at.nil? ? NO_PAGE : @pages[at]
        end

        # The head row of the panel in the buffer with the id, NO_PANEL for
        # none.
        #: (Integer) -> PanelHead
        def panel_of(id)
          at = @panel_ids.index(id)
          at.nil? ? NO_PANEL : @panels[at]
        end

        # Keeps the head and the page of the log in the buffer with the id,
        # in place of the ones it had.
        #: (Integer, LogHead, LogPage) -> void
        def keep_log(id, head, page)
          at = @log_ids.index(id)
          if at.nil?
            @log_ids << id
            @heads << head
            @pages << page
          else
            @heads[at] = head
            @pages[at] = page
          end
          nil
        end

        # The head row of the panel in the buffer with the id, a new one
        # kept when it has none.
        #: (Integer) -> PanelHead
        def panel_for(id)
          at = @panel_ids.index(id)
          if at.nil?
            @panel_ids << id
            @panels << PanelHead.new
            at = @panels.length - 1
          end
          @panels[at]
        end

        # The ids of the buffers that hold a log.
        #: () -> Array[Integer]
        def log_ids
          @log_ids
        end

        # The ids of the buffers that hold a panel head.
        #: () -> Array[Integer]
        def panel_ids
          @panel_ids
        end

        # Lets go of what is kept for the id: its log and its panel head.
        #: (Integer) -> void
        def forget(id)
          at = @log_ids.index(id)
          unless at.nil?
            @log_ids.delete_at(at)
            @heads.delete_at(at)
            @pages.delete_at(at)
          end
          at = @panel_ids.index(id)
          unless at.nil?
            @panel_ids.delete_at(at)
            @panels.delete_at(at)
          end
          nil
        end
      end
    end
  end
end
