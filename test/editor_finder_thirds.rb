require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The finder's and the grep's list over a project of short paths keep the
# floor: its text width is 36 whatever the screen (34 path cells, since the
# keys in the bottom border run to b+38 and the joint cannot sit left of
# b+39), the joint on b + 36 + 3 and the preview the rest, the same on
# every key; test/editor_finder_wide.rb has the wider paths. Checked on the
# floats' boxes and on the drawn cells at 100 by 36, 120 by 36, and 160 by
# 48, 0-based.
# Scenario: The list takes its floor at 120.
# Scenario: A short project keeps the floor at 160.
# Scenario: The list never gets fewer than 34 path cells.
# Scenario: Grep and the other pickers share the joint.
# Scenario: A narrow screen has no preview.
# Scenario: The frame with no match keeps the joint.
# Scenario: Typing never moves the joint and a resize widens the preview.
module EditorFinderThirdsTest
  ROOT = "/p"
  SPACE = 32
  BAR = 0x258E

  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/alpha.rb", "a = 1\nneedle here\n")
    files.put("lib/beta.rb", "b = 2\nneedle there\n")
    files.put("docs/guide.md", "guide\n")
    files
  end

  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.picker(rows, cols, keys)
    h = Carat::Doubles::EditorHarness.with_plugins(disk, rows, cols, [Carat::Plugins::Finder::Plugin.new])
    h.open("docs/guide.md")
    h.type(keys.to_s)
    h
  end

  # The list float's left, text width, and after-last box column, then the
  # preview's left, text width, and after-last box column.
  #: (Carat::Doubles::EditorHarness) -> Array[Integer]
  def self.boxes(h)
    layer = h.state.tab.floats
    list = layer.at(0)
    out = [list.box_left, list.window.width, list.box_right]
    if layer.count > 1
      shown = layer.at(1)
      out << shown.box_left
      out << shown.window.width
      out << shown.box_right
    end
    out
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

  # The glyphs on a column from row from to row to, one string.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> String
  def self.column(h, col, from, to)
    out = +""
    r = from
    while r <= to
      out << h.frame.row_text(r)[col, 1].to_s
      r += 1
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_finder_thirds")

    # Scenario: The list takes its floor at 120: wL is 36, the
    # list's box from 1 to 40, the joint on 40, the preview's text 74 wide
    # (72 code cells), its right border on 117.
    h = picker(36, 120, "<Space>ffbet")
    t.assert_equal([1, 36, 41, 40, 74, 118], boxes(h), "At 120 the list is 36 wide from column 1 and the preview shares column 40 and ends before 118")
    t.assert_equal(["┬", "┴", "│" * 28], [h.row(2)[40, 1].to_s, h.row(31)[40, 1].to_s, column(h, 40, 3, 30)], "the joint is on column 40, tees on rows 2 and 31 and one bar on every row between")
    t.assert_equal([BAR, SPACE, "lib/beta.rb"], [h.frame.code_at(4, 3), h.frame.code_at(4, 4), span(h, 4, 5, 15)], "the bar on 3, a space, the path text from 5")
    t.assert_equal("┬ lib/beta.rb ", span(h, 2, 40, 53), "the preview's title stands on 42")
    t.assert_equal("╮", h.row(2)[117, 1].to_s, "the preview's right border is on 117")
    f = h.state.tab.floats.at(1)
    t.assert_equal([44, 72], [f.window.col + 2, f.window.width - 2], "the preview's code is on 44 and 72 cells wide")

    # Scenario: A short project keeps the floor at 160: the list from 1,
    # wL 36, the joint on 40, the preview's code 44 to 155, 112 cells.
    h = picker(48, 160, "<Space>ffbet")
    t.assert_equal([1, 36, 41, 40, 114, 158], boxes(h), "At 160 the list is 36 wide from column 1 and the joint is on 40")
    t.assert_equal(["lib/beta.rb", "┬", "┴"], [span(h, 4, 5, 15), h.row(2)[40, 1].to_s, h.row(43)[40, 1].to_s], "the path text starts on 5 and the tees are on 40")
    f = h.state.tab.floats.at(1)
    t.assert_equal([44, 112], [f.window.col + 2, f.window.width - 2], "the preview's code is on 44 and 112 cells wide")

    # Scenario: The list never gets fewer than 34 path cells: at 100 by
    # 36 the room gives a third of 30, the floor of 36 stands, the joint
    # on 40 and the code 52 cells.
    h = picker(36, 100, "<Space>ffbet")
    t.assert_equal([1, 36, 41, 40, 54, 98], boxes(h), "At 100 the list keeps its floor of 36 and the joint is on 40")
    f = h.state.tab.floats.at(1)
    t.assert_equal([44, 52], [f.window.col + 2, f.window.width - 2], "the preview's code is on 44 and 52 cells wide at 100")

    # Scenario: Grep and the other pickers share the joint: grep, the
    # buffers, and the recent files have the finder's boxes at 120 and 160.
    pickers = ["<Space>fgneedle", "<Space>fb"]
    k = 0
    while k < pickers.length
      keys = pickers[k]
      k += 1
      h = picker(36, 120, keys)
      t.assert_equal([1, 36, 41, 40, 74, 118], boxes(h), "#{keys} has the finder's boxes at 120")
      h = picker(48, 160, keys)
      t.assert_equal([1, 36, 41, 40, 114, 158], boxes(h), "#{keys} has the finder's boxes at 160")
    end

    # Scenario: A narrow screen has no preview: at 99 columns and at 80
    # by 24 the list is alone and as wide as it was, its path text from 5.
    h = picker(36, 99, "<Space>ffbet")
    t.assert_equal([1, 92, 97], boxes(h), "At 99 columns the list is alone")
    h = picker(24, 80, "<Space>ffbet")
    t.assert_equal([[1, 73, 78], "lib/beta.rb"], [boxes(h), span(h, 4, 5, 15)], "At 80 by 24 the list is alone, its path text from 5")

    # Scenario: The frame with no match keeps the joint: the tees on 40 and
    # the frame from column 1 to 117 at 120 by 36.
    h = picker(36, 120, "<Space>ffzzz")
    t.assert_equal([[1, 36, 41, 40, 74, 118], "┬", "┴", "╮"], [boxes(h), h.row(2)[40, 1].to_s, h.row(31)[40, 1].to_s, h.row(2)[117, 1].to_s], "A frame with no match keeps its joint on 40 and its width")

    # Scenario: Typing never moves the joint and a resize widens the preview:
    # a query that matches one file, many, none, and grep's count leave the
    # boxes as they were; 120 to 160 keeps the joint on 40.
    h = picker(36, 120, "<Space>ff")
    before = boxes(h)
    typed = ["b", "e", "t", "<BS>", "z", "<BS><BS><BS>"]
    k = 0
    while k < typed.length
      h.type(typed[k])
      t.assert_equal(before, boxes(h), "typing #{typed[k]} leaves the boxes as they were")
      k += 1
    end
    h = picker(36, 120, "<Space>fg")
    before = boxes(h)
    typed = ["n", "e", "e", "d", "z"]
    k = 0
    while k < typed.length
      h.type(typed[k])
      t.assert_equal(before, boxes(h), "typing #{typed[k]} in grep leaves the boxes as they were")
      k += 1
    end
    h = picker(36, 120, "<Space>ffbet")
    h.resize(48, 160)
    t.assert_equal([1, 36, 41, 40, 114, 158], boxes(h), "A resize from 120 to 160 keeps the joint on 40 and widens the preview")

    t.finish
  end
end

EditorFinderThirdsTest.main if __FILE__ == $0
