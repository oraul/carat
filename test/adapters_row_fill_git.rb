require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git status panel's cursor-row fill runs from the panel's edge cell,
# the layout's 1-cell edge before its window (docs/design.md section 8:
# the current row is a full-width highlight), over the whole panel row:
# the selection fill from col cols - w - 1, the edge cell holding the bar,
# to the last column, with no one-cell notch at its left end; the other rows and the panel's title row
# leave the edge cell on the panel tone. Checked at 80 by 24, 120 by 36,
# and 160 by 48, the status panel at the sidebar width 24, 33, and 36.
module AdaptersRowFillGitTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  CHANGES = " M a.txt\0A  b.txt\0"

  # A trusted editor of the size over a.txt in a repository at /project with
  # the git plugin alone, the panel opened under the configuration lines.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, lines)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n#{lines}")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, CHANGES)
    h.open("a.txt")
    h.type(" gs")
    h.wait
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_row_fill_git")

    # Scenario: The cursor row's fill runs from the edge cell.
    sizes = [[24, 80, 24], [36, 120, 33], [48, 160, 36]]
    sizes.each do |size|
      h = session(size[0], size[1], "")
      cols = size[1].to_i
      edge = cols - size[2] - 1
      lit = Carat::Domain::Highlight::SIDEBAR_LAYER + Carat::Domain::Highlight::POPUP_MENU_LABEL_SELECTED
      bar = Carat::Domain::Highlight::SIDEBAR_LAYER + Carat::Domain::Highlight::POPUP_MENU_MARK_SELECTED
      t.assert_equal([bar, lit, lit], [h.frame.hl_at(2, edge), h.frame.hl_at(2, edge + 1), h.frame.hl_at(2, cols - 1)], "the cursor row's fill runs from the edge cell, col #{edge}, to the last column at #{cols}")
      t.assert_equal(true, h.frame.hl_at(2, edge - 1) < Carat::Domain::Highlight::COUNT, "the fill stops at the edge cell: the code window takes none at #{cols}")
    end

    # Scenario: A row with no fill and the title row keep the panel tone.
    sizes.each do |size|
      h = session(size[0], size[1], "")
      cols = size[1].to_i
      edge = cols - size[2] - 1
      side = Carat::Domain::Highlight::SIDEBAR_LAYER
      t.assert_equal([side, side], [h.frame.hl_at(0, edge), h.frame.hl_at(4, edge)], "the title row and a row with no fill leave the edge cell on the panel tone at #{cols}")
    end

    t.finish
  end
end

AdaptersRowFillGitTest.main if __FILE__ == $0
