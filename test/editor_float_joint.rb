require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Two floats that share an edge are one frame (docs/design.md section 1):
# where the corner of one lies on the opposite corner of the other the
# painter draws a tee, `┬` on a top edge and `┴` on a bottom edge, whichever
# float is drawn last.
module EditorFloatJointTest
  D = Carat::Domain
  API = Carat::PluginApi

  # A 12 by 40 editor on "a.txt" with configuration lines over the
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
  # at row 2 and the column, and answers its window id.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, String) -> Integer
  def self.open(h, col, width, title)
    options = API::FloatOptions.new(anchor: "editor", row: 2, col: col, height: 2, width: width, border: true, title: title, z: 50, enter: false, wrap: false)
    id = h.assembly.window_requests.open_float("test", options, ["one", "two"]).window
    h.redraw
    id
  end

  # The top, a text, and the bottom row of the two boxes' 25 columns from
  # column 4.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.rows(h)
    [cells(h, 2, 4, 25), cells(h, 3, 4, 25), cells(h, 5, 4, 25)]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_float_joint")

    # Scenario: Floats that share an edge are joined by tees.
    h = configured("")
    open(h, 4, 10, "doc")
    open(h, 17, 8, "")
    t.assert_equal(["╭ doc ───────┬──────────╮", "│ one        │ one      │", "╰────────────┴──────────╯"], rows(h), "Floats that share an edge are joined by tees: the boxes' shared column holds ┬ on the top edge, │ beside the text, and ┴ on the bottom edge")
    t.assert_equal([D::Highlight::FLOAT_BORDER, D::Highlight::FLOAT_BORDER], [h.frame.hl_at(2, 17), h.frame.hl_at(5, 17)], "The tees are drawn in FloatBorder")

    # Scenario: The tee does not depend on which float is drawn last.
    h = configured("")
    options = API::FloatOptions.new(anchor: "editor", row: 2, col: 17, height: 2, width: 8, border: true, title: "", z: 50, enter: false, wrap: false)
    h.assembly.window_requests.open_float("test", options, ["one", "two"])
    open(h, 4, 10, "doc")
    t.assert_equal(["╭ doc ───────┬──────────╮", "│ one        │ one      │", "╰────────────┴──────────╯"], rows(h), "The tee does not depend on which float is drawn last: the right box opened first gives the same rows")

    # Scenario: Floats side by side with no shared edge keep their corners.
    h = configured("")
    open(h, 4, 10, "doc")
    open(h, 18, 8, "")
    t.assert_equal(["╭ doc ───────╮╭──────────╮", "│ one        ││ one      │", "╰────────────╯╰──────────╯"], [cells(h, 2, 4, 26), cells(h, 3, 4, 26), cells(h, 5, 4, 26)], "Floats side by side with no shared edge keep their corners: no tee is drawn between boxes in neighboring columns")

    # Scenario: A tee takes the border style and its ASCII form.
    h = configured("option.winborder double\n")
    open(h, 4, 10, "")
    open(h, 17, 8, "")
    t.assert_equal(["╔════════════╦══════════╗", "╚════════════╩══════════╝"], [cells(h, 2, 4, 25), cells(h, 5, 4, 25)], "A tee takes the border style: double borders join with ╦ and ╩")
    h = configured("option.icons ascii\n")
    open(h, 4, 10, "")
    open(h, 17, 8, "")
    t.assert_equal(["+------------+----------+", "+------------+----------+"], [cells(h, 2, 4, 25), cells(h, 5, 4, 25)], "A tee takes its ASCII form: the joints are +")
    h = configured("option.winborder single\n")
    open(h, 4, 10, "")
    open(h, 17, 8, "")
    t.assert_equal(["┌────────────┬──────────┐", "└────────────┴──────────┘"], [cells(h, 2, 4, 25), cells(h, 5, 4, 25)], "A tee joins single borders with ┬ and ┴")

    # Scenario: A joined frame repaints as a full repaint does.
    h = configured("")
    list = open(h, 4, 10, "doc")
    open(h, 17, 8, "")
    h.assembly.window_requests.set_float_lines("test", list, ["new", "text"], "doc")
    h.redraw
    h.type("jx")
    shown = h.screen
    h.resize(12, 40)
    t.assert_equal([shown, "╭ doc ───────┬──────────╮"], [h.screen, cells(h, 2, 4, 25)], "A joined frame repaints as a full repaint does: after a refill and an edit under the floats the screen is the same and the tee stays")

    t.finish
  end
end

EditorFloatJointTest.main if __FILE__ == $0
