require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A finder or grep picker with no match keeps its frame while the typed
# text changes (docs/design.md section 9): the box stays as wide as the
# screen, the join `┬` on the top border and `┴` on the bottom, the
# preview pane empty. Checked on the drawn cells at 120 by 36 and 160 by
# 48; an 80-column screen has no preview, so its frame is the list's own.
# Scenario: The finder keeps its frame with no match.
# Scenario: The grep picker keeps its frame while idle.
# Scenario: An empty result shows no preview.
module EditorModalFinderEmptyTest
  ROOT = "/p"
  SPACE = 32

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

  # The first column, the last column, and the joint of the frame as one
  # text: the columns of the place (the box and the column of its depth
  # step) and the glyphs of its top and bottom borders at the joint, which
  # is the preview box's left column.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.frame(h)
    layer = h.state.tab.floats
    first = layer.at(0)
    last = layer.at(layer.count - 1)
    joint = last.box_left
    top = first.box_top
    bottom = first.box_bottom - 1
    "#{first.box_left}-#{last.box_right} joint #{layer.count > 1 ? joint : -1} #{layer.count} floats #{h.row(top)[joint, 1]}#{h.row(bottom)[joint, 1]}"
  end

  # Whether every cell of the preview pane's text rows holds a space.
  #: (Carat::Doubles::EditorHarness) -> bool
  def self.empty_pane?(h)
    layer = h.state.tab.floats
    pane = layer.at(layer.count - 1)
    r = pane.window.row
    while r < pane.window.row + pane.window.height
      c = pane.window.col
      while c < pane.window.col + pane.window.width
        return false if h.frame.code_at(r, c) != SPACE
        c += 1
      end
      r += 1
    end
    true
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_modal_finder_empty")

    # Scenario "A finder with no match keeps its frame": cols 1-118 at
    # 120 and 1-158 at 160, the join at the list's last column, two
    # floats, the preview pane empty.
    t.assert_equal("1-118 joint 40 2 floats ┬┴", frame(picker(36, 120, "<Space>ffzzz")), "the finder keeps cols 1-118 and its join at 120 with no match")
    t.assert_equal("1-158 joint 40 2 floats ┬┴", frame(picker(48, 160, "<Space>ffzzz")), "the finder keeps cols 1-158 and its join at 160 with no match")
    t.assert_equal(true, empty_pane?(picker(36, 120, "<Space>ffzzz")), "the preview pane is empty with no match")

    # The frame is the one a match has: typing a match and deleting it
    # again moves no edge.
    t.assert_equal(frame(picker(36, 120, "<Space>ff")), frame(picker(36, 120, "<Space>ffzzz")), "typing text no file matches moves no edge at 120")
    t.assert_equal(frame(picker(48, 160, "<Space>ff")), frame(picker(48, 160, "<Space>ffzzz")), "typing text no file matches moves no edge at 160")

    # The grep picker keeps its frame with no match and while idle.
    t.assert_equal("1-118 joint 40 2 floats ┬┴", frame(picker(36, 120, "<Space>fgzzz")), "the grep picker keeps its frame with no match")
    t.assert_equal("1-118 joint 40 2 floats ┬┴", frame(picker(36, 120, "<Space>fg")), "the grep picker keeps its frame with no text typed")

    # An 80-column screen has no preview: the list's own frame.
    h = picker(24, 80, "<Space>ffzzz")
    t.assert_equal([1, 1, 78], [h.state.tab.floats.count, h.state.tab.floats.at(0).box_left, h.state.tab.floats.at(0).box_right], "an 80-column finder with no match is the list alone, cols 1-78")

    t.finish
  end
end

EditorModalFinderEmptyTest.main if __FILE__ == $0
