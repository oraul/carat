require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A grep line the list's edge cuts (docs/design.md section 9): the code
# ends in a dim `…` on the list's last text cell, right after its last kept
# character, and a line that fits shows whole. The paths are 8 cells and the
# numbers one digit, so a row is the 2-cell mark, 8, 2, 1, 2, and the code
# has the window's width less 15 cells. Checked at 80 by 24, 120 by 36, and
# 160 by 48 with a second row, the one whose line is cut, since the
# highlighted row carries no dim cell.
#
# Scenario: A line that fits shows whole.
# Scenario: A line cut at the edge ends in a dim ellipsis.
# Scenario: A match the cut hides is not marked.
module EditorGrepCutTest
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

  # The code "needle" and filler letters, n characters long.
  #: (Integer) -> String
  def self.code(n)
    "needle" + "a" * (n - 6)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_grep_cut")
    sizes = [[24, 80], [36, 120], [48, 160]]
    extra = G::POPUP_MENU_EXTRA
    match = G::POPUP_MENU_MATCH

    sizes.each do |size|
      w = width(size[0], size[1])
      room = w - 15

      # Scenario: A line that fits shows whole. The code of exactly the
      # room ends at the window's last cell with no mark.
      h = session(size[0], size[1], code(room))
      row = second(h)
      t.assert_equal([w, true, false], [row.length, row.end_with?("  1  " + code(room)), row.include?("…")], "a line that fits the room shows whole at #{size[1]}")

      # Scenario: A line cut at the edge ends in a dim ellipsis. One cell
      # more than the room is cut to the room less one and the mark.
      h = session(size[0], size[1], code(room + 1))
      row = second(h)
      t.assert_equal("  lib/b.rb  1  " + code(room - 1) + "…", row, "a line past the room is cut to one cell less and a mark at #{size[1]}")
      t.assert_equal([extra, true], [group(h, 2, w - 1), group(h, 2, w - 2) != extra], "the cut mark is dim and the letter before it is not at #{size[1]}")

      # Scenario: A match the cut hides is not marked. The word starts two
      # cells before the mark and runs under it: only the cells it keeps
      # are marked.
      h = session(size[0], size[1], "a" * (room - 3) + "needle")
      t.assert_equal([match, match, extra], [group(h, 2, w - 3), group(h, 2, w - 2), group(h, 2, w - 1)], "a match the cut hides is marked only as far as the code shows at #{size[1]}")
    end
    t.finish
  end
end

EditorGrepCutTest.main if __FILE__ == $0
