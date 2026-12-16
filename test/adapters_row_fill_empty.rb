require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# An empty-state row takes no cursor-row fill (docs/design.md section 6: an
# empty surface says one dim sentence and nothing else fills the space): the
# explorer's empty-folder sentence, with the tree focused and the cursor on
# it, stays on the panel tone from col 0 to the edge cell, its words dim in
# the comment group, so it never reads as a selected row; a tree with an
# entry keeps its cursor-row fill. Checked at 80 by 24, 120 by 36, and 160
# by 48, the tree at 24, 33, and 36 cells.
module AdaptersRowFillEmptyTest
  D = Carat::Domain
  H = D::Highlight

  # An editor of the size over a root whose only entries are ignored, so
  # the tree lists none, with the tree opened and focused; with the entries
  # shown when full.
  #: (Integer, Integer, bool) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, full)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/p")
    files.put("lib/alpha.rb", "a = 1\n")
    files.put("docs/guide.md", "guide\n")
    lines = full ? "option.icons ascii\n" : "option.icons ascii\nplugin.explorer.ignore lib docs\n"
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.with(lines), rows: rows.to_i, cols: cols.to_i, plugins: Carat::Plugins::Registry.all)
    h.open("lib/alpha.rb")
    h.type(" e")
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_row_fill_empty")
    side = H::SIDEBAR_LAYER

    # Scenario: The empty-folder sentence takes no cursor-row fill.
    sizes = [[24, 80, 24], [36, 120, 33], [48, 160, 36]]
    sizes.each do |size|
      h = session(size[0], size[1], false)
      w = size[2]
      cols = size[1].to_i
      t.assert_equal([" Empty folder  a add", [0, 0]], [h.row(1)[0, 20], h.cursor], "the sentence stands on the tree's first row with the cursor on it at #{cols}")
      t.assert_equal([side + H::COMMENT, side, side, side], [h.frame.hl_at(1, 1), h.frame.hl_at(1, 20), h.frame.hl_at(1, w - 1), h.frame.hl_at(1, w)], "the empty-folder sentence is dim on the panel tone, no cursor-row fill, to the edge cell at #{cols}")
    end

    # Scenario: A tree with an entry keeps its cursor-row fill.
    sizes.each do |size|
      h = session(size[0], size[1], true)
      w = size[2]
      cols = size[1].to_i
      h.type("k")
      r = h.cursor[0].to_i + 1
      fill = side + H::POPUP_MENU_SELECTED
      t.assert_equal([fill, fill], [h.frame.hl_at(r, w - 1), h.frame.hl_at(r, w)], "a tree with an entry keeps its cursor-row fill at #{cols}")
    end

    t.finish
  end
end

AdaptersRowFillEmptyTest.main if __FILE__ == $0
