require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The finder's and the grep's preview floats open with wrap: a line longer
# than the preview's text room goes on further rows, each starting with a
# faint hooked arrow and a space in the mark column (j+2, j+3), its text
# on the text column (j+4) after the hang, min(the line's indent, 24,
# room/2); a row breaks after the last space or one of `, ( .` within its
# last 16 cells, else at the last text cell; nothing is cut sideways and no
# preview row ends in an ellipsis. The grep preview's bar stays on its
# line's first row and its centring counts rows, so the hit's first row is
# the one centred, clamped at the file's ends. Checked on the drawn cells
# at 120 by 36, 160 by 48, and 200 by 50 over a project whose widest path
# is 92 cells, rows and columns 0-based.
# Scenario: A long preview line wraps at 120, 160, and 200.
# Scenario: A continuation hangs by the line's indent, at most 24.
# Scenario: A line breaks after a space within its last 16 cells.
# Scenario: No preview row ends in an ellipsis.
# Scenario: The mark is faint, plain under NO_COLOR, and > under ascii.
# Scenario: The grep preview keeps its bar on the first row of a wrapped hit.
# Scenario: The grep preview centres the hit's first row.
# Scenario: The grep preview is clamped at the file's ends with wrapped rows.
module EditorFinderPreviewWrapTest
  D = Carat::Domain
  ROOT = "/p"
  SPACE = 32
  ARROW = 0x21AA
  BAR = 0x258E
  ELLIPSIS = 0x2026
  DIM = D::Highlight::MESSAGE_DIM + D::Highlight::FLOAT_LAYER

  # A path of that many cells under lib/zlong, so the joint stands where
  # the page's rows put it.
  #: (Integer) -> String
  def self.long_path(cells)
    "lib/zlong/" + ("d" * (cells - 13)) + ".rb"
  end

  # lib/wrap.rb: a short line, a line of four spaces and 100 a, 60 x then a
  # space and 30 y, a z, and a line of 40 spaces and 80 b.
  #: () -> String
  def self.wrap_text
    "# short\n" + "    " + "a" * 100 + "\n" + "x" * 60 + " " + "y" * 30 + "\nz\n" + " " * 40 + "b" * 80 + "\n"
  end

  # lib/g.rb: 60 lines "line N", the line at hit holding needle and 114 x
  # (120 cells), and the lines at long (a first and a last, inclusive)
  # 120 cells too.
  #: (Integer, Integer, Integer) -> String
  def self.grep_text(hit, from, to)
    out = +""
    n = 1
    while n <= 60
      if n == hit
        out << "needle" + "x" * 114 + "\n"
      elsif n >= from && n <= to
        out << "p#{n}" + "w" * 116 + "\n"
      else
        out << "line #{n}\n"
      end
      n += 1
    end
    out
  end

  #: (String, String) -> Carat::Doubles::MemoryFiles
  def self.files(wrap, grep)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/wrap.rb", wrap)
    files.put("lib/g.rb", grep)
    files.put("docs/guide.md", "guide\n")
    files.put(long_path(92), "x\n")
    files
  end

  # A finder session at rows by cols with the configuration lines, plain
  # (NO_COLOR) or not, the keys typed.
  #: (Carat::Doubles::MemoryFiles, Integer, Integer, String, bool, String) -> Carat::Doubles::EditorHarness
  def self.picker(files, rows, cols, lines, plain, keys)
    config = Carat::Doubles::FixedConfig.with(lines.to_s)
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows, cols: cols, plugins: [Carat::Plugins::Finder::Plugin.new])
    h.terminal.no_color = plain
    h.open("docs/guide.md")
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

  # Whether any cell of the preview's text rows holds an ellipsis.
  #: (Carat::Doubles::EditorHarness, Carat::Domain::FloatWindow) -> bool
  def self.ellipsis?(h, float)
    r = float.window.row
    while r < float.window.row + float.window.height
      c = float.window.col
      while c < float.window.col + float.window.width
        return true if h.frame.code_at(r, c) == ELLIPSIS
        c += 1
      end
      r += 1
    end
    false
  end

  # The mark column's two cells of a row as its arrow, a space.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> bool
  def self.marked?(h, row, col)
    h.frame.code_at(row, col) == ARROW && h.frame.code_at(row, col + 1) == SPACE
  end

  # The first row of the preview whose cell at the mark column is the bar.
  #: (Carat::Doubles::EditorHarness, Carat::Domain::FloatWindow) -> Integer
  def self.bar_row(h, float)
    r = float.window.row
    while r < float.window.row + float.window.height
      return r if h.frame.code_at(r, float.window.col) == BAR
      r += 1
    end
    -1
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_finder_preview_wrap")
    disk = files(wrap_text, "needle\n")

    # Scenario: A long preview line wraps at 120, 160, and 200: lib/wrap.rb
    # under the preview of 72, 80, and 94 text cells.
    h = picker(disk, 36, 120, "", false, "<Space>ffwrap")
    float = preview(h)
    r = float.window.row
    t.assert_equal([3, 42, 44], [r, float.window.col, float.window.col + 2], "At 120 the preview's rows start on 3, its mark column on 42, its text on 44")
    t.assert_equal("# short", span(h, r, 44, 50), "At 120 a short line is whole")
    t.assert_equal(["    " + "a" * 68, SPACE], [span(h, r + 1, 44, 115), h.frame.code_at(r + 1, 116)], "At 120 the first row of the long line fills the room, four spaces and 68 a")
    t.assert_equal([true, "    " + "a" * 32 + " "], [marked?(h, r + 2, 42), span(h, r + 2, 44, 80)], "At 120 the next row has the mark and the hang of 4, 32 a on 48 to 79")
    t.assert_equal(["x" * 60 + " ", SPACE], [span(h, r + 3, 44, 104), h.frame.code_at(r + 3, 105)], "At 120 a line breaks after the space inside the last 16 cells")
    t.assert_equal([true, "y" * 30], [marked?(h, r + 4, 42), span(h, r + 4, 44, 73)], "At 120 the rest of it follows on the next row")
    t.assert_equal([false, "z"], [marked?(h, r + 5, 42), span(h, r + 5, 44, 44)], "At 120 the next line has no mark")
    h = picker(disk, 48, 160, "", false, "<Space>ffwrap")
    float = preview(h)
    r = float.window.row
    t.assert_equal([74, 76], [float.window.col, float.window.col + 2], "At 160 the mark column is on 74 and the text on 76")
    t.assert_equal("    " + "a" * 76, span(h, r + 1, 76, 155), "At 160 the first row holds four spaces and 76 a")
    t.assert_equal([true, "    " + "a" * 24], [marked?(h, r + 2, 74), span(h, r + 2, 76, 103)], "At 160 the next row has the mark and 24 a on 80 to 103")
    t.assert_equal("x" * 60 + " " + "y" * 19, span(h, r + 3, 76, 155), "At 160 no break is in the last 16 cells, so the row ends at the last text cell")
    t.assert_equal([true, "y" * 11], [marked?(h, r + 4, 74), span(h, r + 4, 76, 86)], "At 160 the 11 y follow on the next row")
    h = picker(disk, 50, 200, "", false, "<Space>ffwrap")
    float = preview(h)
    r = float.window.row
    t.assert_equal([100, 102], [float.window.col, float.window.col + 2], "At 200 the mark column is on 100 and the text on 102")
    t.assert_equal("    " + "a" * 90, span(h, r + 1, 102, 195), "At 200 the long line's first row holds four spaces and 90 a")
    t.assert_equal([true, "a" * 10], [marked?(h, r + 2, 100), span(h, r + 2, 106, 115)], "At 200 the long line has a second row with 10 a on 106 to 115")
    t.assert_equal([false, "x" * 60 + " " + "y" * 30], [marked?(h, r + 3, 100), span(h, r + 3, 102, 192)], "At 200 the line of 91 cells stays on one row with no mark")

    # Scenario: A continuation hangs by the line's indent, at most 24: the
    # line of 40 spaces and 80 b hangs 24 at 120 and at 160.
    h = picker(disk, 36, 120, "", false, "<Space>ffwrap")
    float = preview(h)
    r = float.window.row
    t.assert_equal([" " * 40 + "b" * 32, true, "b" * 48], [span(h, r + 6, 44, 115), marked?(h, r + 7, 42), span(h, r + 7, 68, 115)], "At 120 a line indented 40 hangs 24, its rest on 68 to 115")
    t.assert_equal(" " * 24, span(h, r + 7, 44, 67), "At 120 the hang is blank")
    h = picker(disk, 48, 160, "", false, "<Space>ffwrap")
    float = preview(h)
    r = float.window.row
    t.assert_equal([false, true, "b" * 40], [marked?(h, r + 6, 74), marked?(h, r + 7, 74), span(h, r + 7, 100, 139)], "At 160 a line indented 40 hangs 24, 40 b on 100 to 139")

    # Scenario: No preview row ends in an ellipsis.
    h = picker(disk, 36, 120, "", false, "<Space>ffwrap")
    t.assert_equal(false, ellipsis?(h, preview(h)), "No preview row ends in an ellipsis at 120")
    h = picker(disk, 48, 160, "", false, "<Space>ffwrap")
    t.assert_equal(false, ellipsis?(h, preview(h)), "No preview row ends in an ellipsis at 160")

    # Scenario: The mark is faint, plain under NO_COLOR, and > under ascii.
    h = picker(disk, 36, 120, "", false, "<Space>ffwrap")
    r = preview(h).window.row
    t.assert_equal([DIM, ARROW], [h.frame.hl_at(r + 2, 42), h.frame.code_at(r + 2, 42)], "The mark is the faint hooked arrow on the float layer")
    h = picker(disk, 36, 120, "", true, "<Space>ffwrap")
    r = preview(h).window.row
    t.assert_equal([D::Highlight::NORMAL_FLOAT, ARROW], [h.frame.hl_at(r + 2, 42), h.frame.code_at(r + 2, 42)], "Under NO_COLOR the mark is the plain glyph")
    h = picker(disk, 36, 120, "option.icons ascii\n", false, "<Space>ffwrap")
    r = preview(h).window.row
    t.assert_equal(62, h.frame.code_at(r + 2, 42), "Under option.icons ascii the mark is >")

    # Scenario: The grep preview keeps its bar on the first row of a wrapped
    # hit: line 30 of 120 cells, its first row on the bar, the second on the
    # mark, and the centring counts rows so that first row is the 15th.
    h = picker(files(wrap_text, grep_text(30, 0, 0)), 36, 120, "", false, "<Space>fgneedle")
    float = preview(h)
    r = float.window.row
    t.assert_equal([r + 14, true, "needle" + "x" * 66], [bar_row(h, float), marked?(h, r + 15, 42), span(h, r + 14, 44, 115)], "The grep preview keeps its bar on the first row of a wrapped hit, the rest on a row with the mark")
    t.assert_equal(["line 16", "x" * 48], [span(h, r, 44, 50), span(h, r + 15, 44, 91)], "The grep preview starts on line 16 and the hit's second row holds the rest")

    # Scenario: The grep preview centres the hit's first row: with the seven
    # lines before the hit wrapped on two rows, its first row is still the
    # 15th.
    h = picker(files(wrap_text, grep_text(30, 23, 29)), 36, 120, "", false, "<Space>fgneedle")
    float = preview(h)
    r = float.window.row
    t.assert_equal([r + 14, "p23"], [bar_row(h, float), span(h, r, 44, 46)], "The grep preview counts rows: seven wrapped lines before the hit, its first row still the 15th")

    # Scenario: The grep preview is clamped at the file's ends with wrapped
    # rows: a wrapped hit at line 3 starts the window on line 1, one at line
    # 58 ends it on line 60.
    h = picker(files(wrap_text, grep_text(3, 0, 0)), 36, 120, "", false, "<Space>fgneedle")
    float = preview(h)
    r = float.window.row
    t.assert_equal([r + 2, "line 1"], [bar_row(h, float), span(h, r, 44, 49)], "A wrapped hit at line 3 starts the window on line 1, its first row the third")
    h = picker(files(wrap_text, grep_text(58, 0, 0)), 36, 120, "", false, "<Space>fgneedle")
    float = preview(h)
    r = float.window.row
    t.assert_equal([r + 24, "line 34", "line 60"], [bar_row(h, float), span(h, r, 44, 50), span(h, r + 27, 44, 50)], "A wrapped hit at line 58 ends the window on line 60 on its last row")

    t.finish
  end
end

EditorFinderPreviewWrapTest.main if __FILE__ == $0
