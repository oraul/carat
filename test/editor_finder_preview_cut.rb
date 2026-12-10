require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A preview cannot scroll, so a line that runs past its last text cell ends
# in a dim ellipsis right after the last kept character, trailing spaces
# trimmed, on the last text cell (r-2) at the latest; an editor window,
# which can scroll, keeps the clean cut (docs/design.md section 9). Checked
# on the drawn cells at 120 by 36 and 160 by 48, the preview's columns read
# from its float, so a change of the split moves nothing here.
# Scenario: A preview line past the last text cell ends in a dim ellipsis.
# Scenario: A line exactly as wide as the preview has no mark.
# Scenario: A cut trims the spaces before the mark.
# Scenario: A wide character at the cut is dropped.
# Scenario: The grep preview marks a cut hit row.
# Scenario: The mark under NO_COLOR and under ascii.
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
  def self.cut_lines(c)
    out = +"# short\n"
    out << "b" * c + "\n"
    out << "c" * (c + 1) + "\n"
    out << "d" * (c - 3) + "   tail\n"
    out << "e" * (c - 2) + "中tail\n"
    out
  end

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

  def self.config_of(lines)
    Carat::Doubles::FixedConfig.with(lines.to_s)
  end

  # The finder over lib/cut.rb with its lines, the keys typed; lines are
  # the configuration lines, ascii and plain the depth and the colour.
  def self.picker(rows, cols, keys, lines, plain)
    c = preview_width(rows, cols, plain)
    h = Carat::Doubles::EditorHarness.new(files: disk(c), config: config_of(lines), rows: rows, cols: cols, plugins: [Carat::Plugins::Finder::Plugin.new])
    h.terminal.no_color = plain
    h.open("lib/cut.rb")
    h.type(keys.to_s)
    h
  end

  def self.preview(h)
    layer = h.state.tab.floats
    layer.at(layer.count - 1)
  end

  # The characters of the cells from col from to col to, wide characters
  # once, a blank cell as a space.
  def self.span(h, row, from, to)
    out = +""
    c = from
    while c <= to
      out << h.frame.code_at(row, c) if h.frame.width_at(row, c) > 0
      c += 1
    end
    out
  end

  def self.main
    t = Carat::Testing.new("editor_finder_preview_cut")

    # Scenario: A preview line past the last text cell ends in a dim
    # ellipsis (a line of c + 1 cells keeps c - 1 and the mark on the last
    # text cell), a line exactly as wide as the preview has no mark, a cut
    # trims the spaces it kept, a wide character at the cut is dropped.
    sizes = [[36, 120], [48, 160]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      h = picker(rows, cols, "<Space>ffcut", "", false)
      float = preview(h)
      x = float.window.col + 2
      c = float.window.width - 2
      r = float.box_right - 1
      top = float.window.row
      t.assert_equal(float.box_left + 4, x, "the preview's text stands at the joint plus 4 at #{cols}")
      t.assert_equal(r - 1, x + c, "the preview's text ends two cells before its border at #{cols}")
      t.assert_equal("# short", span(h, top, x, x + 6), "a short line is whole at #{cols}")
      t.assert_equal(0, count_marks(h, top, x, c), "a short line has no mark at #{cols}")
      # line 2: exactly c cells, no mark, the last b on r-2
      t.assert_equal(["b" * c, SPACE], [span(h, top + 1, x, r - 2), h.frame.code_at(top + 1, r - 1)], "a line exactly as wide as the preview has no mark at #{cols}")
      # line 3: c + 1 cells, c - 1 kept and the mark on r-2, r-1 blank
      t.assert_equal(["c" * (c - 1) + "…", true, SPACE], [span(h, top + 2, x, r - 2), h.frame.hl_at(top + 2, r - 2) == DIM, h.frame.code_at(top + 2, r - 1)], "a line a cell too wide ends in a dim ellipsis on the last text cell at #{cols}")
      # line 4: spaces trimmed, the mark right after the last d
      t.assert_equal(["d" * (c - 3) + "…", SPACE, SPACE], [span(h, top + 3, x, x + c - 3), h.frame.code_at(top + 3, r - 2), h.frame.code_at(top + 3, r - 1)], "a cut trims the spaces before the mark at #{cols}")
      t.assert_equal(DIM, h.frame.hl_at(top + 3, x + c - 3), "the mark after trimmed spaces is dim at #{cols}")
      # line 5: the wide character is dropped, the mark follows the last e
      t.assert_equal(["e" * (c - 2) + "…", SPACE, SPACE], [span(h, top + 4, x, x + c - 2), h.frame.code_at(top + 4, r - 2), h.frame.code_at(top + 4, r - 1)], "a wide character at the cut is dropped at #{cols}")
      t.assert_equal(false, row_has(h, top + 4, x, c, 0x4E2D), "the wide character is nowhere on its row at #{cols}")
    end

    # Scenario: The grep preview marks a cut hit row: a line of 120 cells
    # with no indent, its bar on the joint plus 2, its text from the joint
    # plus 4, the mark on the last text cell.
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
    r = float.box_right - 1
    row = bar_row(h, float)
    t.assert_equal([float.box_left + 2, true], [bar_col(h, row, float), row > 0], "the grep preview's hit row has its bar on the joint plus 2")
    t.assert_equal(["needle" + "x" * (c - 7) + "…", SPACE], [span(h, row, x, r - 2), h.frame.code_at(row, r - 1)], "The grep preview marks a cut hit row: its text ends in the mark on the last text cell")

    # Scenario: The mark under NO_COLOR and under ascii.
    h = picker(36, 120, "<Space>ffcut", "", true)
    float = preview(h)
    x = float.window.col + 2
    c = float.window.width - 2
    r = float.box_right - 1
    t.assert_equal("c" * (c - 1) + "…", span(h, float.window.row + 2, x, r - 2), "under NO_COLOR the mark is the plain ellipsis")
    h = picker(36, 120, "<Space>ffcut", "option.icons ascii\n", false)
    float = preview(h)
    x = float.window.col + 2
    c = float.window.width - 2
    r = float.box_right - 1
    t.assert_equal(["c" * (c - 3) + "...", SPACE], [span(h, float.window.row + 2, x, r - 2), h.frame.code_at(float.window.row + 2, r - 1)], "under option.icons ascii the mark is three dots ending on the last text cell")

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
  def self.row_has(h, row, x, c, code)
    k = 0
    while k < c
      return true if h.frame.code_at(row, x + k) == code
      k += 1
    end
    false
  end

  # The first row of the float whose cell at the joint plus 2 is the bar.
  def self.bar_row(h, float)
    row = float.window.row
    while row < float.window.row + float.window.height
      return row if h.frame.code_at(row, float.box_left + 2) == 0x258E
      row += 1
    end
    -1
  end

  def self.bar_col(h, row, float)
    h.frame.code_at(row, float.box_left + 2) == 0x258E ? float.box_left + 2 : -1
  end
end

EditorFinderPreviewCutTest.main if __FILE__ == $0
