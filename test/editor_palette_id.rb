require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The palette shows the selected command's id, its action name or the
# colon and an ex command's name, dim in the bottom border from b+2, and
# nothing when no row matches. Checked at 80 by 24, 120 by 36, and 160 by
# 48.
#
# Scenario: The id of the selected row shows in the bottom border.
module EditorPaletteIdTest
  H = Carat::Domain::Highlight

  # An editor of the size on a.txt with the keys typed.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    h = Carat::Doubles::EditorHarness.default(files, rows.to_i, cols.to_i)
    h.open("a.txt")
    h.type(keys.to_s)
    h
  end

  # The topmost float.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::FloatWindow
  def self.float(h)
    floats = h.state.tab.floats
    floats.at(floats.count - 1)
  end

  # The id of the selected entry, "" when none.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.selected_id(h)
    palette = h.assembly.palette
    return "" if palette.matches.empty?
    palette.names[palette.matches[palette.selected]].to_s
  end

  # The text of the bottom border row from col b+2 for as many cells as
  # the id has.
  #: (Carat::Doubles::EditorHarness, String) -> String
  def self.border_text(h, id)
    f = float(h)
    h.row(f.box_bottom - 1)[f.box_left + 2, id.length].to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_palette_id")
    sizes = [[24, 80], [36, 120], [48, 160]]

    # Scenario: The id of the selected row shows from b+2, in the dim group.
    sizes.each do |size|
      h = session(size[0], size[1], "<Space>pwindow.split")
      f = float(h)
      id = selected_id(h)
      row = f.box_bottom - 1
      t.assert_equal(["window.split", "window.split", H::MESSAGE_DIM, 32, 32], [id, border_text(h, id), H.base(h.frame.hl_at(row, f.box_left + 2)), h.frame.code_at(row, f.box_left + 1), h.frame.code_at(row, f.box_left + 2 + id.length)], "the id of the selected row is dim in the bottom border from b+2 at #{size[1]}")
    end

    # Scenario: Moving the selection moves the id.
    sizes.each do |size|
      h = session(size[0], size[1], "<Space>pwindow.split<C-n>")
      id = selected_id(h)
      t.assert_equal([true, id], [id != "window.split", border_text(h, id)], "the next row's id shows after Ctrl-N at #{size[1]}")
    end

    # Scenario: An ex command's id starts with the colon.
    sizes.each do |size|
      h = session(size[0], size[1], "<Space>p:nohlsearch")
      id = selected_id(h)
      t.assert_equal([":nohlsearch", ":nohlsearch"], [id, border_text(h, id)], "an ex command's id shows with its colon at #{size[1]}")
    end

    # Scenario: No match leaves the border bare.
    sizes.each do |size|
      h = session(size[0], size[1], "<Space>pzzzzqx")
      f = float(h)
      row = f.box_bottom - 1
      t.assert_equal([0x2500, 0x2500, 0x2500], [h.frame.code_at(row, f.box_left + 2), h.frame.code_at(row, f.box_left + 3), h.frame.code_at(row, f.box_left + 8)], "no id shows when nothing matches at #{size[1]}")
    end
    t.finish
  end
end

EditorPaletteIdTest.main if __FILE__ == $0
