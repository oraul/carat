require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The wrap of a row of a code band wider than the code's room, the measure
# (markdown-reading, requirement "The reading view draws fenced code as a
# padded band"): a row breaks after a space or one of , ( . within the last
# 16 cells of the room, else hard at the room's end; the continuation
# starts with the faint mark in the band's first cell and a space, and its
# code hangs at the margin plus the smaller of the row's indent, 24, and
# half the room.
module DomainReadingWrapTest
  D = Carat::Domain

  # The rows of a block of code on the reading surface of a window cols
  # wide, parsed and wrapped as the reading view does, the fill row above
  # and the one below it left out (test/domain_reading_band_pads.rb pins
  # them). A typed helper: an untyped argument widens the library method it
  # reaches for every test (docs/spinel-notes.md).
  #: (String, String, Integer) -> Array[String]
  def self.rows_of(text, set, cols)
    surface = D::DocsSurface.reading(cols, true)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    rows = D::MarkdownText.wrap(D::MarkdownText.parse(text, set, raw, limit, surface), set, limit, surface).texts
    rows.slice(1, rows.length - 2).to_a
  end

  # The band's first cell in a window cols wide: max(2, m - 2), m the
  # margin (80, 120, and 160 columns).
  #: (Integer) -> Integer
  def self.left_of(cols)
    return 2 if cols == 80
    cols == 120 ? 22 : 42
  end

  # The band's last cell in a window cols wide: min(W - 3, m + M + 1), M
  # the measure.
  #: (Integer) -> Integer
  def self.right_of(cols)
    return 77 if cols == 80
    cols == 120 ? 97 : 117
  end

  # A row of the band in a window cols wide: spaces up to the band, the
  # lead (2 cells, the wrap mark and a space on a continuation), the code,
  # and spaces to the band's last cell.
  #: (Integer, String, String) -> String
  def self.row(cols, lead, code)
    text = " " * left_of(cols) + lead + code
    text + " " * (right_of(cols) + 1 - text.length)
  end

  # The lead of a continuation row whose code hangs hang cells in.
  #: (Integer) -> String
  def self.cont(hang)
    "↪ " + " " * hang
  end

  FIRST = "config = Carat::Config.load(path: \"/etc/carat/caratrc\", strict: true, "
  REST = "fallback: Carat::Config::DEFAULTS, on_error: ->(e) { warn(e.message) })"
  BUDGET = "@budget = budget # milliseconds a frame may take before the pacer "

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_wrap")

    # markdown-reading, scenario "A wide code row wraps inside the band".
    # markdown-reading, scenario "A wrapped row hangs under its code".
    # markdown-reading, scenario "A row with no break wraps at the measure end".
    # At 80, 120, and 160 columns: the config line of the edge-case
    # document breaks after the last space within the room's last 16
    # cells, its continuation under the mark; a ruby row indented 6 cells
    # continues 6 cells in; a row of 90 x wraps hard at the measure end.
    [80, 120, 160].each do |cols|
      where = "at #{cols} columns"
      shown = rows_of("```ruby\n" + FIRST + REST + "\n```", "unicode", cols)
      t.assert_equal([row(cols, "  ", FIRST), row(cols, cont(0), REST)], shown, "a line of 141 cells breaks after its last space within the room's last 16 cells, the rest under the mark #{where}")
      shown = rows_of("```ruby\n      " + BUDGET + "yields to input\n```", "unicode", cols)
      t.assert_equal([row(cols, "  ", "      " + BUDGET), row(cols, cont(6), "yields to input")], shown, "a row indented 6 cells continues 6 cells in under its comment #{where}")
      shown = rows_of("```\n" + "x" * 90 + "\n```", "unicode", cols)
      t.assert_equal([row(cols, "  ", "x" * 72), row(cols, cont(0), "x" * 18)], shown, "a row with no break character wraps hard at the measure end #{where}")
    end

    # markdown-reading, scenario "A wrapped row hangs under its code": the
    # hang is the smaller of the indent, 24, and half the room.
    words = "alpha alpha alpha alpha alpha alpha alpha alpha alpha alpha alpha alpha"
    shown = rows_of("```\n" + " " * 30 + words + "\n```", "unicode", 80)
    t.assert_equal([row(80, "  ", " " * 30 + "alpha alpha alpha alpha alpha alpha alpha "), row(80, cont(24), "alpha alpha alpha alpha alpha")], shown, "a row indented 30 cells continues at the margin plus 24")
    shown = rows_of("```\n" + " " * 4 + "w " * 50 + "w\n```", "unicode", 80)
    t.assert_equal([row(80, "  ", "    " + "w " * 34), row(80, cont(4), "w " * 16 + "w")], shown, "a row indented 4 cells continues 4 cells in")
    shown = rows_of("```\n" + "ab " * 59 + "ab\n```", "unicode", 80)
    t.assert_equal([row(80, "  ", "ab " * 24), row(80, cont(0), "ab " * 24), row(80, cont(0), "ab " * 11 + "ab")], shown, "a row of 3 pieces breaks the same way at each, every continuation under the mark")

    # The window of the break: the last 16 cells of the room, 57 to 72.
    shown = rows_of("```\n" + "x" * 56 + " " + "y" * 40 + "\n```", "unicode", 80)
    t.assert_equal([row(80, "  ", "x" * 56 + " "), row(80, cont(0), "y" * 40)], shown, "a space in the last 16 cells of the room breaks the row, the 57th cell is the first of them")
    shown = rows_of("```\n" + "x" * 55 + " " + "y" * 40 + "\n```", "unicode", 80)
    t.assert_equal([row(80, "  ", "x" * 55 + " " + "y" * 16), row(80, cont(0), "y" * 24)], shown, "a space before them leaves the row to break hard at the room's end")

    # A comma, a parenthesis, and a full stop break too, after themselves;
    # the latest break in the window wins.
    shown = rows_of("```\n" + "x" * 60 + "," + "y" * 40 + "\n```", "unicode", 80)
    t.assert_equal([row(80, "  ", "x" * 60 + ","), row(80, cont(0), "y" * 40)], shown, "a row breaks after a comma")
    shown = rows_of("```\n" + "x" * 62 + "(" + "y" * 40 + "\n```", "unicode", 80)
    t.assert_equal([row(80, "  ", "x" * 62 + "("), row(80, cont(0), "y" * 40)], shown, "a row breaks after an opening parenthesis")
    shown = rows_of("```\n" + "x" * 64 + "." + "y" * 40 + "\n```", "unicode", 80)
    t.assert_equal([row(80, "  ", "x" * 64 + "."), row(80, cont(0), "y" * 40)], shown, "a row breaks after a full stop")
    shown = rows_of("```\n" + "x" * 58 + "," + "y" * 8 + "(" + "z" * 40 + "\n```", "unicode", 80)
    t.assert_equal([row(80, "  ", "x" * 58 + "," + "y" * 8 + "("), row(80, cont(0), "z" * 40)], shown, "the latest break within the room wins")

    # markdown-reading, scenario "A code band under ascii": the mark is >.
    shown = rows_of("```\n" + "ab " * 30 + "ab\n```", "ascii", 80)
    t.assert_equal([row(80, "  ", "ab " * 24), row(80, "> ", "ab " * 6 + "ab")], shown, "a wrapped row under ascii breaks the same way under a > mark")

    t.finish
  end
end

DomainReadingWrapTest.main if __FILE__ == $0
