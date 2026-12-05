module Carat
  module Domain
    # The start screen's gem as a small table of tone letters, two pixels
    # to a cell, one above the other, so a cell is the upper half block
    # when only its upper pixel shows, the lower half block when only its
    # lower one does, the full block when both show in one tone, and the
    # upper half block in two colors (the upper pixel's tone as the
    # foreground, the lower pixel's as the background) when the tones
    # differ. The letters: b the table; a and c the crown's left and right
    # facets; d and e the pavilion's left and right facets; f its centre.
    # A letter shows from its stage on (the table at 1, the crown's facets
    # at 2, the pavilion at 3), the reveal of the start screen. A tone is
    # 1 Function, 2 Operator, or 3 Keyword, 0 for none; a pair of tones is
    # the upper one times 4 plus the lower.
    module StartGem
      WIDTH = 17
      HEIGHT = 14
      CELL_ROWS = 7
      NO_LETTER = 46
      UPPER_BLOCK = 0x2580
      LOWER_BLOCK = 0x2584
      FULL_BLOCK = 0x2588

      PIXELS = [
        "....bbbbbbbbb....",
        "...abbbbbbbbbc...",
        "..aabbbbbbbbbcc..",
        ".aaabbbbbbbbbccc.",
        "aaaabbbbbbbbbcccc",
        "ddddfffffffffeeee",
        ".dddfffffffffeee.",
        "..ddfffffffffee..",
        "...dfffffffffe...",
        "....fffffffff....",
        ".....fffffff.....",
        "......fffff......",
        ".......fff.......",
        "........f........"
      ]

      # The legend: the letters and, for each, its tone and its stage.
      LETTERS = [97, 98, 99, 100, 101, 102]
      TONES = [1, 2, 3, 3, 1, 2]
      STAGES = [2, 1, 2, 3, 3, 3]

      # The letter of the pixel at (row, col) when stage is reached,
      # NO_LETTER for a pixel with no letter, outside the table, or not yet
      # shown.
      #: (Integer, Integer, Integer) -> Integer
      def self.letter(row, col, stage)
        return NO_LETTER if row < 0 || row >= HEIGHT || col < 0 || col >= WIDTH
        byte = PIXELS[row].getbyte(col).to_i
        stage_of(byte) <= stage ? byte : NO_LETTER
      end

      # The tone of a letter, 0 for a blank or any other byte.
      #: (Integer) -> Integer
      def self.tone(letter)
        i = 0
        while i < LETTERS.length
          return TONES[i] if LETTERS[i] == letter
          i += 1
        end
        0
      end

      # The stage a letter shows from, 4 for a blank or any other byte:
      # never.
      #: (Integer) -> Integer
      def self.stage_of(letter)
        i = 0
        while i < LETTERS.length
          return STAGES[i] if LETTERS[i] == letter
          i += 1
        end
        4
      end

      # The tones of a cell's two pixels at a stage: the upper one times 4
      # plus the lower one; 0 for a cell with neither.
      #: (Integer, Integer, Integer) -> Integer
      def self.pair(cell_row, col, stage)
        tone(letter(cell_row * 2, col, stage)) * 4 + tone(letter(cell_row * 2 + 1, col, stage))
      end

      # The glyph of a cell at a stage: the upper half block when only
      # its upper pixel shows or its two tones differ, the lower half
      # block when only its lower one shows, the full block when both show
      # in one tone, 0 when neither does.
      #: (Integer, Integer, Integer) -> Integer
      def self.code(cell_row, col, stage)
        both = pair(cell_row, col, stage)
        upper = both / 4
        lower = both % 4
        return 0 if upper == 0 && lower == 0
        return LOWER_BLOCK if upper == 0
        return UPPER_BLOCK if lower == 0 || upper != lower
        FULL_BLOCK
      end

      # The cell rows of a stage as text, a space for a blank cell: the
      # gem's shape as the half blocks draw it, with no color.
      #: (Integer) -> Array[String]
      def self.card(stage)
        rows = Array.new(0, "")
        r = 0
        while r < CELL_ROWS
          line = +""
          c = 0
          while c < WIDTH
            line << text_of(code(r, c, stage))
            c += 1
          end
          rows << line
          r += 1
        end
        rows
      end

      # The text of a glyph of code: a space for 0.
      #: (Integer) -> String
      def self.text_of(glyph)
        return "▀" if glyph == UPPER_BLOCK
        return "▄" if glyph == LOWER_BLOCK
        return "█" if glyph == FULL_BLOCK
        " "
      end
    end
  end
end
