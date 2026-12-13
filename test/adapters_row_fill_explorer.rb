require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The explorer's row fill covers the sidebar's edge cell (docs/design.md
# section 8: the current row is a full-width highlight): the cursor row's
# selection fill (PmenuLabelSel over the sidebar layer) runs from col 0 to
# the edge cell, cols 0 to w at the width rule, with no one-cell notch; the
# current file, with the cursor elsewhere, and every other row leave their
# edge cell on the panel tone. Checked at 80 by 24, 120 by 36, and 160 by
# 48.
module AdaptersRowFillExplorerTest
  D = Carat::Domain
  H = D::Highlight

  # An editor of the size on b.rb with the tree opened and its cursor
  # moved up one row, so the cursor row (a.md, row 2) and the current file
  # (b.rb, row 3) are two rows.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/home/ada/proj")
    files.put("a.md", "alpha\n")
    files.put("b.rb", "puts 1\n")
    files.put("docs/guide.md", "guide\n")
    config = Carat::Doubles::FixedConfig.with("option.icons ascii\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: Carat::Plugins::Registry.all)
    h.open("b.rb")
    h.type(" ek")
    h
  end

  # The group ids, layers included, of the cells of row r from col c on, n of them.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> Array[Integer]
  def self.cells(h, r, c, n)
    out = []
    i = 0
    while i < n
      out << h.frame.hl_at(r, c + i)
      i += 1
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_row_fill_explorer")

    # Scenario: The cursor row's fill runs over the edge cell.
    sizes = [[24, 80, 24], [36, 120, 33], [48, 160, 36]]
    sizes.each do |size|
      h = session(size[0], size[1])
      w = size[2]
      cols = size[1].to_i
      lit = H::SIDEBAR_LAYER + H::POPUP_MENU_LABEL_SELECTED
      t.assert_equal([lit, lit, lit], cells(h, 2, w - 2, 3), "the cursor row's fill runs over the edge cell, col #{w}, at #{cols}")
      t.assert_equal(true, h.frame.hl_at(2, w + 1) < H::COUNT, "the fill stops at the edge cell: the code window takes none at #{cols}")
    end

    # Scenario: The current file takes no fill.
    sizes.each do |size|
      h = session(size[0], size[1])
      w = size[2]
      cols = size[1].to_i
      plain = H::SIDEBAR_LAYER
      t.assert_equal([plain, plain, plain], cells(h, 3, w - 2, 3), "the current file has no fill, its edge cell, col #{w}, on the panel tone, at #{cols}")
    end

    # Scenario: A row with no fill keeps its edge cell on the panel tone.
    sizes.each do |size|
      h = session(size[0], size[1])
      w = size[2]
      cols = size[1].to_i
      t.assert_equal([H::SIDEBAR_LAYER, H::SIDEBAR_LAYER], [h.frame.hl_at(1, w), h.frame.hl_at(4, w)], "a row with no fill leaves the edge cell on the panel tone at #{cols}")
    end

    t.finish
  end
end

AdaptersRowFillExplorerTest.main if __FILE__ == $0
