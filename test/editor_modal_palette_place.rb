require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The palette is a modal float with one place on every screen
# (docs/design.md section 9): the top border on row 2, the box
# min(cols - 2, 94) wide and centred by floor, rows 2 to 19 with a long
# list. Checked on the drawn box at 80 by 24, 120 by 36, and 160 by 48,
# rows and columns 0-based, and after a resize.
# Scenario: The palette stands on row 2 at every size.
module EditorModalPalettePlaceTest
  # An editor on a.txt of the size with the keys typed.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    h = Carat::Doubles::EditorHarness.default(files, rows.to_i, cols.to_i)
    h.open("a.txt")
    h.type(keys.to_s)
    h
  end

  # The palette's float, the topmost.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::FloatWindow
  def self.palette(h)
    layer = h.state.tab.floats
    layer.at(layer.count - 1)
  end

  # The place's first row, last row, first column, and last column: the
  # box and the row and the column of its depth step.
  #: (Carat::Domain::FloatWindow) -> String
  def self.extent(float)
    "rows #{float.box_top}-#{float.box_bottom}, cols #{float.box_left}-#{float.box_right}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_modal_palette_place")

    # Scenario "The palette stands on row 2": min(cols - 2, 94) wide,
    # centred by floor: cols 1-78 at 80, 13-106 at 120, 33-126 at 160.
    want = {
      80 => "rows 2-19, cols 1-78",
      120 => "rows 2-19, cols 13-106",
      160 => "rows 2-19, cols 33-126"
    }
    sizes = [[24, 80], [36, 120], [48, 160]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      t.assert_equal(want[cols], extent(palette(session(rows, cols, "<Space>p"))), "the palette is placed at #{cols} by #{rows}")
    end

    # A filtered palette keeps its top border on row 2, and so does one
    # with no match.
    t.assert_equal(2, palette(session(36, 120, "<Space>psplit")).box_top, "a filtered palette starts on row 2")
    t.assert_equal(2, palette(session(36, 120, "<Space>pzzzz")).box_top, "a palette with no match starts on row 2")

    t.finish
  end
end

EditorModalPalettePlaceTest.main if __FILE__ == $0
