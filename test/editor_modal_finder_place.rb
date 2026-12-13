require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The finder and the grep picker are modal floats with one place on every
# screen (docs/design.md section 9): the top border on row 2, the bottom
# border on rows - 4 so a dimmed code row is free above and below, the box
# cols - 2 wide from column 1. Checked on the drawn boxes
# at 80 by 24, 120 by 36, 160 by 48, and 200 by 50, rows and columns
# 0-based.
# Scenario: The finder stands on row 2 at every size.
module EditorModalFinderPlaceTest
  ROOT = "/p"

  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/alpha.rb", "needle one\nneedle two\n")
    files.put("docs/guide.md", "guide\n")
    files
  end

  # The picker of the keys over the files at the size.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.picker(rows, cols, keys)
    h = Carat::Doubles::EditorHarness.with_plugins(disk, rows.to_i, cols.to_i, [Carat::Plugins::Finder::Plugin.new])
    h.open("lib/alpha.rb")
    h.type(keys.to_s)
    h
  end

  # The first row, the last row, the first column, and the last column of
  # the place of the floats of the layer, as one text: their boxes and the
  # row and the column of their depth step, a cell each.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.extent(h)
    layer = h.state.tab.floats
    first = layer.at(0)
    last = layer.at(layer.count - 1)
    top = first.box_top
    bottom = first.box_bottom
    i = 1
    while i < layer.count
      top = layer.at(i).box_top if layer.at(i).box_top < top
      bottom = layer.at(i).box_bottom if layer.at(i).box_bottom > bottom
      i += 1
    end
    "rows #{top}-#{bottom}, cols #{first.box_left}-#{last.box_right}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_modal_finder_place")

    # Scenario "The finder and grep stand on row 2": rows 2 to rows - 4,
    # cols - 2 wide from column 1: cols 1-78 at 80, 1-118 at 120, 1-158 at
    # 160, and 1-198 at 200.
    want = {
      80 => "rows 2-20, cols 1-78",
      120 => "rows 2-32, cols 1-118",
      160 => "rows 2-44, cols 1-158",
      200 => "rows 2-46, cols 1-198"
    }
    sizes = [[24, 80], [36, 120], [48, 160], [50, 200]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      t.assert_equal(want[cols], extent(picker(rows, cols, "<Space>ff")), "the finder is placed at #{cols} by #{rows}")
      t.assert_equal(want[cols], extent(picker(rows, cols, "<Space>fgneedle")), "the grep picker is placed at #{cols} by #{rows}")
    end

    # The list's box starts on row 2 and ends before row 32, its step on
    # row 32, so the code rows 1 and 33 stay free, dimmed, above and below.
    h = picker(36, 120, "<Space>ff")
    t.assert_equal([2, 32], [h.state.tab.floats.at(0).box_top, h.state.tab.floats.at(0).box_bottom], "the finder's list box covers rows 2 to 31")

    t.finish
  end
end

EditorModalFinderPlaceTest.main if __FILE__ == $0
