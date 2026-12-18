require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A float's footer (set_float_footer, API 2.21): the keys that matter sit
# in the bottom border, from the cell after its left corner, as the title
# sits in the top one (docs/design.md section 1).
module EditorFloatFooterTest
  D = Carat::Domain
  API = Carat::PluginApi

  # A 12 by 40 editor on "a.txt", with configuration lines over the
  # defaults.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.configured(lines)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    config = Carat::Doubles::FixedConfig.with(lines.to_s)
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 12, cols: 40, plugins: [])
    h.open("a.txt")
    h
  end

  # The n cells of screen row r from column from.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> String
  def self.cells(h, r, from, n)
    s = h.row(r)
    s += " " * (from + n - s.length) if s.length < from + n
    s[from, n].to_s
  end

  # Opens a bordered float of the plugin "test", 2 rows by width columns
  # at row 2, column 4, and answers its window id.
  #: (Carat::Doubles::EditorHarness, Integer, String) -> Integer
  def self.open(h, width, title)
    options = API::FloatOptions.new(anchor: "editor", row: 2, col: 4, height: 2, width: width, border: true, title: title, z: 50, enter: false, wrap: false)
    id = h.assembly.window_requests.open_float("test", options, ["one", "two"]).window
    h.redraw
    id
  end

  # Gives the float the footer and draws a frame; answers the response.
  #: (Carat::Doubles::EditorHarness, Integer, String) -> Carat::PluginApi::Response
  def self.footer(h, id, text)
    response = h.assembly.window_requests.set_float_footer("test", id, text)
    h.redraw
    response
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_float_footer")

    # Scenario: A footer sits in the bottom border.
    h = configured("")
    id = open(h, 20, "doc")
    t.assert_equal(["╰──────────────────────╯"], [cells(h, 5, 4, 24)], "a bordered float's bottom edge is plain before a footer is set")
    shown = footer(h, id, "^s split")
    t.assert_equal([true, "╰ ^s split ────────────╯", "╭ doc ─────────────────╮"], [shown.ok, cells(h, 5, 4, 24), cells(h, 2, 4, 24)], "A footer sits in the bottom border: from the cell after the left corner with a blank on each side, the title on the top edge unchanged")
    t.assert_equal([D::Highlight::FLOAT_BORDER, D::Highlight::MESSAGE_DIM + D::Highlight::FLOAT_LAYER, D::Highlight::MESSAGE_DIM + D::Highlight::FLOAT_LAYER, D::Highlight::MESSAGE_DIM + D::Highlight::FLOAT_LAYER, D::Highlight::FLOAT_BORDER], [h.frame.hl_at(5, 4), h.frame.hl_at(5, 5), h.frame.hl_at(5, 6), h.frame.hl_at(5, 14), h.frame.hl_at(5, 16)], "The footer and its blanks are drawn dim on the float, the corner and the edge in FloatBorder")

    # Scenario: A footer survives a refill and an empty one removes it.
    h.assembly.window_requests.set_float_lines("test", id, ["three"], "doc")
    h.redraw
    t.assert_equal("╰ ^s split ────────────╯", cells(h, 5, 4, 24), "A footer survives a refill: set_float_lines keeps it")
    footer(h, id, "")
    t.assert_equal("╰──────────────────────╯", cells(h, 5, 4, 24), "An empty footer removes it: the bottom edge is plain again")

    # Scenario: A long footer is cut at the corner.
    h = configured("")
    id = open(h, 6, "")
    footer(h, id, "^s split ^v vsplit")
    t.assert_equal("╰ ^s spl ╯", cells(h, 5, 4, 10), "A long footer is cut: the corners, a blank on each side, and as much of it as fits between them")

    # Scenario: A footer in ASCII and under NO_COLOR.
    h = configured("option.icons ascii\n")
    id = open(h, 20, "doc")
    footer(h, id, "^s split")
    t.assert_equal("+ ^s split ------------+", cells(h, 5, 4, 24), "A footer under option.icons ascii sits in the ASCII border")
    h = configured("")
    h.terminal.no_color = true
    h.open("a.txt")
    id = open(h, 20, "doc")
    footer(h, id, "^s split")
    t.assert_equal(["+ ^s split ------------+", D::Highlight::FLOAT_TITLE], [cells(h, 5, 4, 24), h.frame.hl_at(5, 6)], "A footer under NO_COLOR is drawn plain, in the title's group")

    # Scenario: A bad footer request is refused.
    h = configured("")
    id = open(h, 20, "doc")
    missing = h.assembly.window_requests.set_float_footer("test", 99, "x")
    other = h.assembly.window_requests.set_float_footer("other", id, "x")
    t.assert_equal([false, "No float 99", false, "No float #{id}"], [missing.ok, missing.message, other.ok, other.message], "A bad footer request is refused: an unknown float and another plugin's float fail with No float N")

    # Scenario: The plugin API is 2.21 (the scenario's name; it reads 2.27 now).
    t.assert_equal("2.27", API::VERSION, "the plugin API is 2.27")

    t.finish
  end
end

EditorFloatFooterTest.main if __FILE__ == $0
