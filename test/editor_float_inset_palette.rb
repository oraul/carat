require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The palette's rows stand on the one row anatomy of every list float
# (docs/design.md section 9, the float inset): the border at b, the pad at
# b+1, the selected row's bar at b+2, a space, the text at b+4, where the
# query's typed text starts after its prompt at b+2. Checked on the drawn
# cells at 80 by 24, 120 by 36, and 160 by 48.
module EditorFloatInsetPaletteTest
  SPACE = 32
  BAR = 0x258E
  PROMPT = 62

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

  # The pad, bar, and space cells of a row as the codes, joined.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> String
  def self.lead(h, row, left)
    "#{h.frame.code_at(row, left + 1)} #{h.frame.code_at(row, left + 2)} #{h.frame.code_at(row, left + 3)}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_float_inset_palette")

    sizes = [[24, 80], [36, 120], [48, 160]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      h = session(rows, cols, "<Space>psplit")
      float = palette(h)
      left = float.box_left
      top = float.window.row

      # Scenario "The rows share the query's column": the query's prompt at
      # b+2 and its text at b+4, the selected row's bar at b+2 and its text,
      # like every other row's, at b+4.
      t.assert_equal([PROMPT, left + 4], [h.frame.code_at(top, left + 2), text_col(h, top, left + 3)], "the query's prompt is at b+2 and its text at b+4 at #{cols}")
      selected = top + float.selected
      t.assert_equal("#{SPACE} #{BAR} #{SPACE}", lead(h, selected, left), "the selected row has the pad, the bar, and a space at #{cols}")
      t.assert_equal(left + 4, text_col(h, selected, left + 3), "the selected row's text is at b+4 at #{cols}")
      other = selected + 1
      t.assert_equal("#{SPACE} #{SPACE} #{SPACE}", lead(h, other, left), "another row has the pad, the bar column, and a space empty at #{cols}")
      t.assert_equal(left + 4, text_col(h, other, left + 3), "another row's text is at b+4 at #{cols}")
    end

    # Scenario "The rows share the query's column": the literal columns at
    # 120, the border at 13.
    h = session(36, 120, "<Space>psplit")
    t.assert_equal([13, 17], [palette(h).box_left, text_col(h, palette(h).window.row + 2, 16)], "at 120 the border is col 13 and the row text col 17")

    # Scenario "The empty row shares the query's column"
    sizes.each do |size|
      h = session(size[0], size[1], "<Space>pzzqxzzqx")
      float = palette(h)
      t.assert_equal(float.box_left + 4, text_col(h, float.window.row + 1, float.box_left + 3), "No match is at b+4 at #{size[1]}")
    end

    t.finish
  end
end

EditorFloatInsetPaletteTest.main if __FILE__ == $0
