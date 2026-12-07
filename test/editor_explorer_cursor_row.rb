require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The explorer marks one row, the cursor's (docs/design.md section 5): the
# bar in col 0, the selection fill over the whole panel row, the edge cell
# included, and the label bold on a file; a folder's label stays regular.
# Checked at 80 by 24, 120 by 36, and 160 by 48, the tree at the sidebar
# width 24, 33, and 36, with the unicode icons.
module EditorExplorerCursorRowTest
  H = Carat::Domain::Highlight

  # An editor of the size on b.rb with the tree opened and its cursor moved
  # up one row: the tree is docs (row 1), a.md (row 2, the cursor's), and
  # b.rb (row 3, the current file).
  def self.session(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/home/ada/proj")
    files.put("a.md", "alpha\n")
    files.put("b.rb", "puts 1\n")
    files.put("docs/guide.md", "guide\n")
    config = Carat::Doubles::FixedConfig.with("option.icons unicode\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: Carat::Plugins::Registry.all)
    h.open("b.rb")
    h.type(" ek")
    h
  end

  # The group ids, layers included, of the cells of row r from col c on, n of them.
  def self.cells(h, r, c, n)
    out = []
    i = 0
    while i < n
      out << h.frame.hl_at(r, c + i)
      i += 1
    end
    out
  end

  def self.main
    t = Carat::Testing.new("editor_explorer_cursor_row")
    side = H::SIDEBAR_LAYER
    sizes = [[24, 80, 24], [36, 120, 33], [48, 160, 36]]

    # Scenario: The cursor row takes the bar, the fill, and a bold file label.
    sizes.each do |size|
      h = session(size[0], size[1])
      w = size[2]
      cols = size[1]
      label = side + H::POPUP_MENU_LABEL_SELECTED
      t.assert_equal([0x258E, side + H::POPUP_MENU_MARK_SELECTED], [h.frame.code_at(2, 0), h.frame.hl_at(2, 0)], "the cursor row's col 0 is the bar in PmenuMarkSel at #{cols}")
      t.assert_equal([label, label, label, label], [h.frame.hl_at(2, 1), h.frame.hl_at(2, 3), h.frame.hl_at(2, w - 1), h.frame.hl_at(2, w)], "a file's label is bold and the fill runs over the edge cell, col #{w}, at #{cols}")
      t.assert_equal(true, h.frame.hl_at(2, w + 1) < H::COUNT, "the code window takes none of it at #{cols}")
    end

    # Scenario: A folder's label stays regular on the fill.
    sizes.each do |size|
      h = session(size[0], size[1])
      h.type("k")
      w = size[2]
      cols = size[1]
      plain = side + H::POPUP_MENU_SELECTED
      t.assert_equal([0x258E, side + H::POPUP_MENU_MARK_SELECTED], [h.frame.code_at(1, 0), h.frame.hl_at(1, 0)], "the folder row's col 0 is the bar at #{cols}")
      t.assert_equal([plain, plain, plain, plain], [h.frame.hl_at(1, 1), h.frame.hl_at(1, 3), h.frame.hl_at(1, w - 1), h.frame.hl_at(1, w)], "a folder's label is regular on the same fill, edge cell included, at #{cols}")
      t.assert_equal([32, side], [h.frame.code_at(2, 0), h.frame.hl_at(2, 3)], "the row the cursor left has no bar and no fill at #{cols}")
    end

    # Scenario: The cursor row and the current file are one row.
    sizes.each do |size|
      h = session(size[0], size[1])
      h.type("j")
      cols = size[1]
      label = side + H::POPUP_MENU_LABEL_SELECTED
      t.assert_equal([0x258E, label], [h.frame.code_at(3, 0), h.frame.hl_at(3, 3)], "the cursor on the current file takes the bar, the fill, and the bold at #{cols}")
      t.assert_equal([32, side], [h.frame.code_at(2, 0), h.frame.hl_at(2, 3)], "the row it left has neither at #{cols}")
    end

    t.finish
  end
end

EditorExplorerCursorRowTest.main if __FILE__ == $0
