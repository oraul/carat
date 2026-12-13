require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git panel's cursor row is a list's selected row (docs/design.md
# section 5): the bar in the panel's edge cell, the selection fill over the
# edge cell and the window, and the label bold in its first cell; the
# other rows keep the panel tone. Checked at 80 by 24, 120 by 36, and 160
# by 48, the panel at the sidebar width 24, 33, and 36, with the unicode
# bar and, at 120, the ascii one.
#
# Scenario: The cursor row is a selected row.
module EditorGitPanelCursorTest
  H = Carat::Domain::Highlight
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  CHANGES = " M a.txt\0 M b.txt\0"

  # A trusted editor of the size over a.txt in a repository at /project with
  # the git plugin alone, the panel opened, under the icon set.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, icons)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\noption.icons #{icons}\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(CONFIG, "")
    h.processes.script(STATUS, CHANGES)
    h.open("a.txt")
    h.type(" gs")
    h.wait
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_panel_cursor")
    side = H::SIDEBAR_LAYER
    sizes = [[24, 80, 24], [36, 120, 33], [48, 160, 36]]

    # Scenario: The edge cell takes the bar.
    sizes.each do |size|
      h = session(size[0], size[1], "unicode")
      cols = size[1].to_i
      edge = cols - size[2] - 1
      t.assert_equal([0x258E, H::POPUP_MENU_MARK_SELECTED + side], [h.frame.code_at(2, edge), h.frame.hl_at(2, edge)], "the cursor row's edge cell, col #{edge}, is the bar at #{cols}")
    end

    # Scenario: The fill runs over the window and the label is bold.
    sizes.each do |size|
      h = session(size[0], size[1], "unicode")
      cols = size[1].to_i
      edge = cols - size[2] - 1
      label = H::POPUP_MENU_LABEL_SELECTED + side
      t.assert_equal([label, label, label, label], [h.frame.hl_at(2, edge + 1), h.frame.hl_at(2, edge + 2), h.frame.hl_at(2, cols - 2), h.frame.hl_at(2, cols - 1)], "the label, bold, and the fill run from col #{edge + 1} to the last column at #{cols}")
      t.assert_equal(true, h.frame.hl_at(2, edge - 1) < H::COUNT, "the code window takes none of it at #{cols}")
    end

    # Scenario: The other rows keep the panel tone and no bar.
    sizes.each do |size|
      h = session(size[0], size[1], "unicode")
      cols = size[1].to_i
      edge = cols - size[2] - 1
      t.assert_equal([32, side, side], [h.frame.code_at(3, edge), h.frame.hl_at(3, edge), h.frame.hl_at(3, edge + 1)], "a row the cursor is not on has no bar and keeps the panel tone at #{cols}")
    end

    # Scenario: The bar follows the cursor and the ascii set draws its own.
    h = session(36, 120, "ascii")
    t.assert_equal(124, h.frame.code_at(2, 86), "the ascii bar is the pipe at 120")
    h.type("j")
    t.assert_equal([32, 124, H::POPUP_MENU_LABEL_SELECTED + side], [h.frame.code_at(2, 86), h.frame.code_at(3, 86), h.frame.hl_at(3, 87)], "the bar and the fill move to the row the cursor moves to at 120")
    h.type("kk")
    t.assert_equal([32, side, side + H::COMMENT], [h.frame.code_at(1, 86), h.frame.hl_at(1, 86), h.frame.hl_at(1, 87)], "a heading the cursor stands on takes no bar and no fill at 120")

    t.finish
  end
end

EditorGitPanelCursorTest.main if __FILE__ == $0
