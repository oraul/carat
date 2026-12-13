require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git panel groups its entries under a Staged and a Changes heading, in
# sentence case, a group with no entry having none: a file staged and
# changed again is a row of both, its letter the staged one under Staged
# and the unstaged one under Changes, a conflicted entry a change, and an
# untracked file a change. The headings are dim, take no cursor-row fill,
# and are no entry: the cursor opens on the first entry, and s on a row of
# Changes stages that row's file. Checked at 80 by 24, 120 by 36, and 160
# by 48, the panel at the sidebar width 24, 33, and 36.
module EditorGitPanelGroupsTest
  H = Carat::Domain::Highlight
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  ADD = "#{SAFE} --literal-pathspecs -C /project add -- b.txt"
  CHANGES = "M  a.txt\0 M b.txt\0MM c.txt\0?? d.txt\0UU e.txt\0"

  # A panel row of the width: the path, the letter in the second to last cell.
  #: (String, String, Integer) -> String
  def self.row(name, letter, width)
    "#{name}#{" " * (width - name.length - 2)}#{letter} "
  end

  # A trusted editor of the size over a.txt in a repository at /project with
  # the git plugin alone, the panel opened over the status.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, status)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\noption.icons unicode\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(CONFIG, "")
    h.processes.script(STATUS, status)
    h.open("a.txt")
    h.type(" gs")
    h.wait
    h
  end

  # The lines of the panel's buffer, [] when it is not listed.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.panel_lines(h)
    s = h.assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      return b.lines if b.title == "git"
      i += 1
    end
    [""].drop(1)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_panel_groups")
    sizes = [[24, 80, 24], [36, 120, 33], [48, 160, 36]]

    # Scenario: The entries group under Staged and Changes.
    sizes.each do |size|
      h = session(size[0], size[1], CHANGES)
      w = size[2]
      want = ["Staged", row("a.txt", "M", w), row("c.txt", "M", w), "Changes", row("b.txt", "M", w), row("c.txt", "M", w), row("d.txt", "?", w), row("e.txt", "U", w)]
      t.assert_equal(want, panel_lines(h), "the entries group under Staged and Changes, a file staged and changed in both, a conflict and an untracked file under Changes at #{size[1]}")
    end

    # Scenario: A group with no entry has no heading.
    h = session(36, 120, " M a.txt\0")
    t.assert_equal(["Changes", row("a.txt", "M", 33)], panel_lines(h), "a tree with changes only has no Staged heading")
    h = session(36, 120, "A  a.txt\0")
    t.assert_equal(["Staged", row("a.txt", "A", 33)], panel_lines(h), "a tree with staged files only has no Changes heading")
    h = session(36, 120, "")
    t.assert_equal(["No changes"], panel_lines(h), "a clean tree has no heading")

    # Scenario: The headings are dim and take no cursor-row fill.
    sizes.each do |size|
      h = session(size[0], size[1], CHANGES)
      at = size[1] - size[2]
      t.assert_equal([H::COMMENT, H::COMMENT], [H.base(h.frame.hl_at(1, at)), H.base(h.frame.hl_at(4, at))], "the headings Staged and Changes are dim at #{size[1]}")
      t.assert_equal([83, 67], [h.frame.code_at(1, at), h.frame.code_at(4, at)], "the headings start on the rows' column at #{size[1]}")
    end

    # Scenario: The cursor opens on the first entry.
    sizes.each do |size|
      h = session(size[0], size[1], CHANGES)
      edge = size[1] - size[2] - 1
      t.assert_equal([1, 0x258E], [h.assembly.state.cursor.row, h.frame.code_at(2, edge)], "the cursor opens on the first entry, row 1 of the buffer, with the bar at #{size[1]}")
    end
    h = session(36, 120, " M a.txt\0")
    t.assert_equal(1, h.assembly.state.cursor.row, "the cursor opens on the only entry under its heading")

    # Scenario: A heading is no entry and a row of Changes acts on its file.
    h = session(36, 120, CHANGES)
    h.type("k")
    h.type("s")
    h.wait
    t.assert_equal(false, h.processes.captured.include?(ADD), "s on a heading stages nothing")
    h.type("jjjj")
    h.type("s")
    h.wait
    t.assert_equal(true, h.processes.captured.include?(ADD), "s on the row of b.txt under Changes stages b.txt")

    t.finish
  end
end

EditorGitPanelGroupsTest.main if __FILE__ == $0
