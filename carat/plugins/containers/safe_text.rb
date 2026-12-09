require_relative "../../plugin_api"

module Carat
  module Plugins
    module Containers
      # Text a container tool answered, a name, an image, or a state, made safe to show in a
      # panel row: the one sanitizer of the containers plugin's rows,
      # since a container is named as its maker likes.
      module SafeText
        # The text with each control character and each invisible format
        # or separator character shown as a space and each byte that forms
        # no valid UTF-8 sequence as "?", so the terminal gets no escape
        # sequence from a container, a row cannot reorder its text to show
        # another name or line, and a valid character beside an invalid
        # byte stays whole.
        #: (String) -> String
        def self.of(text)
          return text if plain?(text)
          out = +""
          n = text.bytesize
          i = 0
          while i < n
            b = text.getbyte(i).to_i
            size = utf8_size(b)
            if size == 1
              out << (b < 0x20 || b == 0x7F ? " " : b.chr)
              i += 1
            elsif size > 1 && i + size <= n && text.byteslice(i, size).to_s.valid_encoding?
              ch = text.byteslice(i, size).to_s
              code = ch.ord
              out << (code < 0xA0 || format_control?(code) ? " " : ch)
              i += size
            else
              out << "?"
              i += 1
            end
          end
          out
        end

        # The terminal cells of the text SafeText.of made: the sum of its
        # characters' cells. A plugin cannot reach the editor's own width
        # table, so this one holds its ranges (Domain::DisplayWidth): wide
        # CJK, Hangul, fullwidth, and the common emoji blocks, and none for
        # a combining mark.
        #: (String) -> Integer
        def self.cells(text)
          return text.length if text.bytesize == text.length
          total = 0
          i = 0
          while i < text.length
            total += char_cells(text[i, 1].to_s.ord)
            i += 1
          end
          total
        end

        # The text cut to at most the cells with an ellipsis of one cell
        # where it was cut, a wide character never split; the text itself
        # when it fits.
        #: (String, Integer) -> String
        def self.cut(text, cells)
          return text if cells(text) <= cells
          kept = 0
          used = 0
          while kept < text.length
            width = char_cells(text[kept, 1].to_s.ord)
            break if used + width > cells - 1
            used += width
            kept += 1
          end
          text[0, kept].to_s + "…"
        end

        # The cells one code point takes: 2 in the wide ranges, 0 for a
        # combining mark, 1 otherwise.
        #: (Integer) -> Integer
        def self.char_cells(code)
          return 0 if code >= 0x0300 && code <= 0x036F
          return 2 if code >= 0x1100 && code <= 0x115F
          return 2 if code >= 0x2E80 && code <= 0xA4CF && code != 0x303F
          return 2 if code >= 0xAC00 && code <= 0xD7A3
          return 2 if code >= 0xF900 && code <= 0xFAFF
          return 2 if code >= 0xFE30 && code <= 0xFE4F
          return 2 if code >= 0xFF00 && code <= 0xFF60
          return 2 if code >= 0xFFE0 && code <= 0xFFE6
          return 2 if code >= 0x1F300 && code <= 0x1F64F
          return 2 if code >= 0x1F900 && code <= 0x1F9FF
          return 2 if code >= 0x20000 && code <= 0x3FFFD
          1
        end

        # Whether the text holds only printable ASCII, which of keeps as it
        # is, so a plain text costs no copy.
        #: (String) -> bool
        def self.plain?(text)
          i = 0
          while i < text.bytesize
            b = text.getbyte(i).to_i
            return false if b < 0x20 || b > 0x7E
            i += 1
          end
          true
        end

        # The length of the UTF-8 sequence a lead byte starts, 0 for a byte
        # that starts none.
        #: (Integer) -> Integer
        def self.utf8_size(b)
          return 1 if b < 0x80
          return 2 if b >= 0xC2 && b <= 0xDF
          return 3 if b >= 0xE0 && b <= 0xEF
          return 4 if b >= 0xF0 && b <= 0xF4
          0
        end

        # Whether the code point is an invisible format or separator
        # character: a bidirectional embedding, override, isolate, or mark
        # (U+061C, U+200E, U+200F, U+202A to U+202E, U+2066 to U+2069), a
        # zero-width character (U+200B to U+200D, U+FEFF), the line or
        # paragraph separator (U+2028, U+2029), the soft hyphen (U+00AD),
        # the prepended concatenation marks (U+0600 to U+0605, U+06DD,
        # U+070F, U+08E2), the Mongolian vowel separator (U+180E), the word
        # joiner and the invisible operators (U+2060 to U+206F), the
        # interlinear annotation marks (U+FFF9 to U+FFFB), the musical
        # format controls (U+1D173 to U+1D17A), or a tag character (U+E0000
        # to U+E007F).
        #: (Integer) -> bool
        def self.format_control?(code)
          return true if code == 0x00AD || code == 0x061C || code == 0xFEFF || code == 0x06DD || code == 0x070F || code == 0x08E2 || code == 0x180E
          return true if (code >= 0x0600 && code <= 0x0605) || (code >= 0x200B && code <= 0x200F) || (code >= 0x2028 && code <= 0x202E)
          return true if (code >= 0x2060 && code <= 0x206F) || (code >= 0xFFF9 && code <= 0xFFFB)
          (code >= 0x1D173 && code <= 0x1D17A) || (code >= 0xE0000 && code <= 0xE007F)
        end
      end
    end
  end
end
