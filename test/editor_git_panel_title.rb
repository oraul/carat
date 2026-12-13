require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git panel's title sits on its rows' column (docs/design.md section 1,
# Alignment: one left edge per panel): the window's first cell, col
# cols - w for the status panel at the sidebar width rule (w 24, 33, 36 at
# 80, 120, and 160 columns), and col 60 for the diff at 120, with the
# layout's edge cell before it blank, not one cell further in. The scenario
# is "The panel's title and rows start on one column".
module EditorGitPanelTitleTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  HEAD = "#{SAFE} -C /project --no-optional-locks rev-parse --verify --quiet HEAD"
  TRACKED = "#{SAFE} --literal-pathspecs -C /project --no-optional-locks ls-files --error-unmatch -z -- a.txt"
  DIFF = "#{SAFE} --literal-pathspecs -C /project --no-optional-locks diff HEAD --no-color --no-ext-diff --no-textconv -- a.txt"
  CHANGES = " M a.txt\0A  b.txt\0"
  TEXT = "diff --git a/a.txt b/a.txt\n--- a/a.txt\n+++ b/a.txt\n@@ -1 +1 @@\n-one\n+two\n"

  # A trusted editor of the size over a.txt in a repository at /project with
  # the git plugin alone, git answering the status, the diff, and what
  # they ask first.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(CONFIG, "")
    h.processes.script(STATUS, CHANGES)
    h.processes.script(HEAD, "0123456789abcdef\n")
    h.processes.script(TRACKED, "a.txt\0")
    h.processes.script(DIFF, TEXT)
    h.open("a.txt")
    h
  end

  # The code points of row r, from col c, n of them.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> Array[Integer]
  def self.points(h, r, c, n)
    out = [0]
    out.clear
    i = 0
    while i < n
      out << h.frame.code_at(r, c + i)
      i += 1
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_panel_title")

    # Scenario: The status panel's title starts on its rows' column.
    sizes = [[24, 80, 24], [36, 120, 33], [48, 160, 36]]
    sizes.each do |size|
      h = session(size[0], size[1])
      h.type(" gs")
      h.wait
      cols = size[1].to_i
      at = cols - size[2]
      t.assert_equal([32, 103, 105, 116], points(h, 0, at - 1, 4), "the title git starts at col #{at}, the edge cell before it blank, at #{cols}")
      t.assert_equal(98, h.frame.code_at(2, at), "the rows start at col #{at} at #{cols}")
    end

    # Scenario: The diff's title starts on its lines' column.
    h = session(36, 120)
    h.type(" gd")
    h.wait
    t.assert_equal([32, 103, 105, 116, 32, 100], points(h, 0, 59, 6), "the diff's title git diff starts at col 60, the column of its lines, at 120")
    t.assert_equal(100, h.frame.code_at(2, 60), "the diff's lines start at col 60 at 120")

    t.finish
  end
end

EditorGitPanelTitleTest.main if __FILE__ == $0
