require_relative "display_width"
require_relative "utf8"

module Carat
  module Domain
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
  end
end
