require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The finder's preview float stands on the one row anatomy of every list
# float (docs/design.md section 9, the float inset): after the joint j,
# the pad at j+1, the bar column empty at j+2, a space at j+3, the text at
# j+4, the column the grep preview already uses. Checked on the drawn
# cells at 120 by 36 and 160 by 48; an 80-column screen has no preview.
module EditorFloatInsetPreviewTest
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

  # The finder or grep picker with the keys typed over the files.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.picker(rows, cols, keys)
    h = Carat::Doubles::EditorHarness.with_plugins(disk, rows.to_i, cols.to_i, [Carat::Plugins::Finder::Plugin.new])
    h.open("lib/alpha.rb")
    h.type(keys.to_s)
    h
  end

  # The preview float, the last of the layer.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::FloatWindow
  def self.preview(h)
    layer = h.state.tab.floats
    layer.at(layer.count - 1)
  end

  # The first column from col on that holds something but a space on the
  # row, -1 when none does.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Integer
  def self.text_col(h, row, from)
    c = from
    while c < h.frame.cols
      return c if h.frame.code_at(row, c) != SPACE
      c += 1
    end
    -1
  end

  # The cells at the joint plus one to plus three, which hold nothing, as
  # "pad bar space" in 1 for a blank cell and 0 otherwise.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> String
  def self.blanks(h, row, joint)
    out = []
    k = 1
    while k <= 3
      out << (h.frame.code_at(row, joint + k) == SPACE ? 1 : 0)
      k += 1
    end
    out.join(" ")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_float_inset_preview")

    # Scenario "The preview text stands at the grep preview's column": the
    # first preview row starts at the joint plus 4, the bar column empty.
    sizes = [[36, 120], [48, 160]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      h = picker(rows, cols, "<Space>ff")
      float = preview(h)
      joint = float.box_left
      row = float.window.row
      t.assert_equal(joint + 4, text_col(h, row, joint + 1), "the file preview text is at j+4 at #{cols}")
      t.assert_equal("1 1 1", blanks(h, row, joint), "the pad, the bar column, and the space are empty at #{cols}")
      g = picker(rows, cols, "<Space>fgneedle")
      grep = preview(g)
      t.assert_equal(grep.box_left + 4, text_col(g, grep.window.row + 1, grep.box_left + 3), "the grep preview text is at j+4 at #{cols}")
      t.assert_equal(joint, grep.box_left, "the finder and grep share their joint at #{cols}")
    end

    # Scenario "The preview text at 120": the joint at 40, the text at 44.
    h = picker(36, 120, "<Space>ff")
    t.assert_equal([40, 44], [preview(h).box_left, text_col(h, preview(h).window.row, 41)], "at 120 the joint is col 40 and the preview text col 44")

    # Scenario "A narrow screen has no preview": at 80 only the list shows.
    h = picker(24, 80, "<Space>ff")
    t.assert_equal(1, h.state.tab.floats.count, "an 80-column screen shows the list alone")

    t.finish
  end
end

EditorFloatInsetPreviewTest.main if __FILE__ == $0
