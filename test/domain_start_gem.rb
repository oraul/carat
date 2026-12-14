require_relative "../carat/domain/start_gem"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The test card of the start screen's gem: the small table of tone
# letters the gem is drawn from, two pixels to a cell, one above the
# other, a cell a half block (the glyph) or two colored halves (the tones
# of its upper and lower pixel). Every card, one per reveal stage, is
# printed into the snapshot.
module DomainStartGemTest
  G = Carat::Domain::StartGem

  # The card of a stage printed with its stage, a line a cell row.
  #: (Integer) -> Array[String]
  def self.print_card(stage)
    puts "stage #{stage}:"
    G.card(stage).each { |line| puts "  |#{line}|" }
  end

  # The letters whose mirror image about the gem's axis is another
  # letter: a and c are the crown's two facets, d and e the pavilion's;
  # the table b and the pavilion's centre f are their own.
  #: (Integer) -> Integer
  def self.mirrored(letter)
    return 99 if letter == 97
    return 97 if letter == 99
    return 101 if letter == 100
    return 100 if letter == 101
    letter
  end

  # The pixels of the table that differ from their mirror image, each as
  # row * 100 + column.
  #: () -> Array[Integer]
  def self.asymmetric
    out = []
    r = 0
    while r < G::HEIGHT
      c = 0
      while c < G::WIDTH
        out << r * 100 + c if G.letter(r, G::WIDTH - 1 - c, 3) != mirrored(G.letter(r, c, 3))
        c += 1
      end
      r += 1
    end
    out
  end

  # How many rows of the table are not 17 letters wide.
  #: () -> Integer
  def self.short_rows
    count = 0
    i = 0
    while i < G::PIXELS.length
      count += 1 if G::PIXELS[i].length != G::WIDTH
      i += 1
    end
    count
  end

  # The cells of a stage that hold two tones, as a flat list of cell row,
  # column, upper tone, and lower tone in reading order.
  #: (Integer) -> Array[Integer]
  def self.two_toned(stage)
    out = []
    r = 0
    while r < G::CELL_ROWS
      c = 0
      while c < G::WIDTH
        pair = G.pair(r, c, stage)
        if pair / 4 != 0 && pair % 4 != 0 && pair / 4 != pair % 4
          out << r
          out << c
          out << pair / 4
          out << pair % 4
        end
        c += 1
      end
      r += 1
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_start_gem")

    print_card(0)
    print_card(1)
    print_card(2)
    print_card(3)

    t.assert_equal([17, 14, 7], [G::WIDTH, G::HEIGHT, G::CELL_ROWS], "the gem is 17 pixels wide and 14 tall, 7 cell rows of 2 pixels")
    t.assert_equal([14, 0], [G::PIXELS.length, short_rows], "the table is 14 rows of 17 letters")
    t.assert_equal([], asymmetric, "the gem is its own mirror image, a facing c and d facing e")
    t.assert_equal([[1, 2, 3, 3, 1, 2], 0, 0], [[G.tone(97), G.tone(98), G.tone(99), G.tone(100), G.tone(101), G.tone(102)], G.tone(46), G.tone(0)], "a and e are Function, b and f Operator, c and d Keyword, a blank none")
    t.assert_equal([2, 2, 3, 3, 3, 1, 4], [G.stage_of(97), G.stage_of(99), G.stage_of(100), G.stage_of(101), G.stage_of(102), G.stage_of(98), G.stage_of(46)], "the table shows at stage 1, the crown's facets at 2, the pavilion at 3, a blank never")
    t.assert_equal([0x2580, 0x2584, 0x2588], [G::UPPER_BLOCK, G::LOWER_BLOCK, G::FULL_BLOCK], "the upper, lower, and full blocks")

    t.assert_equal(["                 ", "                 ", "                 ", "                 ", "                 ", "                 ", "                 "], G.card(0), "no pixel shows before stage 1")
    t.assert_equal(["    █████████    ", "    █████████    ", "    ▀▀▀▀▀▀▀▀▀    ", "                 ", "                 ", "                 ", "                 "], G.card(1), "stage 1 shows the table")
    t.assert_equal(["   ▄█████████▄   ", " ▄█████████████▄ ", "▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀", "                 ", "                 ", "                 ", "                 "], G.card(2), "stage 2 adds the crown")
    t.assert_equal(["   ▄█████████▄   ", " ▄█████████████▄ ", "▀▀▀▀█████████▀▀▀▀", " ▀█████████████▀ ", "   ▀█████████▀   ", "     ▀█████▀     ", "       ▀█▀       "], G.card(3), "stage 3 is the whole gem")

    t.assert_equal([0, 4], [two_toned(2).length, G.pair(2, 0, 2)], "the crown alone has no two-toned cell: its facets are Function over nothing")
    t.assert_equal([2, 0, 1, 3, 2, 1, 1, 3, 2, 2, 1, 3, 2, 3, 1, 3, 2, 13, 3, 1, 2, 14, 3, 1, 2, 15, 3, 1, 2, 16, 3, 1], two_toned(3), "the whole gem has two-toned cells only where the crown meets the pavilion: Function over Keyword on the left, Keyword over Function on the right")
    t.assert_equal([0, 0, 0, 0x2588], [G.code(0, 0, 3), G.code(-1, 0, 3), G.code(7, 0, 3), G.code(0, 8, 3)], "a blank cell and a cell outside the table have no glyph")

    t.finish
  end
end

DomainStartGemTest.main if __FILE__ == $0
