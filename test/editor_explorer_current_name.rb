require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The current file of the explorer keeps only a bright name (docs/design.md
# section 5: one "this one" per list): while the cursor stands on another
# row, or the tree is out of focus, its row draws no bar, no fill, and no
# bold; the cells of its name take the head's bright group, SidebarProject,
# on the sidebar layer, its icon keeping its own colour. Checked at 80 by
# 24, 120 by 36, and 160 by 48, the tree at the sidebar width 24, 33, and
# 36, with the unicode icons.
module EditorExplorerCurrentNameTest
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
    t = Carat::Testing.new("editor_explorer_current_name")
    side = H::SIDEBAR_LAYER
    sizes = [[24, 80, 24], [36, 120, 33], [48, 160, 36]]

    # Scenario: The current file keeps only a bright name.
    sizes.each do |size|
      h = session(size[0], size[1])
      w = size[2]
      cols = size[1]
      t.assert_equal([32, side], [h.frame.code_at(3, 0), h.frame.hl_at(3, 0)], "the current file has no bar while the cursor is elsewhere at #{cols}")
      t.assert_equal(side + H::SIDEBAR_PROJECT, h.frame.hl_at(3, 3), "the current file's name is bright at #{cols}")
      t.assert_equal(side + H::ICON_RUBY, h.frame.hl_at(3, 1), "its icon keeps its own colour at #{cols}")
      t.assert_equal([side, side], [h.frame.hl_at(3, w - 1), h.frame.hl_at(3, w)], "it has no fill, the edge cell on the panel tone, at #{cols}")
      t.assert_equal(side, h.frame.hl_at(1, 3), "a name that is not the current file stays plain at #{cols}")
    end

    # Scenario: An unfocused tree draws no cursor row.
    h = session(36, 120)
    h.type("<C-w>l")
    t.assert_equal([32, side, side], [h.frame.code_at(2, 0), h.frame.hl_at(2, 3), h.frame.hl_at(2, 33)], "the tree out of focus has no bar and no fill on its cursor row")
    t.assert_equal([32, side + H::SIDEBAR_PROJECT], [h.frame.code_at(3, 0), h.frame.hl_at(3, 3)], "the current file keeps its bright name there")

    t.finish
  end
end

EditorExplorerCurrentNameTest.main if __FILE__ == $0
