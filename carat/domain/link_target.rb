require_relative "utf8"

module Carat
  module Domain
    # The target of a link of a reading page, read from the text between
    # the parentheses of [text](target), and the rules that follow it: the
    # file part and the anchor part, whether it is external, and the
    # GitHub-style slug of a heading's text an anchor names. A link target
    # is untrusted file text; its escape sequences and controls are gone
    # before it gets here (ControlText), and a bidirectional control is
    # shown as a marker, so what the status bar shows is what is followed.
    module LinkTarget
      # The target of the raw text between a link's parentheses: inside
      # angle brackets when it starts with one, else up to the first space
      # or tab, a title after it dropped, each bidirectional control
      # shown as a marker. An angle-bracket target ends at the first ">"
      # no backslash escapes.
      #: (String) -> String
      def self.of(raw)
        text = raw.strip
        if text.start_with?("<")
          text = angled(text)
        else
          stop = 0
          stop += 1 while stop < text.bytesize && text.getbyte(stop).to_i != 0x20 && text.getbyte(stop).to_i != 0x09
          text = text.byteslice(0, stop).to_s
        end
        marked(text)
      end

      # The text of an angle-bracket target, which starts with "<": up to
      # the first ">" no backslash escapes (the one close passes), an
      # escaped ">" written as ">", any other escape kept as written.
      #: (String) -> String
      def self.angled(text)
        len = text.bytesize
        out = +""
        i = 1
        while i < len
          b = text.getbyte(i).to_i
          break if b == 0x3E
          if b == 0x5C && i + 1 < len
            out << (text.getbyte(i + 1).to_i == 0x3E ? ">" : text.byteslice(i, 2).to_s)
            i += 2
          else
            out << text.byteslice(i, 1).to_s
            i += 1
          end
        end
        out
      end

      # The byte index of the parenthesis that ends a target which starts
      # at from, just after the "(" of [text](target); -1 for none. An
      # angle-bracket form is passed whole, so a ")" inside it is part of
      # the target; after it parentheses are counted, so a balanced pair
      # stays in the target, and a backslash skips the byte it escapes. A
      # target whose parentheses never balance ends at the first ")",
      # searched from the next boundary when from is inside a character.
      #: (String, Integer) -> Integer
      def self.close(text, from)
        len = text.bytesize
        i = from
        i += 1 while i < len && (text.getbyte(i).to_i == 0x20 || text.getbyte(i).to_i == 0x09)
        if i < len && text.getbyte(i).to_i == 0x3C
          i += 1
          while i < len && text.getbyte(i).to_i != 0x3E
            i += 1 if text.getbyte(i).to_i == 0x5C
            i += 1
          end
          i += 1
        end
        depth = 0
        while i < len
          b = text.getbyte(i).to_i
          if b == 0x5C
            i += 1
          elsif b == 0x28
            depth += 1
          elsif b == 0x29
            return i if depth == 0
            depth -= 1
          end
          i += 1
        end
        first = text.byteindex(")", Utf8.boundary(text, from))
        first.nil? ? -1 : first.to_i
      end

      # The text with each bidirectional control written as <U+XXXX>.
      #: (String) -> String
      def self.marked(text)
        len = text.bytesize
        out = +""
        i = 0
        while i < len
          size = Utf8.size_at(text, i, len)
          code = size > 1 ? Utf8.code_at(text, i, size) : 0
          if bidi?(code)
            out << "<U+" << hex(code) << ">"
          else
            out << text.byteslice(i, size).to_s
          end
          i += size
        end
        out
      end

      # The code point as four or more uppercase hexadecimal digits.
      #: (Integer) -> String
      def self.hex(code)
        digits = "0123456789ABCDEF"
        out = +""
        n = code
        while n > 0
          out = digits[n % 16].to_s + out
          n /= 16
        end
        out.rjust(4, "0")
      end

      # Whether a code point is a bidirectional control: U+061C, U+200E
      # and U+200F, U+202A to U+202E, and U+2066 to U+2069.
      #: (Integer) -> bool
      def self.bidi?(code)
        code == 0x061C || code == 0x200E || code == 0x200F || (code >= 0x202A && code <= 0x202E) || (code >= 0x2066 && code <= 0x2069)
      end

      # Whether the target names another place by a scheme: letters,
      # digits, "+", "-", or "." starting with a letter and ending in ":"
      # before any "/".
      #: (String) -> bool
      def self.external?(target)
        len = target.bytesize
        return false if len == 0 || !letter?(target.getbyte(0).to_i)
        i = 1
        while i < len
          b = target.getbyte(i).to_i
          return true if b == 0x3A
          return false unless letter?(b) || (b >= 0x30 && b <= 0x39) || b == 0x2B || b == 0x2D || b == 0x2E
          i += 1
        end
        false
      end

      # The part before the first "#".
      #: (String) -> String
      def self.path(target)
        hash = target.byteindex("#")
        hash.nil? ? target : target.byteslice(0, hash).to_s
      end

      # The part after the first "#", "" for none.
      #: (String) -> String
      def self.anchor(target)
        hash = target.byteindex("#")
        hash.nil? ? "" : target.byteslice(hash + 1, target.bytesize - hash - 1).to_s
      end

      # The slug of a heading's text, as GitHub makes it: ASCII letters
      # lowercased, digits, hyphens, underscores, and bytes outside ASCII
      # kept, a space a hyphen, every other character dropped.
      #: (String) -> String
      def self.slug(text)
        out = +""
        i = 0
        while i < text.bytesize
          b = text.getbyte(i).to_i
          if b >= 0x41 && b <= 0x5A
            out << (b + 32).chr
          elsif b >= 0x80 || b == 0x2D || b == 0x5F || (b >= 0x30 && b <= 0x39) || (b >= 0x61 && b <= 0x7A)
            out << text.byteslice(i, 1).to_s
          elsif b == 0x20
            out << "-"
          end
          i += 1
        end
        out
      end

      # Whether the byte is an ASCII letter.
      #: (Integer) -> bool
      def self.letter?(b)
        (b >= 0x41 && b <= 0x5A) || (b >= 0x61 && b <= 0x7A)
      end
    end
  end
end
