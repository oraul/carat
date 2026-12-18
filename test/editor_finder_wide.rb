require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The finder's and the grep's float spans the screen, w = cols - 2 from
# column 1, with today's rows (the top border on row 2, the bottom border on
# rows - 5, the depth step on column cols - 2 and row rows - 4), and the list
# beside a preview is as wide as the widest path of the listing read when
# the picker opens: wL = clamp(P + 2, 36, min(I - 82, I/2)), I = cols - 10,
# the floor of 36 winning where the minimum is under it, so the joint on
# left + wL + 3 never moves while typing and the preview keeps at least 80
# text cells where the screen has them. Checked on the floats' boxes and on
# the drawn cells at 80 by 24, 100 by 30, 120 by 36, 160 by 48, and 200 by
# 50, rows and columns 0-based.
# Scenario: The float spans the screen at 120, 160, and 200.
# Scenario: The list is as wide as the widest path.
# Scenario: The list keeps its floor of 36.
# Scenario: A narrow screen keeps its list.
# Scenario: The wide frame takes the step's cells back.
# Scenario: Grep and the other pickers share the wide joint.
# Scenario: Typing never moves the wide joint and a resize does.
# Scenario: A path is cut with the new width of the list.
module EditorFinderWideTest
  ROOT = "/p"
  H = Carat::Domain::Highlight

  # A project whose widest path is cells wide: "lib/zlong/", the letter d,
  # and ".rb".
  #: (Integer) -> String
  def self.long_path(cells)
    "lib/zlong/" + ("d" * (cells - 13)) + ".rb"
  end

  #: (Integer) -> Carat::Doubles::MemoryFiles
  def self.disk(widest)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/alpha.rb", "a = 1\nneedle here\n")
    files.put("lib/beta.rb", "b = 2\nneedle there\n")
    files.put("docs/guide.md", "guide\n")
    files.put(long_path(widest), "needle long\n")
    files
  end

  # A finder session on a terminal of that many colors, plain (NO_COLOR) or
  # not, over a project whose widest path is that many cells, with the keys
  # typed.
  #: (Integer, Integer, Integer, bool, Integer, String) -> Carat::Doubles::EditorHarness
  def self.picker(rows, cols, colors, plain, widest, keys)
    h = Carat::Doubles::EditorHarness.with_plugins(disk(widest), rows, cols, [Carat::Plugins::Finder::Plugin.new])
    h.terminal.colors = colors
    h.terminal.no_color = plain
    h.open("docs/guide.md")
    h.type(keys.to_s)
    h
  end

  # The list float's left, text width, after-last box column, top row, and
  # after-last row, then with a preview its left, text width, and after-last
  # box column.
  #: (Carat::Doubles::EditorHarness) -> Array[Integer]
  def self.boxes(h)
    layer = h.state.tab.floats
    list = layer.at(0)
    out = [list.box_left, list.window.width, list.box_right, list.box_top, list.box_bottom]
    if layer.count > 1
      shown = layer.at(1)
      out << shown.box_left
      out << shown.window.width
      out << shown.box_right
    end
    out
  end

  # The list rows a box shows: its rows less the two borders and the query.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.list_rows(h)
    list = h.state.tab.floats.at(0)
    list.box_bottom - list.box_top - 3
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

  # The first and last row and the first and last column of the cells in
  # the SHADOW group of the screen, "none" for no cell.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> String
  def self.shaded(h, rows, cols)
    n = 0
    top = rows
    bottom = -1
    left = cols
    right = -1
    r = 0
    while r < rows
      c = 0
      while c < cols
        if H.base(h.frame.hl_at(r, c)) == H::SHADOW
          n += 1
          top = r if r < top
          bottom = r if r > bottom
          left = c if c < left
          right = c if c > right
        end
        c += 1
      end
      r += 1
    end
    n == 0 ? "none" : "rows #{top}-#{bottom} cols #{left}-#{right}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_finder_wide")
    d = Carat::Domain::ColorDepth
    bits = d::TRUECOLOR

    # Scenario: The float spans the screen at 120, 160, and 200: the frame
    # runs from column 1 to cols - 3 with the step on cols - 2, the top
    # border on row 2, the bottom border on rows - 5 and the step row on
    # rows - 4, with a project whose widest path is 92 cells.
    h = picker(36, 120, bits, false, 92, "<Space>ff")
    t.assert_equal([1, 36, 41, 2, 32, 40, 74, 118], boxes(h), "At 120 by 36 the frame spans columns 1 to 117 with the joint on 40")
    t.assert_equal([27, "rows 3-32 cols 2-118", "╭", "╰"], [list_rows(h), shaded(h, 36, 120), h.row(2)[1, 1].to_s, h.row(31)[1, 1].to_s], "At 120 by 36 the rows are 2 to 31, 27 list rows, the step on 118 and row 32")
    h = picker(48, 160, bits, false, 92, "<Space>ff")
    t.assert_equal([1, 68, 73, 2, 44, 72, 82, 158], boxes(h), "At 160 by 48 the frame spans columns 1 to 157 with the joint on 72")
    t.assert_equal([39, "rows 3-44 cols 2-158", "╭", "╰"], [list_rows(h), shaded(h, 48, 160), h.row(2)[1, 1].to_s, h.row(43)[1, 1].to_s], "At 160 by 48 the rows are 2 to 43, 39 list rows, the step on 158 and row 44")
    h = picker(50, 200, bits, false, 92, "<Space>ff")
    t.assert_equal([1, 94, 99, 2, 46, 98, 96, 198], boxes(h), "At 200 by 50 the frame spans columns 1 to 197 with the joint on 98")
    t.assert_equal([41, "rows 3-46 cols 2-198", "╭", "╰"], [list_rows(h), shaded(h, 50, 200), h.row(2)[1, 1].to_s, h.row(45)[1, 1].to_s], "At 200 by 50 the rows are 2 to 45, 41 list rows, the step on 198 and row 46")

    # Scenario: The list is as wide as the widest path: with a widest
    # path of 50 cells the joint is on 40 at 120, on 56 at 160 (the preview's
    # text from 60 to 155), and on 56 at 200 (60 to 195).
    h = picker(36, 120, bits, false, 50, "<Space>ff")
    t.assert_equal([1, 36, 41, 2, 32, 40, 74, 118], boxes(h), "With a 50-cell path the joint stays on 40 at 120")
    h = picker(48, 160, bits, false, 50, "<Space>ff")
    t.assert_equal([1, 52, 57, 2, 44, 56, 98, 158], boxes(h), "With a 50-cell path the joint is on 56 at 160 and the preview's text runs 60 to 155")
    h = picker(50, 200, bits, false, 50, "<Space>ff")
    t.assert_equal([1, 52, 57, 2, 46, 56, 138, 198], boxes(h), "With a 50-cell path the joint is on 56 at 200 and the preview's text runs 60 to 195")

    # Scenario: The list keeps its floor of 36: with a widest path of 20
    # cells the joint is on 40 at every size and the preview's text runs
    # from 44 to cols - 5.
    h = picker(36, 120, bits, false, 20, "<Space>ff")
    t.assert_equal([1, 36, 41, 2, 32, 40, 74, 118], boxes(h), "With a 20-cell path the joint is on 40 at 120")
    h = picker(48, 160, bits, false, 20, "<Space>ff")
    t.assert_equal([1, 36, 41, 2, 44, 40, 114, 158], boxes(h), "With a 20-cell path the joint is on 40 at 160 and the preview's text runs 44 to 155")
    h = picker(50, 200, bits, false, 20, "<Space>ff")
    t.assert_equal([1, 36, 41, 2, 46, 40, 154, 198], boxes(h), "With a 20-cell path the joint is on 40 at 200 and the preview's text runs 44 to 195")

    # Scenario: A narrow screen keeps its list: at 100 by 30 the joint is
    # on 40 and the preview's text runs 44 to 95; at 80 by 24 there is no
    # preview, the list spans 1 to 77 and rows 2 to 19.
    h = picker(30, 100, bits, false, 92, "<Space>ff")
    t.assert_equal([1, 36, 41, 2, 26, 40, 54, 98], boxes(h), "At 100 by 30 the joint is on 40 and the preview's text runs 44 to 95")
    h = picker(24, 80, bits, false, 92, "<Space>ff")
    t.assert_equal([[1, 73, 78, 2, 20], 15, "rows 3-20 cols 2-78"], [boxes(h), list_rows(h), shaded(h, 24, 80)], "At 80 by 24 the list is alone, 15 rows, the step on 78 and row 20")

    # Scenario: The wide frame takes the step's cells back: at 16 colors
    # and under NO_COLOR the right border is on cols - 2, the preview one
    # cell wider, the joint where it was.
    h = picker(48, 160, d::COLORS_16, false, 92, "<Space>ff")
    t.assert_equal([[1, 68, 73, 2, 45, 72, 83, 159], "none"], [boxes(h), shaded(h, 48, 160)], "At 16 colors the frame ends on column 158 and the joint stays on 72")
    h = picker(48, 160, d::COLORS_256, true, 92, "<Space>ff")
    t.assert_equal([[1, 68, 73, 2, 45, 72, 83, 159], "none"], [boxes(h), shaded(h, 48, 160)], "Under NO_COLOR the frame ends on column 158 and the joint stays on 72")

    # Scenario: Grep and the other pickers share the wide joint: grep, the
    # buffers, and the recent files have the finder's boxes at 120, 160,
    # and 200 over the same project.
    pickers = ["<Space>fgneedle", "<Space>fb"]
    k = 0
    while k < pickers.length
      keys = pickers[k]
      k += 1
      h = picker(36, 120, bits, false, 92, keys)
      t.assert_equal([1, 36, 41, 2, 32, 40, 74, 118], boxes(h), "#{keys} has the finder's boxes at 120")
      h = picker(48, 160, bits, false, 92, keys)
      expect = keys == "<Space>fb" ? [1, 36, 41, 2, 44, 40, 114, 158] : [1, 68, 73, 2, 44, 72, 82, 158]
      t.assert_equal(expect, boxes(h), "#{keys} has its joint at 160")
      h = picker(50, 200, bits, false, 92, keys)
      expect = keys == "<Space>fb" ? [1, 36, 41, 2, 46, 40, 154, 198] : [1, 94, 99, 2, 46, 98, 96, 198]
      t.assert_equal(expect, boxes(h), "#{keys} has its joint at 200")
    end

    # Scenario: Typing never moves the wide joint and a resize does: a
    # query that leaves short paths, one match, or none leaves the boxes as
    # they were at 160; a resize to 200 moves the joint from 72 to 98.
    h = picker(48, 160, bits, false, 92, "<Space>ff")
    before = boxes(h)
    typed = ["a", "l", "p", "<BS><BS><BS>", "z", "z", "z", "<BS><BS><BS>", "q", "q", "<BS><BS>"]
    k = 0
    while k < typed.length
      h.type(typed[k])
      t.assert_equal(before, boxes(h), "typing #{typed[k]} leaves the boxes as they were")
      k += 1
    end
    h = picker(48, 160, bits, false, 92, "<Space>fg")
    before = boxes(h)
    typed = ["n", "e", "e", "d", "z"]
    k = 0
    while k < typed.length
      h.type(typed[k])
      t.assert_equal(before, boxes(h), "typing #{typed[k]} in grep leaves the boxes as they were")
      k += 1
    end
    h = picker(48, 160, bits, false, 92, "<Space>ffalpha")
    h.resize(50, 200)
    t.assert_equal([1, 94, 99, 2, 46, 98, 96, 198], boxes(h), "A resize from 160 to 200 moves the joint from 72 to 98")

    # Scenario: A path is cut with the new width of the list: the 92-cell
    # path shows its last 33 cells after the dim mark at 120 (text 5 to
    # 38), its last 65 at 160 (5 to 70), and whole at 200 (5 to 96).
    long = long_path(92)
    h = picker(36, 120, bits, false, 92, "<Space>ffzlong")
    t.assert_equal("…" + long[long.length - 33, 33].to_s, span(h, 4, 5, 38), "At 120 the path is cut from the left on 5 to 38")
    h = picker(48, 160, bits, false, 92, "<Space>ffzlong")
    t.assert_equal("…" + long[long.length - 65, 65].to_s, span(h, 4, 5, 70), "At 160 the path is cut from the left on 5 to 70")
    h = picker(50, 200, bits, false, 92, "<Space>ffzlong")
    t.assert_equal(long, span(h, 4, 5, 96), "At 200 the 92-cell path shows whole on 5 to 96")

    t.finish
  end
end

EditorFinderWideTest.main if __FILE__ == $0
