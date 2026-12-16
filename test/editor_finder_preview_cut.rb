require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A preview cannot scroll, so it wraps (test/editor_finder_preview_wrap.rb)
# where it used to end a line that runs past its last text cell in a dim
# ellipsis: no preview row ends in one, a line one cell too wide continues
# on a row of its own, a line whose spaces fall at the end breaks after
# them, and a wide character at the end of a row stays whole; an editor
# window, which can scroll, keeps the clean cut (docs/design.md section 9).
# Checked on the drawn cells at 120 by 36 and 160 by 48, the preview's
# columns read from its float, so a change of the split moves nothing here.
# Scenario: A preview line past the last text cell wraps and ends in no ellipsis.
# Scenario: A line exactly as wide as the preview has no further row.
# Scenario: A preview row has no ellipsis.
# Scenario: A wide character at the end of a row stays whole.
# Scenario: The grep preview wraps a hit row.
# Scenario: A window keeps the clean cut.
module EditorFinderPreviewCutTest
  D = Carat::Domain
  ROOT = "/p"
  SPACE = 32
  MARK = 0x2026
  DIM = D::Highlight::MESSAGE_DIM + D::Highlight::FLOAT_LAYER

  # The lines of lib/cut.rb for a preview of c text cells: a short one, one
  # exactly c wide, one a cell too wide, one with spaces where the cut
  # falls, and one with a wide character across the last two cells.
  #: (Integer) -> String
  def self.cut_lines(c)
    out = +"# short\n"
    out << "b" * c + "\n"
    out << "c" * (c + 1) + "\n"
    out << "d" * (c - 3) + "   tail\n"
    out << "e" * (c - 2) + "中tail\n"
    out
  end

  #: (Integer) -> Carat::Doubles::MemoryFiles
  def self.disk(c)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/cut.rb", cut_lines(c))
    files.put("docs/guide.md", "guide\n")
    files
  end

  # The preview of the finder at rows by cols, wide enough to hold nothing
  # that matters: its text width, which the lines are built from, one cell
  # wider where no depth step is drawn (NO_COLOR).
  #: (Integer, Integer, bool) -> Integer
  def self.preview_width(rows, cols, plain)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/cut.rb", "x\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, rows, cols, [Carat::Plugins::Finder::Plugin.new])
    h.terminal.no_color = plain
    h.open("lib/cut.rb")
    h.type("<Space>ff")
    preview(h).window.width - 2
  end

  #: (String) -> Carat::Domain::Config
  def self.config_of(lines)
    Carat::Doubles::FixedConfig.with(lines.to_s)
  end

  # The finder over lib/cut.rb with its lines, the keys typed; lines are
  # the configuration lines, ascii and plain the depth and the colour.
  #: (Integer, Integer, String, String, bool) -> Carat::Doubles::EditorHarness
  def self.picker(rows, cols, keys, lines, plain)
    c = preview_width(rows, cols, plain)
    h = Carat::Doubles::EditorHarness.new(files: disk(c), config: config_of(lines), rows: rows, cols: cols, plugins: [Carat::Plugins::Finder::Plugin.new])
    h.terminal.no_color = plain
    h.open("lib/cut.rb")
    h.type(keys.to_s)
    h
  end

  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::FloatWindow
  def self.preview(h)
    layer = h.state.tab.floats
    layer.at(layer.count - 1)
  end

  # The characters of the cells from col from to col to, wide characters
  # once, a blank cell as a space.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> String
  def self.span(h, row, from, to)
    out = +""
    c = from
    while c <= to
      out << h.frame.code_at(row, c) if h.frame.width_at(row, c) > 0
      c += 1
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_finder_preview_cut")

    # Scenario: A preview line past the last text cell wraps and ends in no
    # ellipsis (a line of c + 1 cells keeps c on its row and one on the
    # next, after the mark), a line exactly as wide as the preview has no
    # further row, a break after the spaces a row ends in, a wide character
    # at the end of a row stays whole.
    sizes = [[36, 120], [48, 160]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      h = picker(rows, cols, "<Space>ffcut", "", false)
      float = preview(h)
      x = float.window.col + 2
      c = float.window.width - 2
      top = float.window.row
      t.assert_equal("# short", span(h, top, x, x + 6), "a short line is whole at #{cols}")
      t.assert_equal(["b" * c, false], [span(h, top + 1, x, x + c - 1), row_has(h, top + 2, float.window.col, 1, 0x21AA)], "a line exactly as wide as the preview has no further row at #{cols}")
      t.assert_equal(["c" * c, 0x21AA, "c"], [span(h, top + 2, x, x + c - 1), h.frame.code_at(top + 3, float.window.col), span(h, top + 3, x, x)], "a line a cell too wide continues on a row of its own at #{cols}")
      t.assert_equal(["d" * (c - 3) + "   ", 0x21AA, "tail"], [span(h, top + 4, x, x + c - 1), h.frame.code_at(top + 5, float.window.col), span(h, top + 5, x, x + 3)], "a row breaks after the spaces it ends in at #{cols}")
      t.assert_equal(["e" * (c - 2) + "中", 0x21AA, "tail", 0], [span(h, top + 6, x, x + c - 1), h.frame.code_at(top + 7, float.window.col), span(h, top + 7, x, x + 3), count_marks(h, top, x, c) + count_marks(h, top + 2, x, c) + count_marks(h, top + 6, x, c)], "a wide character at the end of a row stays whole and no row ends in an ellipsis at #{cols}")
    end

    # Scenario: The grep preview wraps a hit row: a line of 120 cells with
    # no indent, its bar on the joint plus 2 on the first row, its text
    # from the joint plus 4, the rest after the mark on the next row.
    c = preview_width(36, 120, false)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/long.rb", "needle" + "x" * 114 + "\n")
    files.put("docs/guide.md", "guide\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 36, 120, [Carat::Plugins::Finder::Plugin.new])
    h.open("lib/long.rb")
    h.type("<Space>fgneedle")
    float = preview(h)
    x = float.window.col + 2
    row = bar_row(h, float)
    t.assert_equal([float.box_left + 2, true, "needle" + "x" * (c - 6)], [bar_col(h, row, float), row > 0, span(h, row, x, x + c - 1)], "The grep preview wraps a hit row: its bar on the joint plus 2, its text from the joint plus 4")
    t.assert_equal([0x21AA, "x" * (120 - c)], [h.frame.code_at(row + 1, float.window.col), span(h, row + 1, x, x + 120 - c - 1)], "The grep preview wraps a hit row: the rest on the next row after the mark")

    # Scenario: A window keeps the clean cut: a line wider than the editor
    # window, wrapping off, runs to the window's last text column.
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/wide.rb", "w" * 300 + "\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 36, 120, [])
    h.open("lib/wide.rb")
    w = h.windows[0]
    last = w[1].to_i + w[3].to_i - 1
    t.assert_equal(["w", false], [span(h, w[0].to_i, last, last), row_has(h, w[0].to_i, 0, 120, MARK)], "A window keeps the clean cut: the line runs to the window's last column and no ellipsis is on its row")

    t.finish
  end

  # How many cells of the preview's text area hold the mark.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> Integer
  def self.count_marks(h, row, x, c)
    n = 0
    k = 0
    while k < c
      n += 1 if h.frame.code_at(row, x + k) == MARK
      k += 1
    end
    n
  end

  # Whether a cell of the c cells from x on the row holds the code.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer, Integer) -> bool
  def self.row_has(h, row, x, c, code)
    k = 0
    while k < c
      return true if h.frame.code_at(row, x + k) == code
      k += 1
    end
    false
  end

  # The first row of the float whose cell at the joint plus 2 is the bar.
  #: (Carat::Doubles::EditorHarness, Carat::Domain::FloatWindow) -> Integer
  def self.bar_row(h, float)
    row = float.window.row
    while row < float.window.row + float.window.height
      return row if h.frame.code_at(row, float.box_left + 2) == 0x258E
      row += 1
    end
    -1
  end

  #: (Carat::Doubles::EditorHarness, Integer, Carat::Domain::FloatWindow) -> Integer
  def self.bar_col(h, row, float)
    h.frame.code_at(row, float.box_left + 2) == 0x258E ? float.box_left + 2 : -1
  end
end

EditorFinderPreviewCutTest.main if __FILE__ == $0
