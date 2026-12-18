require_relative "groups"
require_relative "keywords"
require_relative "line_state"

module Carat
  module Plugins
    module Dockerfile
      # Tokenizes one line of a Dockerfile from the state at its start and
      # returns the state at its end (LineState): whether the line is
      # continued by a backslash, and whether a here-document it opened
      # (<<EOF in a RUN, COPY, or ADD) is open, with the word that ends it.
      # Only the first here-document of a line is followed. It scans bytes and appends tokens as (start, length, id) triples in
      # code point columns, converting byte offsets through a map only for
      # a line with non-ASCII bytes; no string is made per token. A line
      # holds, in the first word of an instruction, the instruction; a
      # comment is a line whose first non-blank byte is #; a string is
      # quoted with " (where a backslash escapes and a variable shows) or
      # ' (text to its closing quote); a variable is $NAME or ${...}. ids
      # maps a Groups index to the editor's group id, -1 for one not
      # resolved, which is then not emitted.
      class Tokenizer
        attr_accessor :ids #: Array[Integer]

        # @rbs @text: String
        # @rbs @size: Integer
        # @rbs @out: Array[Integer]
        # @rbs @ascii: bool
        # @rbs @map: Array[Integer]
        # @rbs @continued: bool
        # @rbs @capable: bool
        # @rbs @dash: bool
        # @rbs @length: Integer
        # @rbs @hash: Integer

        #: () -> void
        def initialize
          @ids = Array.new(Groups::NAMES.length, -1)
          @text = ""
          @size = 0
          @out = []
          @ascii = true
          @map = Array.new(0, 0)
          @continued = false
          @capable = false
          @dash = false
          @length = 0
          @hash = 0
        end

        # Tokenizes text from state into tokens and returns the end state.
        #: (String, Integer, Array[Integer]) -> Integer
        def call(text, state, tokens)
          @text = text
          @size = text.bytesize
          @out = tokens
          prepare_columns
          return body_line(state) if LineState.body(state) == 1
          carried = LineState.continued(state) == 1
          @continued = false
          @capable = carried && LineState.capable(state) == 1
          @length = 0
          line(carried)
          return LineState.pack_body(@dash, @length, @hash) if @length > 0
          @continued ? LineState.pack_continued(@capable) : 0
        end

        private

        # The tokens of a line of code: a comment whole, or an instruction
        # and the rest of the line; carried is true when the line above is
        # continued, so the line is no instruction, and a blank line or a
        # comment leaves the continuation as it was.
        #: (bool) -> void
        def line(carried)
          @continued = carried
          pos = skip_blanks(0)
          return if pos >= @size
          if byte(pos) == 35
            emit(pos, @size, Groups::COMMENT)
            return
          end
          @continued = false
          if carried
            scan(pos, false)
            return
          end
          kind = instruction_at(pos)
          if kind != Keywords::NONE
            pos = blank_end(pos)
            if kind == Keywords::ONBUILD
              from = skip_blanks(pos)
              inner = instruction_at(from)
              if inner != Keywords::NONE
                pos = blank_end(from)
                kind = inner
              end
            end
          end
          @capable = kind == Keywords::HEREDOC
          scan(pos, kind == Keywords::FROM)
        end

        # A line of a here-document: its end when it is the word alone, after
        # the tabs when the opener had a dash, and otherwise text. The state
        # stays what it was until the end.
        #: (Integer) -> Integer
        def body_line(state)
          from = 0
          if LineState.dash(state) == 1
            from += 1 while from < @size && byte(from) == 9
          end
          if @size - from == LineState.length(state) && hash_between(from, @size) == LineState.hash_of(state)
            emit(from, @size, Groups::DELIMITER)
            return 0
          end
          emit(0, @size, Groups::STRING)
          state
        end

        # The kind of the instruction that starts at pos, which is
        # emitted as a keyword; NONE when the word there is no instruction.
        #: (Integer) -> Integer
        def instruction_at(pos)
          return Keywords::NONE if pos >= @size
          kind = Keywords.kind(@text, pos, blank_end(pos))
          emit(pos, blank_end(pos), Groups::KEYWORD) if kind != Keywords::NONE
          kind
        end

        # Scans from pos to the end of the line; after is true in a FROM,
        # whose AS is a keyword.
        #: (Integer, bool) -> void
        def scan(pos, after)
          i = pos
          while i < @size
            b = byte(i)
            if b == 34
              i = double_quoted(i)
            elsif b == 39
              i = single_quoted(i)
            elsif b == 36
              stop = variable_end(i)
              if stop > i
                emit(i, stop, Groups::IDENTIFIER)
                i = stop
              else
                i += 1
              end
            elsif b == 92
              if continuation_at?(i)
                emit(i, i + 1, Groups::SPECIAL_CHAR)
                @continued = true
                return
              end
              stop = escape_end(i)
              emit(i, stop, Groups::SPECIAL_CHAR)
              i = stop
            elsif b == 60 && @capable && @length == 0 && byte(i + 1) == 60 && (i == 0 || blank?(byte(i - 1)))
              stop = opener_end(i)
              if stop > i
                emit(i, stop, Groups::DELIMITER)
                i = stop
              else
                i += byte(i + 2) == 60 ? 3 : 2
              end
            elsif after && (b == 65 || b == 97) && as_at?(i)
              emit(i, i + 2, Groups::KEYWORD)
              i += 2
            else
              i += 1
            end
          end
        end

        # Emits the double-quoted string that starts at pos, its escapes and
        # variables apart, and returns the position after it: its closing
        # quote, or the end of the line when it is not closed.
        #: (Integer) -> Integer
        def double_quoted(pos)
          seg = pos
          i = pos + 1
          while i < @size
            b = byte(i)
            if b == 34
              emit(seg, i + 1, Groups::STRING)
              return i + 1
            elsif b == 92
              emit(seg, i, Groups::STRING)
              if continuation_at?(i)
                emit(i, i + 1, Groups::SPECIAL_CHAR)
                @continued = true
                return @size
              end
              stop = escape_end(i)
              emit(i, stop, Groups::SPECIAL_CHAR)
              seg = stop
              i = stop
            elsif b == 36
              stop = variable_end(i)
              if stop > i
                emit(seg, i, Groups::STRING)
                emit(i, stop, Groups::IDENTIFIER)
                seg = stop
                i = stop
              else
                i += 1
              end
            else
              i += 1
            end
          end
          emit(seg, @size, Groups::STRING)
          @size
        end

        # Emits the single-quoted string that starts at pos and returns the
        # position after it.
        #: (Integer) -> Integer
        def single_quoted(pos)
          i = pos + 1
          i += 1 while i < @size && byte(i) != 39 && !continuation_at?(i)
          if i < @size && byte(i) == 92
            emit(pos, i, Groups::STRING)
            emit(i, i + 1, Groups::SPECIAL_CHAR)
            @continued = true
            return @size
          end
          stop = i < @size ? i + 1 : @size
          emit(pos, stop, Groups::STRING)
          stop
        end

        # The end of the here-document opener that starts at the << at pos,
        # <<WORD, <<-WORD, or the word in quotes, with a blank or the end of
        # the line after it, whose word is kept as the state's; pos itself
        # when no opener is there.
        #: (Integer) -> Integer
        def opener_end(pos)
          i = pos + 2
          dash = byte(i) == 45
          i += 1 if dash
          quote = byte(i)
          quote = 0 unless quote == 34 || quote == 39
          i += 1 if quote != 0
          from = i
          i += 1 while i < @size && name_byte?(byte(i))
          length = i - from
          return pos if length == 0 || length > LineState::MAX_LENGTH
          if quote != 0
            return pos unless byte(i) == quote
            i += 1
          end
          return pos unless i >= @size || blank?(byte(i))
          @dash = dash
          @length = length
          @hash = hash_between(from, from + length)
          i
        end

        # The hash of the bytes from from up to to.
        #: (Integer, Integer) -> Integer
        def hash_between(from, to)
          hash = LineState::BASIS
          i = from
          while i < to
            hash = LineState.fold(hash, byte(i))
            i += 1
          end
          hash
        end

        # Whether the backslash at pos ends the line, blanks only after it.
        #: (Integer) -> bool
        def continuation_at?(pos)
          return false unless byte(pos) == 92
          i = pos + 1
          while i < @size
            return false unless blank?(byte(i))
            i += 1
          end
          true
        end

        # The end of the variable that starts at the $ at pos: a ${...} to
        # its brace or the end of the line, or a name of letters, digits,
        # and underscores; pos itself when no variable follows.
        #: (Integer) -> Integer
        def variable_end(pos)
          b = byte(pos + 1)
          if b == 123
            i = pos + 2
            i += 1 while i < @size && byte(i) != 125
            return i < @size ? i + 1 : @size
          end
          return pos unless name_start?(b)
          i = pos + 2
          i += 1 while i < @size && name_byte?(byte(i))
          i
        end

        # The end of the escape that starts at the backslash at pos: the
        # backslash and the character after it, all its bytes.
        #: (Integer) -> Integer
        def escape_end(pos)
          i = pos + 2
          return @size if i >= @size
          i += 1 while i < @size && byte(i) >= 0x80 && byte(i) < 0xC0
          i
        end

        # Whether an AS word, in any case, is at pos: after a blank and
        # before a blank or the end of the line.
        #: (Integer) -> bool
        def as_at?(pos)
          return false if pos == 0 || !blank?(byte(pos - 1))
          return false unless (byte(pos + 1) & 0xDF) == 83
          pos + 2 >= @size || blank?(byte(pos + 2))
        end

        # ------------------------------------------------------------ bytes

        #: (Integer) -> Integer
        def byte(i)
          i < @size ? @text.getbyte(i).to_i : 0
        end

        #: (Integer) -> bool
        def blank?(b)
          b == 32 || b == 9 || b == 13
        end

        #: (Integer) -> bool
        def name_start?(b)
          (b >= 97 && b <= 122) || (b >= 65 && b <= 90) || b == 95
        end

        #: (Integer) -> bool
        def name_byte?(b)
          name_start?(b) || (b >= 48 && b <= 57)
        end

        # The first position at or after pos that is not a blank.
        #: (Integer) -> Integer
        def skip_blanks(pos)
          i = pos
          i += 1 while i < @size && blank?(byte(i))
          i
        end

        # The end of the run of non-blank bytes that starts at pos.
        #: (Integer) -> Integer
        def blank_end(pos)
          i = pos
          i += 1 while i < @size && !blank?(byte(i))
          i
        end

        # ---------------------------------------------------------- columns

        # Fills the byte to code point map for a line with non-ASCII bytes.
        #: () -> void
        def prepare_columns
          text = @text
          size = @size
          i = 0
          while i < size
            break if text.getbyte(i).to_i >= 0x80
            i += 1
          end
          @ascii = i == size
          return if @ascii
          map = @map
          map.clear
          col = -1
          i = 0
          while i < size
            b = text.getbyte(i).to_i
            col += 1 unless b >= 0x80 && b < 0xC0
            map << col
            i += 1
          end
          map << col + 1
          nil
        end

        # Appends a token for the bytes [from, to) in a group, joined to the
        # token before when it is the same group and adjacent.
        #: (Integer, Integer, Integer) -> void
        def emit(from, to, group)
          return if to <= from
          id = @ids[group]
          return if id < 0
          start = from
          length = to - from
          unless @ascii
            start = @map[from]
            length = @map[to] - start
          end
          return if length <= 0
          out = @out
          last = out.length
          if last >= 3 && out[last - 1] == id && out[last - 3] + out[last - 2] == start
            out[last - 2] = out[last - 2] + length
            return
          end
          out << start
          out << length
          out << id
          nil
        end
      end
    end
  end
end
