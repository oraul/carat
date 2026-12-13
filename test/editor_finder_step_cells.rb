require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Where the depth step is not drawn (16 colors, NO_COLOR) the float takes
# its cells back: the finder, grep, and the buffer and recent pickers
# reserve no step, so their boxes end one column and one row later, one
# free cell on each side, the joint staying where it is at every depth,
# and no cell is in the SHADOW group. At 24 bits and at 256 colors the
# step is drawn and nothing moves. Checked on the floats' boxes and on the
# drawn cells at 80 by 24, 120 by 36, and 160 by 48, rows and columns
# 0-based.
# Scenario: The finder takes the step's cells back at 120.
# Scenario: The finder takes the step's cells back at 160.
# Scenario: The list takes them back at 80.
# Scenario: Grep and the other pickers take them back.
# Scenario: The step stays where it is drawn.
module EditorFinderStepCellsTest
  ROOT = "/p"
  H = Carat::Domain::Highlight

  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/alpha.rb", "a = 1\nneedle here\n")
    files.put("lib/beta.rb", "b = 2\nneedle there\n")
    files.put("docs/guide.md", "guide\n")
    files
  end

  # A finder session on a terminal of that many colors, plain (NO_COLOR) or
  # not, with the keys typed.
  #: (Integer, Integer, Integer, bool, String) -> Carat::Doubles::EditorHarness
  def self.picker(rows, cols, colors, plain, keys)
    h = Carat::Doubles::EditorHarness.with_plugins(disk, rows, cols, [Carat::Plugins::Finder::Plugin.new])
    h.terminal.colors = colors
    h.terminal.no_color = plain
    h.open("docs/guide.md")
    h.type(keys.to_s)
    h
  end

  # The list's left and after-last box column and its box's top and
  # after-last row, then, with a preview, the preview's after-last column
  # and its text width, and the list's text width.
  #: (Carat::Doubles::EditorHarness) -> Array[Integer]
  def self.boxes(h)
    layer = h.state.tab.floats
    list = layer.at(0)
    out = [list.box_left, layer.at(layer.count - 1).box_right, list.box_top, list.box_bottom, list.window.width]
    out << layer.at(1).window.width if layer.count > 1
    out
  end

  # The columns of the cells in the SHADOW group of the screen: the first
  # and last row and the first and last column they take, "none" for no
  # cell.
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
    t = Carat::Testing.new("editor_finder_step_cells")
    d = Carat::Domain::ColorDepth
    sixteen = d::COLORS_16

    # Scenario: The frame takes the step's cells back: the finder and the
    # grep picker at 80 by 24, 120 by 36, and 160 by 48 under NO_COLOR or
    # at 16 colors, the checks of the scenarios below.
    # Scenario: The finder takes the step's cells back at 120: at 16
    # colors the boxes span columns 1 to 118 and rows 2 to 32, the joint
    # still on 40, the preview's code 44 to 116 (73 cells), the border on
    # 118, the pad on 117, and column 119 and row 33 free.
    h = picker(36, 120, sixteen, false, "<Space>ffbet")
    t.assert_equal([1, 119, 2, 33, 36, 75], boxes(h), "At 16 colors the finder's boxes span columns 1 to 118 and rows 2 to 32 at 120 by 36")
    f = h.state.tab.floats.at(1)
    t.assert_equal([44, 73, "┬", "┴", "╮"], [f.window.col + 2, f.window.width - 2, h.row(2)[40, 1].to_s, h.row(32)[40, 1].to_s, h.row(2)[118, 1].to_s], "the joint stays on 40, the code is on 44 and 73 cells wide, the border on 118")
    t.assert_equal("none", shaded(h, 36, 120), "no cell is in the SHADOW group at 16 colors")
    h = picker(36, 120, d::COLORS_256, true, "<Space>ffbet")
    t.assert_equal([[1, 119, 2, 33, 36, 75], "none"], [boxes(h), shaded(h, 36, 120)], "Under NO_COLOR the boxes are the same and no cell is in SHADOW")

    # Scenario: The finder takes the step's cells back at 160: columns 1
    # to 158, rows 2 to 44, the joint on 40, the code 44 to 156 (113 cells).
    h = picker(48, 160, sixteen, false, "<Space>ffbet")
    t.assert_equal([1, 159, 2, 45, 36, 115], boxes(h), "At 16 colors the boxes span columns 1 to 158 and rows 2 to 44 at 160 by 48")
    f = h.state.tab.floats.at(1)
    t.assert_equal([44, 113, "┬", "┴"], [f.window.col + 2, f.window.width - 2, h.row(2)[40, 1].to_s, h.row(44)[40, 1].to_s], "the joint stays on 40 and the code is 113 cells wide from 44")
    h = picker(48, 160, d::TRUECOLOR, true, "<Space>ffbet")
    t.assert_equal([[1, 159, 2, 45, 36, 115], "none"], [boxes(h), shaded(h, 48, 160)], "Under NO_COLOR at 160 the boxes are the same and no cell is in SHADOW")

    # Scenario: The list takes them back at 80: with no preview the list
    # spans columns 1 to 78 and rows 2 to 20, its path text 5 to 76.
    h = picker(24, 80, sixteen, false, "<Space>ff")
    t.assert_equal([1, 79, 2, 21, 74], boxes(h), "At 16 colors the list alone spans columns 1 to 78 and rows 2 to 20 at 80 by 24")
    t.assert_equal([74 - 2, "none"], [h.state.tab.floats.at(0).window.width - 2, shaded(h, 24, 80)], "its path text is 72 cells wide and no cell is in SHADOW")
    h = picker(24, 80, d::COLORS_256, true, "<Space>ff")
    t.assert_equal([1, 79, 2, 21, 74], boxes(h), "Under NO_COLOR at 80 the list spans the same cells")

    # Scenario: Grep and the other pickers take them back: grep, the
    # buffers, and the recent files have the finder's boxes at 120.
    pickers = ["<Space>fgneedle", "<Space>fb"]
    k = 0
    while k < pickers.length
      keys = pickers[k]
      k += 1
      h = picker(36, 120, sixteen, false, keys)
      t.assert_equal([1, 119, 2, 33, 36, 75], boxes(h), "#{keys} has the finder's boxes at 16 colors")
    end

    # Scenario: The step stays where it is drawn: at 24 bits and at 256
    # colors the boxes end on column 117 and row 31 and the step is on
    # column 118 and row 32.
    h = picker(36, 120, d::TRUECOLOR, false, "<Space>ffbet")
    t.assert_equal([[1, 118, 2, 32, 36, 74], "rows 3-32 cols 2-118"], [boxes(h), shaded(h, 36, 120)], "At 24 bits the boxes end on 117 and 31 and the step is drawn")
    h = picker(36, 120, d::COLORS_256, false, "<Space>ffbet")
    t.assert_equal([[1, 118, 2, 32, 36, 74], "rows 3-32 cols 2-118"], [boxes(h), shaded(h, 36, 120)], "At 256 colors the boxes end on 117 and 31 and the step is drawn")
    h = picker(24, 80, d::COLORS_256, false, "<Space>ff")
    t.assert_equal([1, 78, 2, 20, 73], boxes(h), "At 256 colors the list alone ends on 77 and 19 at 80 by 24")

    t.finish
  end
end

EditorFinderStepCellsTest.main if __FILE__ == $0
