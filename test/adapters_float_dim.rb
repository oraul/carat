require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The dimmed backdrop of docs/design.md section 1: a modal float (the
# palette, a plugin float attached to a prompt as the finder's) draws the
# window text behind it in the GUIDE tone; a non-modal float leaves it, and
# NO_COLOR keeps it plain. The float painter alone first, then the palette
# and the finder through the whole editor.
module AdaptersFloatDimTest
  D = Carat::Domain
  H = D::Highlight
  ROWS = 8
  COLS = 30

  # The groups of six cells of a frame behind a bordered float over rows 3
  # to 6, painted with the float modal or not, plain or not: window text in
  # Normal (1, 2), a comment on the cursor line (2, 2), a tab bar cell
  # (0, 2), the message row (7, 2), a blank cell (1, 10), and the float's
  # own text (4, 3).
  #: (bool, bool) -> Array[Integer]
  def self.groups(modal, plain)
    frame = painted(modal, plain)
    [frame.hl_at(1, 2), frame.hl_at(2, 2), frame.hl_at(0, 2), frame.hl_at(7, 2), frame.hl_at(1, 10), frame.hl_at(4, 3)]
  end

  # The frame of groups, painted: the float's rows, then the window text
  # behind it, and a diff's three groups: Added at (1, 12), Removed on the
  # cursor line at (2, 12), and Folded at (5, 20).
  #: (bool, bool) -> Carat::Domain::Frame
  def self.painted(modal, plain)
    notices = D::Notices.new(message_history: D::MessageHistory.new)
    painter = Carat::Adapters::FloatPainter.new(cache: D::LineCache.new, notices: notices)
    painter.plain = plain
    painter.configure(D::Options.new)
    spec = D::FloatSpec.new(anchor: "editor", row: 3, col: 1, height: 2, width: 8, border: true, title: "T", z: 50)
    window = D::Window.new(buffer: D::Buffer.new(lines: ["one", "two"], path: nil, line_ending: "\n"))
    box = D::FloatWindow.new(window: window, spec: spec)
    box.place(0, 0, ROWS, COLS, true)
    box.modal = modal
    floats = D::FloatLayer.new
    floats.add(box, false)
    frame = D::Frame.new(rows: ROWS, cols: COLS)
    frame.put(1, 2, "text", H::NORMAL)
    frame.put(2, 2, "# c", H::COMMENT + H::CURSOR_LINE_LAYER)
    frame.put(0, 2, "tab", H::TAB_LINE)
    frame.put(7, 2, "msg", H::NORMAL)
    frame.put(1, 12, "+a", H::ADDED)
    frame.put(2, 12, "-b", H::REMOVED + H::CURSOR_LINE_LAYER)
    frame.put(5, 20, "@@", H::FOLDED)
    painter.build_key(floats, ROWS, COLS, 0)
    painter.paint(frame, floats, Array.new(ROWS, 1), 8, ROWS, COLS, true)
    frame
  end

  # Whether the text of a.txt's first row is dimmed after the keys: the
  # group of the cell of "one".
  # The groups of the diff's three cells after a painted frame.
  #: (bool, bool) -> Array[Integer]
  def self.diff_groups(modal, plain)
    frame = painted(modal, plain)
    [frame.hl_at(1, 12), frame.hl_at(2, 12), frame.hl_at(5, 20)]
  end

  #: (String) -> bool
  def self.palette_dimmed(keys)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    h = Carat::Doubles::EditorHarness.default(files, 24, 80)
    h.open("a.txt")
    h.type(keys.to_s)
    column = h.row(0).index("one").to_i
    H.base(h.frame.hl_at(0, column)) == H::INDENT_GUIDE
  end

  # The same for the finder over three files, and whether every float of
  # the tab page that is the finder's prompt is modal.
  #: (String) -> bool
  def self.finder_dimmed(keys)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/p")
    files.put("lib/alpha.rb", "a = 1\n")
    files.put("lib/beta.rb", "b = 2\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 120, [Carat::Plugins::Finder::Plugin.new])
    h.open("lib/alpha.rb")
    h.type(keys.to_s)
    column = h.row(0).index("a = 1").to_i
    H.base(h.frame.hl_at(0, column)) == H::INDENT_GUIDE
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_float_dim")

    t.assert_equal([H::INDENT_GUIDE, H::INDENT_GUIDE, H::TAB_LINE, H::NORMAL, H::NORMAL, H::NORMAL_FLOAT], groups(true, false), "A modal float dims the text behind it: text and a comment on the cursor line in the GUIDE tone, its layer gone, the tab bar, the message row, a blank cell, and the float's own text untouched")
    t.assert_equal([H::NORMAL, H::COMMENT + H::CURSOR_LINE_LAYER, H::TAB_LINE, H::NORMAL, H::NORMAL, H::NORMAL_FLOAT], groups(false, false), "A non-modal float leaves the text behind it in its own colors")
    t.assert_equal([H::NORMAL, H::COMMENT + H::CURSOR_LINE_LAYER, H::TAB_LINE, H::NORMAL, H::NORMAL, H::NORMAL_FLOAT], groups(true, true), "NO_COLOR keeps the text behind a modal float plain")
    t.assert_equal([H::INDENT_GUIDE, H::INDENT_GUIDE, H::INDENT_GUIDE], diff_groups(true, false), "A modal float dims a diff's Added, Removed, and Folded lines like any other text")
    t.assert_equal([H::ADDED, H::REMOVED + H::CURSOR_LINE_LAYER, H::FOLDED], diff_groups(false, false), "A non-modal float leaves a diff's lines in their own colors")
    t.assert_equal([false, true, false], [palette_dimmed(""), palette_dimmed("<Space>p"), palette_dimmed("<Space>p<Esc>")], "The palette dims the screen behind it and closing it repaints the text in its colors")
    t.assert_equal([false, true, false], [finder_dimmed(""), finder_dimmed("<Space>ff"), finder_dimmed("<Space>ff<Esc>")], "The finder dims the screen behind it and closing it repaints the text in its colors")

    t.finish
  end
end

AdaptersFloatDimTest.main if __FILE__ == $0
