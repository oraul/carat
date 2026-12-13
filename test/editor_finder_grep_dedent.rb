require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A grep preview hides the indent its shown rows share, keeping its bar
# column and space (the joint plus 2 and plus 3), so its least indented row
# starts on the joint plus 4 and every relative indent stays; an empty row
# does not count. Checked on the drawn cells at 120 by 36 and 160 by 48, the
# columns read from the preview's float, so a change of the split moves
# nothing here.
# Scenario: A grep preview hides the indent its rows share.
# Scenario: A relative indent stays.
# Scenario: A preview with an unindented row shifts nothing.
# Scenario: The dedent follows the highlight.
# Scenario: Enter opens the hit at its real line and column.
# Scenario: No preview under 100 columns.
module EditorFinderGrepDedentTest
  ROOT = "/p"
  SPACE = 32
  BAR = 0x258E
  MARK = 0x2026

  # lib/deep.rb: 60 lines, line N eight spaces and "vN = N", but line 20
  # (the hit), line 25 (empty), line 30 (ten spaces) and line 32 (eight
  # spaces and a hundred cells of text); at flat, line 10 is "module X".
  #: (bool) -> String
  def self.deep(flat)
    out = +""
    n = 1
    while n <= 60
      if n == 20
        out << "        preview_title = 1\n"
      elsif n == 25
        out << "\n"
      elsif n == 30
        out << "          deeper = 30\n"
      elsif n == 32
        out << "        " + "long_name_" * 10 + "\n"
      elsif n == 10 && flat
        out << "module X\n"
      else
        out << "        v#{n} = #{n}\n"
      end
      n += 1
    end
    out
  end

  #: (Integer, Integer, bool, String) -> Carat::Doubles::EditorHarness
  def self.picker(rows, cols, flat, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/deep.rb", deep(flat))
    files.put("lib/zshallow.rb", "module Y\n  preview_title = 2\n")
    files.put("docs/guide.md", "guide\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, rows, cols, [Carat::Plugins::Finder::Plugin.new])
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
  # once.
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

  # Whether the cells from col from to col to of the row are all blank.
  #: (untyped, untyped, untyped, untyped) -> bool # a table value is mixed
  def self.blank?(h, row, from, to)
    c = from
    while c <= to
      return false if h.frame.code_at(row, c) != SPACE
      c += 1
    end
    true
  end

  # The cells line n of lib/deep.rb starts after the joint plus 4: its
  # indent less the shared one, which is 8 cells, none when the file has
  # its unindented line 10 (flat) in the window.
  #: (Integer, bool) -> Integer
  def self.offset(n, flat)
    return 0 if flat && n == 10
    own = n == 30 ? 10 : 8
    flat ? own : own - 8
  end

  #: (Integer, bool) -> String
  def self.text_of(n, flat)
    return "preview_title = 1" if n == 20
    return "deeper = 30" if n == 30
    return "module X" if n == 10 && flat
    "v#{n} = #{n}"
  end

  # The checks of one screen: top is the line shown on the float's first
  # row, last the last one shown. Each row's cells from the joint plus 2 to
  # the last text cell are read whole, trailing blanks dropped, and held
  # against the bar, the space, the blanks of the relative indent, and the
  # text, cut at the last text cell with the mark when it does not fit.
  #: (Carat::Testing, Carat::Doubles::EditorHarness, Integer, Integer, bool, String) -> void
  def self.rows_of(t, h, top, last, flat, label)
    float = preview(h)
    j = float.box_left
    r = float.box_right - 1
    c = float.window.width - 2
    first = float.window.row
    want = []
    got = []
    n = top
    row = first
    while n <= last
      gap = offset(n, flat)
      text = n == 25 ? "" : text_of(n, flat)
      rest = ""
      if n == 32
        text = "long_name_" * 10
        room = c - gap
        if text.length > room
          rest = text[room, text.length - room].to_s
          text = text[0, room].to_s
        end
      end
      line = (n == 20 ? "▎" : " ") + " " + " " * gap + text
      want << line.rstrip
      got << span(h, row, j + 2, r - 2).rstrip
      row += 1
      unless rest.empty?
        want << ("↪ " + " " * gap + rest).rstrip
        got << span(h, row, j + 2, r - 2).rstrip
        row += 1
      end
      n += 1
    end
    t.assert_equal(want.join("\n"), got.join("\n"), "The rows of lines #{top} to #{last} start after the indent they do not share, #{label}")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_finder_grep_dedent")

    # Scenario: A grep preview hides the indent its rows share: every row
    # but the hit's relative indent starts on the joint plus 4; the shown
    # window is lines 6 to 32 at 120 by 36 (line 32, 100 cells, wraps on two rows) and 1 to 40 at 160 by 48.
    # Scenario: A relative indent stays: line 30 starts two cells in.
    h = picker(36, 120, false, "<Space>fgpreview_title")
    rows_of(t, h, 6, 32, false, "at 120")
    h = picker(48, 160, false, "<Space>fgpreview_title")
    rows_of(t, h, 1, 40, false, "at 160")

    # Scenario: A preview with an unindented row shifts nothing.
    h = picker(36, 120, true, "<Space>fgpreview_title")
    rows_of(t, h, 6, 32, true, "with an unindented row at 120")
    h = picker(48, 160, true, "<Space>fgpreview_title")
    rows_of(t, h, 1, 40, true, "with an unindented row at 160")

    # Scenario: The dedent follows the highlight: the first hit's window
    # shares eight cells and hides them, the second hit's, in a file with
    # an unindented first row, shares none, and back again.
    h = picker(36, 120, false, "<Space>fgpreview_title<C-n>")
    float = preview(h)
    j = float.box_left
    t.assert_equal(["module Y", "preview_title = 2"], [span(h, float.window.row, j + 4, j + 11), span(h, float.window.row + 1, j + 6, j + 22)], "the second hit's window keeps its own indent")
    h.type("<C-p>")
    float = preview(h)
    j = float.box_left
    t.assert_equal("preview_title = 1", span(h, float.window.row + 14, j + 4, j + 20), "back on the first hit its rows' shared indent is hidden again")

    # Scenario: Enter opens the hit at its real line and column.
    h = picker(36, 120, false, "<Space>fgpreview_title<CR>")
    c = h.cursor
    t.assert_equal([h.buffer.path.to_s, c[0], c[1]], ["lib/deep.rb", 19, 8], "Enter opens the hit at its real line and column")

    # Scenario: No preview under 100 columns.
    h = picker(24, 80, false, "<Space>fgpreview_title")
    t.assert_equal(1, h.state.tab.floats.count, "at 80 by 24 the list is alone")

    t.finish
  end
end

EditorFinderGrepDedentTest.main if __FILE__ == $0
