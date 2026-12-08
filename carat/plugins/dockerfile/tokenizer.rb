require_relative "groups"
require_relative "keywords"

module Carat
  module Plugins
    module Dockerfile
      # Tokenizes one line of a Dockerfile and returns the state at its end.
      # It scans bytes and appends tokens as (start, length, id) triples in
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

        #: () -> void
        def initialize
          @ids = Array.new(Groups::NAMES.length, -1)
          @text = ""
          @size = 0
          @out = []
          @ascii = true
          @map = Array.new(0, 0)
        end

        # Tokenizes text from state into tokens and returns the end state.
        #: (String, Integer, Array[Integer]) -> Integer
        def call(text, state, tokens)
          @text = text
          @size = text.bytesize
          @out = tokens
          prepare_columns
          line
          0
        end

        private

        # The tokens of the line: a comment whole, or an instruction and the
        # rest of the line.
        #: () -> void
        def line
          pos = skip_blanks(0)
          return if pos >= @size
          if byte(pos) == 35
            emit(pos, @size, Groups::COMMENT)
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
          scan(pos, kind == Keywords::FROM)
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
              stop = escape_end(i)
              emit(i, stop, Groups::SPECIAL_CHAR)
              i = stop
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
          i += 1 while i < @size && byte(i) != 39
          i = @size if i >= @size
          stop = i < @size ? i + 1 : @size
          emit(pos, stop, Groups::STRING)
          stop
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
        end
      end
    end
  end
end
