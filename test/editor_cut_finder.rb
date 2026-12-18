require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The finder's cut has one shape (docs/design.md section 9, truncation): a
# grep line the list's edge cuts ends in the dim mark right after its last
# kept character, the blanks the cut leaves at the end of the kept text
# trimmed first, so the mark stands one cell sooner and the list's last
# text cell is blank. Checked at 80 by 24, 120 by 36, and 160 by 48; the
# paths are 8 cells and the numbers one digit, so the code has the
# window's width less 15 cells.
#
# Scenario: A cut on a blank keeps no blank before the mark.
# Scenario: A grep line cut at a blank keeps no blank before the mark.
# Scenario: A line cut at the list's edge ends in a dim ellipsis.
# Scenario: A cut inside a word keeps the mark on the last cell.
module EditorCutFinderTest
  G = Carat::Domain::Highlight
  ROOT = "/p"

  # A grep over lib/a.rb, a short line, and lib/b.rb holding the code on
  # its first line, at the size.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, code)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/a.rb", "needle ok\n")
    files.put("lib/b.rb", "#{code}\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.with(""), rows: rows.to_i, cols: cols.to_i, plugins: [Carat::Plugins::Finder::Plugin.new])
    h.open("lib/a.rb")
    h.type("<Space>fgneedle")
    h
  end

  # The width of the list window at the size.
  #: (Integer, Integer) -> Integer
  def self.width(rows, cols)
    session(rows, cols, "needle").state.tab.floats.at(0).window.width
  end

  # The second list row, the line of lib/b.rb.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.second(h)
    h.state.tab.floats.at(0).window.buffer.lines[2].to_s
  end

  # The group, without its layer, of the cell of the list's row r (0 is the
  # query row) at the text column col.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Integer
  def self.group(h, r, col)
    window = h.state.tab.floats.at(0).window
    G.base(h.frame.hl_at(window.row + r, window.col + col))
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_cut_finder")
    sizes = [[24, 80], [36, 120], [48, 160]]
    extra = G::POPUP_MENU_EXTRA

    sizes.each do |size|
      w = width(size[0], size[1])
      room = w - 15

      # Scenario: A cut on a blank keeps no blank before the mark. The
      # kept room - 1 characters end in a blank.
      kept = "needle" + "a" * (room - 8)
      h = session(size[0], size[1], kept + " " + "b" * 12)
      t.assert_equal("  lib/b.rb  1  " + kept + "…", second(h), "a cut on a blank puts the mark right after the last letter at #{size[1]}")
      t.assert_equal([extra, true, true], [group(h, 2, w - 2), group(h, 2, w - 3) != extra, group(h, 2, w - 1) != extra], "the mark is dim where it stands, the cells around it are not at #{size[1]}")

      # Scenario: A cut inside a word keeps the mark on the last cell.
      h = session(size[0], size[1], "needle" + "a" * (room - 5))
      t.assert_equal("  lib/b.rb  1  needle" + "a" * (room - 7) + "…", second(h), "a cut inside a word ends in the mark on the last cell at #{size[1]}")
      t.assert_equal(extra, group(h, 2, w - 1), "the mark of a cut inside a word is dim on the last cell at #{size[1]}")
    end
    t.finish
  end
end

EditorCutFinderTest.main if __FILE__ == $0
