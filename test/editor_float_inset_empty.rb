require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The finder's and grep's empty sentence (`No matches  Esc close`) and the
# grep hint stand on the list's text column, b+4 after the border at b, the
# pad at b+1, and the mark column and a space between (docs/design.md
# section 9, the float inset): column 5 at 80 and 120. Checked on the
# drawn cells at 80 by 24, 120 by 36, and 160 by 48.
module EditorFloatInsetEmptyTest
  ROOT = "/p"
  SPACE = 32

  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/alpha.rb", "needle one\n")
    files.put("docs/guide.md", "guide\n")
    files
  end

  # The picker of the keys over the files at the size.
  #: (untyped, untyped, String) -> Carat::Doubles::EditorHarness # a table value is mixed
  def self.picker(rows, cols, keys)
    h = Carat::Doubles::EditorHarness.with_plugins(disk, rows.to_i, cols.to_i, [Carat::Plugins::Finder::Plugin.new])
    h.open("lib/alpha.rb")
    h.type(keys.to_s)
    h
  end

  # The list float, the first of the layer.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::FloatWindow
  def self.list(h)
    h.state.tab.floats.at(0)
  end

  # The first column from col on holding something but a space.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Integer
  def self.text_col(h, row, from)
    c = from
    while c < h.frame.cols
      return c if h.frame.code_at(row, c) != SPACE
      c += 1
    end
    -1
  end

  # The column of the first text of the list's row under the query row,
  # counted from the box's left border.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.offset(h)
    float = list(h)
    text_col(h, float.window.row + 1, float.box_left + 1) - float.box_left
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_float_inset_empty")

    # Scenario "The empty sentence stands on the list's column": b+4 in the
    # finder and in grep, column 5 at 80 and 120.
    sizes = [[24, 80], [36, 120], [48, 160]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      t.assert_equal(4, offset(picker(rows, cols, "<Space>ffzzz")), "the finder's empty sentence is at b+4 at #{cols}")
      t.assert_equal(4, offset(picker(rows, cols, "<Space>fgzzz")), "the grep picker's empty sentence is at b+4 at #{cols}")
      # Scenario "The grep hint stands on the list's column"
      t.assert_equal(4, offset(picker(rows, cols, "<Space>fg")), "the grep hint is at b+4 at #{cols}")
    end
    [[24, 80], [36, 120]].each do |size|
      h = picker(size[0], size[1], "<Space>ffzzz")
      t.assert_equal(5, text_col(h, list(h).window.row + 1, 2), "the empty sentence starts at column 5 at #{size[1]}")
    end

    t.finish
  end
end

EditorFloatInsetEmptyTest.main if __FILE__ == $0
