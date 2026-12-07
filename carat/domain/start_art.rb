require_relative "frame"
require_relative "highlight"
require_relative "start_gem"

module Carat
  module Domain
    # The start screen's pictures, computed once when the screen starts: six
    # frames of a HEIGHT by WIDTH canvas, a code point and a highlight group
    # per cell (code 0 for a cell left blank), and the wordmark's one row
    # for a window too small for the canvas. The gem is revealed in stages:
    # the point alone in frame 0, the table in 1, the crown in 2, the
    # pavilion in 3, the sparkle in 4, and the wordmark, the version, and
    # the key hints in two columns in 5. At 24 bits and 256 colors the gem
    # is drawn from StartGem in half blocks, two pixels to a cell, a cell
    # where the crown meets the pavilion in two colors (the StartGemLeft
    # and StartGemRight groups), its sparkle in StartSparkle, the accent;
    # at 16 colors it keeps the triangles of
    # GEM, whose letters name an edge or a facet; a plain picture, for
    # NO_COLOR, draws ASCII glyphs in the Normal group. Every glyph takes
    # one cell. A Data value.
    class StartArt < Data.define(:codes, :hls, :mark_codes, :mark_hls)
      # @rbs @codes: Array[Integer]
      # @rbs @hls: Array[Integer]
      # @rbs @mark_codes: Array[Integer]
      # @rbs @mark_hls: Array[Integer]

      FRAMES = 6
      LAST = 5
      HEIGHT = 16
      WIDTH = 40

      # The gem of the 16-color and the plain picture, its top row on
      # canvas row GEM_TOP and its left column on canvas column GEM_LEFT
      # (the half-block gem shares both): / and \ are the crown's edges, L and R the
      # pavilion's, V the culet; a, b, and c are the crown's left facet,
      # table, and right facet, d, f, and e the pavilion's left, centre,
      # and right facets.
      GEM = [
        "    /bbbbbbb\\    ",
        "  /aaabbbbbccc\\  ",
        "/aaaaaabbbcccccc\\",
        "LddddddfffeeeeeeR",
        "  LddddfffeeeeR  ",
        "    LddfffeeR    ",
        "      LfffR      ",
        "        V        "
      ]
      GEM_TOP = 1
      GEM_LEFT = 11

      # The legend's bytes, and per entry the Unicode glyph, the ASCII
      # glyph, the group, and the frame it appears in.
      LEGEND = [47, 92, 76, 82, 86, 97, 98, 99, 100, 101, 102]
      GLYPHS = [0x25E2, 0x25E3, 0x25E5, 0x25E4, 0x25BC, 0x2588, 0x2588, 0x2588, 0x2588, 0x2588, 0x2588]
      PLAIN_GLYPHS = [47, 92, 92, 47, 118, 58, 61, 58, 46, 46, 124]
      GROUPS = [
        Highlight::FUNCTION, Highlight::KEYWORD, Highlight::KEYWORD, Highlight::FUNCTION, Highlight::OPERATOR,
        Highlight::FUNCTION, Highlight::OPERATOR, Highlight::KEYWORD, Highlight::KEYWORD, Highlight::FUNCTION, Highlight::OPERATOR
      ]
      STAGES = [2, 2, 3, 3, 3, 2, 1, 2, 3, 3, 3]

      POINT_ROW = 4
      POINT_COL = 19
      POINT = 0x2022
      SPARKLE_ROW = 0
      SPARKLE_COL = 24
      SPARKLE = 0x2727
      SPARKLE_FRAME = 4
      WORDMARK = "c a r a t"
      WORDMARK_ROW = 10
      VERSION_ROW = 11
      HINT_ROW = 13
      # Cells between a key and its words, and between the two columns.
      HINT_PAD = 2
      HINT_GAP = 3
      # The key hints, four to a row: the key and its words of the left
      # column, then the key and its words of the right one.
      HINTS = ["i", "insert text", "␣p", "commands", ":e", "open a file", "␣e", "explorer", ":q", "quit", "␣bb", "buffers"]
      # The tone of a StartGem letter's pixel, by tone, as a group: none,
      # Function, Operator, Keyword.
      TONE_GROUPS = [Highlight::NORMAL, Highlight::FUNCTION, Highlight::OPERATOR, Highlight::KEYWORD]
      ASCII_POINT = 46
      ASCII_SPARKLE = 42

      # The six frames and the wordmark: in ASCII and Normal when plain,
      # with the triangles of GEM when basic (16 colors), else in half
      # blocks; version is drawn dim under the wordmark.
      #: (bool, bool, String) -> StartArt
      def self.from_depth(plain, basic, version)
        size = HEIGHT * WIDTH
        codes = Array.new(FRAMES * size, 0)
        hls = Array.new(FRAMES * size, Highlight::NORMAL)
        StartArt.place(codes, hls, POINT_ROW * WIDTH + POINT_COL, plain ? ASCII_POINT : POINT, plain ? Highlight::NORMAL : Highlight::TYPE)
        frame = 1
        while frame < FRAMES
          base = frame * size
          if plain || basic
            StartArt.draw_gem(codes, hls, base, frame, plain)
          else
            StartArt.draw_halves(codes, hls, base, frame)
          end
          if frame >= SPARKLE_FRAME
            StartArt.place(codes, hls, base + SPARKLE_ROW * WIDTH + SPARKLE_COL, plain ? ASCII_SPARKLE : SPARKLE, plain ? Highlight::NORMAL : Highlight::START_SPARKLE)
          end
          frame += 1
        end
        base = LAST * size
        StartArt.write(codes, hls, base + WORDMARK_ROW * WIDTH + (WIDTH - WORDMARK.length) / 2, WORDMARK, plain ? Highlight::NORMAL : Highlight::TITLE)
        shown = "v#{version}"
        StartArt.write(codes, hls, base + VERSION_ROW * WIDTH + (WIDTH - shown.length) / 2, shown, plain ? Highlight::NORMAL : Highlight::MESSAGE_DIM)
        # The key columns sit at the widest key plus HINT_PAD, and the
        # block is centred in the canvas by floor.
        left_keys = StartArt.widest(0, plain)
        left_words = StartArt.widest(1, plain)
        right_keys = StartArt.widest(2, plain)
        right_words = StartArt.widest(3, plain)
        block = left_keys + HINT_PAD + left_words + HINT_GAP + right_keys + HINT_PAD + right_words
        left = (WIDTH - block) / 2
        right = left + left_keys + HINT_PAD + left_words + HINT_GAP
        i = 0
        while i + 3 < HINTS.length
          start = base + (HINT_ROW + i / 4) * WIDTH
          StartArt.write(codes, hls, start + left, HINTS[i], plain ? Highlight::NORMAL : Highlight::SPECIAL)
          StartArt.write(codes, hls, start + left + left_keys + HINT_PAD, HINTS[i + 1], plain ? Highlight::NORMAL : Highlight::COMMENT)
          StartArt.write(codes, hls, start + right, StartArt.hint_key(HINTS[i + 2], plain), plain ? Highlight::NORMAL : Highlight::SPECIAL)
          StartArt.write(codes, hls, start + right + right_keys + HINT_PAD, HINTS[i + 3], plain ? Highlight::NORMAL : Highlight::COMMENT)
          i += 4
        end
        mark_codes = Array.new(WORDMARK.length, 0)
        mark_hls = Array.new(WORDMARK.length, Highlight::NORMAL)
        StartArt.write(mark_codes, mark_hls, 0, WORDMARK, plain ? Highlight::NORMAL : Highlight::TITLE)
        StartArt.new(codes: codes, hls: hls, mark_codes: mark_codes, mark_hls: mark_hls)
      end

      # A hint's key as drawn: `␣` for the leader, which a plain picture
      # spells SPC so it stays ASCII.
      #: (String, bool) -> String
      def self.hint_key(key, plain)
        return key unless plain && key.start_with?("␣")
        "SPC #{key[1, key.length - 1]}"
      end

      # The widest text of one column of the hints, 0 to 3 being the left
      # keys, the left words, the right keys, and the right words, as drawn.
      #: (Integer, bool) -> Integer
      def self.widest(column, plain)
        most = 0
        i = column
        while i < HINTS.length
          text = column == 2 ? StartArt.hint_key(HINTS[i], plain) : HINTS[i]
          most = text.length if text.length > most
          i += 4
        end
        most
      end

      # A picture with no cells, the start screen's before it starts.
      #: () -> StartArt
      def self.none
        StartArt.new(codes: [], hls: [], mark_codes: [], mark_hls: [])
      end

      # The gem's cells revealed by frame, written into the frame's part
      # of the canvas from base.
      #: (Array[Integer], Array[Integer], Integer, Integer, bool) -> void
      def self.draw_gem(codes, hls, base, frame, plain)
        r = 0
        while r < GEM.length
          line = GEM[r]
          c = 0
          while c < line.bytesize
            entry = StartArt.entry_of(line.getbyte(c).to_i)
            if entry >= 0 && STAGES[entry] <= frame
              index = base + (GEM_TOP + r) * WIDTH + GEM_LEFT + c
              StartArt.place(codes, hls, index, plain ? PLAIN_GLYPHS[entry] : GLYPHS[entry], plain ? Highlight::NORMAL : GROUPS[entry])
            end
            c += 1
          end
          r += 1
        end
      end

      # The gem in half blocks, the cells its stage (the frame, at most the
      # pavilion's 3) shows, written into the frame's part of the canvas
      # from base: a cell of one tone in that tone's group, a cell of two in
      # StartGemLeft (Function over Keyword) or StartGemRight (Keyword over
      # Function), any other pair in the upper pixel's tone.
      #: (Array[Integer], Array[Integer], Integer, Integer) -> void
      def self.draw_halves(codes, hls, base, frame)
        stage = frame > 3 ? 3 : frame
        r = 0
        while r < StartGem::CELL_ROWS
          c = 0
          while c < StartGem::WIDTH
            glyph = StartGem.code(r, c, stage)
            if glyph != 0
              both = StartGem.pair(r, c, stage)
              StartArt.place(codes, hls, base + (GEM_TOP + r) * WIDTH + GEM_LEFT + c, glyph, StartArt.half_group(both / 4, both % 4))
            end
            c += 1
          end
          r += 1
        end
      end

      # The group of a cell whose upper pixel has the tone upper and its
      # lower pixel the tone lower (1 Function, 2 Operator, 3 Keyword, 0
      # none).
      #: (Integer, Integer) -> Integer
      def self.half_group(upper, lower)
        return Highlight::START_GEM_LEFT if upper == 1 && lower == 3
        return Highlight::START_GEM_RIGHT if upper == 3 && lower == 1
        TONE_GROUPS[upper == 0 ? lower : upper]
      end

      # The index of a legend byte, -1 for a byte not in the legend.
      #: (Integer) -> Integer
      def self.entry_of(byte)
        i = 0
        while i < LEGEND.length
          return i if LEGEND[i] == byte
          i += 1
        end
        -1
      end

      # Text from index, one cell a character, its spaces in the text's
      # group too, so a run of text is written in one group.
      #: (Array[Integer], Array[Integer], Integer, String, Integer) -> void
      def self.write(codes, hls, index, text, hl)
        i = 0
        text.each_char do |ch|
          StartArt.place(codes, hls, index + i, ch.ord, hl)
          i += 1
        end
      end

      #: (Array[Integer], Array[Integer], Integer, Integer, Integer) -> void
      def self.place(codes, hls, index, code, hl)
        codes[index] = code
        hls[index] = hl
      end

      # Blanks the rectangle and draws frame step centred in it, or the
      # wordmark alone on its middle row when the canvas does not fit,
      # cut at the rectangle's right edge.
      #: (Frame, Integer, Integer, Integer, Integer, Integer) -> void
      def paint(frame, step, top, left, height, width)
        r = 0
        while r < height
          frame.blank(top + r, left, left + width)
          r += 1
        end
        return if codes.empty?
        step = 0 if step < 0
        step = LAST if step > LAST
        if height >= HEIGHT && width >= WIDTH
          copy(frame, codes, hls, step * HEIGHT * WIDTH, HEIGHT, WIDTH, top + (height - HEIGHT) / 2, left + (width - WIDTH) / 2, left + width)
        else
          length = mark_codes.length
          col = width > length ? left + (width - length) / 2 : left
          copy(frame, mark_codes, mark_hls, 0, 1, length, top + (height - 1) / 2, col, left + width)
        end
      end

      private

      # Copies rows by cols cells from index from, skipping blank ones and
      # those at or past column limit.
      #: (Frame, Array[Integer], Array[Integer], Integer, Integer, Integer, Integer, Integer, Integer) -> void
      def copy(frame, cells, groups, from, rows, cols, row, col, limit)
        r = 0
        while r < rows
          c = 0
          while c < cols && col + c < limit
            code = cells[from + r * cols + c]
            frame.put_code(row + r, col + c, code, 1, groups[from + r * cols + c]) if code != 0
            c += 1
          end
          r += 1
        end
      end
    end
  end
end
