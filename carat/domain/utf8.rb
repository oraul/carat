module Carat
  module Domain
    # Decodes UTF-8 one character at a time by walking a string's bytes, so
    # a loop over a line's characters slices no one-character strings,
    # which Spinel resolves from the start of the line, and allocates
    # nothing. A character is a well-formed sequence of one to four bytes;
    # any other byte is a character of its own that decodes to U+FFFD, the
    # way String#length counts it.
    module Utf8
      REPLACEMENT = 0xFFFD

      # The text in lower case: a valid string over the whole alphabet, one
      # with an illegal byte over its ASCII letters alone, since Spinel's
      # downcase raises ArgumentError on it as CRuby's does.
      #: (String) -> String
      def self.lower(text)
        text.valid_encoding? ? text.downcase : text.tr("A-Z", "a-z")
      end

      # The number of bytes of the character at byte i of text, whose
      # length in bytes is bytesize: the length of a well-formed sequence
      # per RFC 3629, 1 for a byte that does not start one. The second
      # byte's range depends on the lead byte, so no overlong form, no
      # surrogate (U+D800 to U+DFFF), and nothing above U+10FFFF is a
      # character; each of their bytes is one, as String#length counts.
      #: (String, Integer, Integer) -> Integer
      def self.size_at(text, i, bytesize)
        b = text.getbyte(i).to_i
        return 1 if b < 0x80
        n = 0
        low = 0x80
        high = 0xBF
        if b >= 0xF0
          n = 4 if b <= 0xF4
          low = 0x90 if b == 0xF0
          high = 0x8F if b == 0xF4
        elsif b >= 0xE0
          n = 3
          low = 0xA0 if b == 0xE0
          high = 0x9F if b == 0xED
        elsif b >= 0xC2
          n = 2
        end
        return 1 if n == 0 || i + n > bytesize
        second = text.getbyte(i + 1).to_i
        return 1 if second < low || second > high
        k = 2
        while k < n
          return 1 if (text.getbyte(i + k).to_i & 0xC0) != 0x80
          k += 1
        end
        n
      end

      # The first byte at or after i of text that String#byteindex takes as
      # an offset: past the continuation bytes (0x80 to 0xBF) at i, which
      # it refuses with an IndexError as inside a character since Spinel
      # 84aa303b1, as CRuby does, even in text that is not UTF-8. A search
      # for an ASCII needle from there finds what it would from i, since
      # no continuation byte is ASCII.
      #: (String, Integer) -> Integer
      def self.boundary(text, i)
        size = text.bytesize
        at = i
        at += 1 while at < size && (text.getbyte(at).to_i & 0xC0) == 0x80
        at
      end

      # Whether code is a Unicode scalar value: 0 to U+10FFFF outside the
      # surrogates, the only codes that have a UTF-8 form.
      #: (Integer) -> bool
      def self.scalar?(code)
        return false if code < 0 || code > 0x10FFFF
        code < 0xD800 || code > 0xDFFF
      end

      # The code point of the character of size bytes at byte i of text,
      # U+FFFD for a byte that starts no well-formed sequence.
      #: (String, Integer, Integer) -> Integer
      def self.code_at(text, i, size)
        b = text.getbyte(i).to_i
        if size == 1
          return b < 0x80 ? b : REPLACEMENT
        end
        if size == 2
          return ((b & 0x1F) << 6) | (text.getbyte(i + 1).to_i & 0x3F)
        end
        if size == 3
          return ((b & 0x0F) << 12) | ((text.getbyte(i + 1).to_i & 0x3F) << 6) | (text.getbyte(i + 2).to_i & 0x3F)
        end
        ((b & 0x07) << 18) | ((text.getbyte(i + 1).to_i & 0x3F) << 12) | ((text.getbyte(i + 2).to_i & 0x3F) << 6) | (text.getbyte(i + 3).to_i & 0x3F)
      end

      # The code point of the first character of ch, decoded as the screen
      # decodes it: U+FFFD for a byte outside a well-formed sequence, where
      # String#ord would answer the byte.
      #: (String) -> Integer
      def self.code_of(ch)
        code_at(ch, 0, size_at(ch, 0, ch.bytesize))
      end

      # The code points of text, exactly text.length of them.
      #: (String) -> Array[Integer]
      def self.codes(text)
        n = text.length
        out = Array.new(n, REPLACEMENT)
        bytes = text.bytesize
        i = 0
        k = 0
        while k < n && i < bytes
          code = text.getbyte(i).to_i
          if code < 0x80
            i += 1
          else
            size = size_at(text, i, bytes)
            code = code_at(text, i, size)
            i += size
          end
          out[k] = code
          k += 1
        end
        out
      end

      # The UTF-16 code units of text, which language server positions
      # count: two for a four-byte character, outside the basic plane, and
      # one for any other character, a byte that starts no well-formed
      # sequence included, as it decodes to U+FFFD.
      #: (String) -> Integer
      def self.utf16_length(text)
        bytes = text.bytesize
        count = 0
        i = 0
        while i < bytes
          size = text.getbyte(i).to_i < 0x80 ? 1 : size_at(text, i, bytes)
          count += size == 4 ? 2 : 1
          i += size
        end
        count
      end

      # The byte offset of the character that starts at the UTF-16 code
      # unit offset units of text, -1 when units is negative, past the text,
      # or inside a four-byte character; a byte that starts no well-formed
      # sequence is one unit, as utf16_length counts it.
      #: (String, Integer) -> Integer
      def self.offset_of_units(text, units)
        return -1 if units < 0
        bytes = text.bytesize
        count = 0
        i = 0
        while i < bytes
          return i if count == units
          return -1 if count > units
          size = text.getbyte(i).to_i < 0x80 ? 1 : size_at(text, i, bytes)
          count += size == 4 ? 2 : 1
          i += size
        end
        count == units ? i : -1
      end

      # The code point column of the character holding the UTF-16 code unit
      # offset units of text (two units for a four-byte character), the
      # last character's for one past the text, 0 on an empty text.
      #: (String, Integer) -> Integer
      def self.column_of_units(text, units)
        bytes = text.bytesize
        count = 0
        column = -1
        i = 0
        while i < bytes
          size = text.getbyte(i).to_i < 0x80 ? 1 : size_at(text, i, bytes)
          count += size == 4 ? 2 : 1
          column += 1
          return column if units < count
          i += size
        end
        column < 0 ? 0 : column
      end

      # Whether the byte at index of text is inside a character, a UTF-8
      # continuation byte (0x80 to 0xBF).
      #: (String, Integer) -> bool
      def self.continuation?(text, index)
        index >= 0 && index < text.bytesize && (text.getbyte(index).to_i & 0xC0) == 0x80
      end

      # The text cut to at most limit bytes without splitting a character:
      # the cut backs past the continuation bytes at the limit, at most
      # three, the most a character holds after its lead byte, so a cut
      # of valid text stays valid and a cut of other bytes stays near the
      # limit.
      #: (String, Integer) -> String
      def self.cut(text, limit)
        return text if text.bytesize <= limit
        at = limit < 0 ? 0 : limit
        steps = 0
        while steps < 3 && at > 0 && continuation?(text, at)
          at -= 1
          steps += 1
        end
        text.byteslice(0, at).to_s
      end

      # The text without the blanks (NUL, tab to carriage return, space)
      # at either end, read by bytes: String#strip raises ArgumentError on
      # text that is not valid UTF-8, which a command line may hold.
      #: (String) -> String
      def self.trim(text)
        first = 0
        last = text.bytesize
        first += 1 while first < last && blank_byte?(text.getbyte(first).to_i)
        last -= 1 while last > first && blank_byte?(text.getbyte(last - 1).to_i)
        return text if first == 0 && last == text.bytesize
        text.byteslice(first, last - first).to_s
      end

      # Whether a byte is one String#strip takes off.
      #: (Integer) -> bool
      def self.blank_byte?(byte)
        byte == 0 || byte == 32 || (byte >= 9 && byte <= 13)
      end

      # Names boundary, scalar?, trim, and the UTF-16 and cut helpers in
      # every program that requires this file, which already have them
      # public. Spinel drops a method that nothing in the program names,
      # unless it is the last statement of its module, and then warns that
      # its signature is not applied: carat-gen-config calls only size_at
      # (docs/spinel-notes.md).
      public_class_method :boundary, :scalar?, :trim, :offset_of_units, :column_of_units, :continuation?, :cut
    end
  end
end
