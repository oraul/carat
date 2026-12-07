module Carat
  module Domain
    # The border styles of option.winborder, Neovim's names, and the code
    # points each draws: the top-left, top-right, bottom-left, and
    # bottom-right corners, the horizontal edge, the vertical side, and
    # the tees where two boxes share an edge, `┬` on a top edge and `┴` on a
    # bottom one.
    # "none" draws no edge around a float; its set is the blank one,
    # used by the boxes that keep their edge, the notifications'. The
    # ASCII form replaces the line characters of the three styles that
    # have them. Each set is a frozen constant, so a lookup allocates
    # nothing. JOINT_SINGLE, JOINT_DOUBLE, and JOINT_ASCII hold the glyph
    # of every meeting of lines, which the split windows' rules and
    # separators use.
    module BorderStyle
      STYLES = ["none", "single", "double", "rounded", "solid"].freeze
      DEFAULT = "rounded"

      SINGLE = [0x250C, 0x2510, 0x2514, 0x2518, 0x2500, 0x2502, 0x252C, 0x2534].freeze
      DOUBLE = [0x2554, 0x2557, 0x255A, 0x255D, 0x2550, 0x2551, 0x2566, 0x2569].freeze
      ROUNDED = [0x256D, 0x256E, 0x2570, 0x256F, 0x2500, 0x2502, 0x252C, 0x2534].freeze
      BLANK = [0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20].freeze
      ASCII = [0x2B, 0x2B, 0x2B, 0x2B, 0x2D, 0x7C, 0x2B, 0x2B].freeze

      # The index of each code point in a set.
      TOP_LEFT = 0
      TOP_RIGHT = 1
      BOTTOM_LEFT = 2
      BOTTOM_RIGHT = 3
      HORIZONTAL = 4
      VERTICAL = 5
      TEE_DOWN = 6
      TEE_UP = 7

      # The glyph where lines meet, by the sides that carry a line: up is
      # 1, down 2, left 4, right 8, so the index is the sum. Entry 0 is
      # blank; a single side or two opposite ones are the plain line.
      JOINT_SINGLE = [0x20, 0x2502, 0x2502, 0x2502, 0x2500, 0x2518, 0x2510, 0x2524, 0x2500, 0x2514, 0x250C, 0x251C, 0x2500, 0x2534, 0x252C, 0x253C].freeze
      JOINT_DOUBLE = [0x20, 0x2551, 0x2551, 0x2551, 0x2550, 0x255D, 0x2557, 0x2563, 0x2550, 0x255A, 0x2554, 0x2560, 0x2550, 0x2569, 0x2566, 0x256C].freeze
      JOINT_ASCII = [0x20, 0x7C, 0x7C, 0x7C, 0x2D, 0x2B, 0x2B, 0x2B, 0x2D, 0x2B, 0x2B, 0x2B, 0x2D, 0x2B, 0x2B, 0x2B].freeze
      UP = 1
      DOWN = 2
      LEFT = 4
      RIGHT = 8

      # The code point where split lines meet, sides the sum of UP, DOWN,
      # LEFT, and RIGHT: the double form under the double style, the ASCII
      # form when ascii, the single form for every other style.
      #: (String, bool, Integer) -> Integer
      def self.joint(name, ascii, sides)
        return JOINT_ASCII[sides] if ascii
        return JOINT_DOUBLE[sides] if name == "double"
        JOINT_SINGLE[sides]
      end

      # Whether a code point is a line or a joint that carries a line on
      # the side, in the style's set.
      #: (String, bool, Integer, Integer) -> bool
      def self.carries?(name, ascii, code, side)
        i = 1
        while i < 16
          return true if (i & side) != 0 && joint(name, ascii, i) == code
          i += 1
        end
        false
      end

      #: (String) -> bool
      def self.style?(name)
        STYLES.include?(name)
      end

      # Whether a style draws an edge around a float.
      #: (String) -> bool
      def self.edged?(name)
        name != "none"
      end

      # The code points of a style, its ASCII form when ascii.
      #: (String, bool) -> Array[Integer]
      def self.glyphs(name, ascii)
        return BLANK if name == "none" || name == "solid"
        return ASCII if ascii
        return SINGLE if name == "single"
        return DOUBLE if name == "double"
        ROUNDED
      end
    end
  end
end
