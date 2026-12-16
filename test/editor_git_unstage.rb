require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# u in the git panel asks whether HEAD resolves, `git rev-parse --verify
# --quiet HEAD`, before it unstages: with a commit it runs `restore
# --staged -- PATH`, in a repository with no commit, where there is no
# HEAD to restore from, `rm --cached --force -- PATH`. A staged rename is
# unstaged through both of its paths.
module EditorGitUnstageTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  HEAD = "#{SAFE} -C /project --no-optional-locks rev-parse --verify --quiet HEAD"
  WORDS = "#{SAFE} --literal-pathspecs -C /project"
  WIDTH = 40

  # A panel row: the path, then the one letter in the second to last cell.
  #: (String, String) -> String
  def self.row(name, letter)
    "#{name}#{" " * (WIDTH - name.length - 2)}#{letter} "
  end

  # A trusted editor over a.txt in a repository at /project whose status
  # is the text and whose HEAD answers the text, the panel open.
  #: (String, String) -> Carat::Doubles::EditorHarness
  def self.panel(status, head)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\nplugin.git.width 40\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, status)
    h.processes.script(HEAD, head)
    h.open("a.txt")
    h.type(" gs")
    h.wait
    h
  end

  # The captured git commands after the panel opened: the first three ran the
  # root, the filter check, and the status.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.after_open(h)
    out = [""]
    out.clear
    i = 3
    while i < h.processes.captured.length
      out << h.processes.captured[i]
      i += 1
    end
    out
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
    t = Carat::Testing.new("editor_git_unstage")

    # Scenario "A repository with a commit unstages with restore".
    h = panel("A  b.txt\0", "0123456789abcdef\n")
    h.type("u")
    h.wait
    t.assert_equal([HEAD, "#{WORDS} restore --staged -- b.txt", TOPLEVEL, CONFIG, STATUS], after_open(h), "with a commit HEAD is checked, then the file is restored from the index, then the list is read again")

    # Scenario "A repository with no commit unstages with rm cached".
    h = panel("A  b.txt\0", "")
    h.type("u")
    h.wait
    t.assert_equal([HEAD, "#{WORDS} rm --cached --force -- b.txt", TOPLEVEL, CONFIG, STATUS], after_open(h), "with no commit HEAD does not resolve, so the file leaves the index with rm --cached --force")

    # Scenario "A file staged in a repository with no commit is edited and unstaged".
    h = panel("?? b.txt\0", "")
    h.processes.script(STATUS, "A  b.txt\0")
    h.type("s")
    h.wait
    t.assert_equal(["Staged", row("b.txt", "A")], panel_lines(h), "a file staged with no commit shows under Staged")
    h.processes.script(STATUS, "AM b.txt\0")
    h.type("R")
    h.wait
    t.assert_equal(["Staged", row("b.txt", "A"), "Changes", row("b.txt", "M")], panel_lines(h), "edited after it was staged it shows under both headings, each with its letter")
    h.processes.script(STATUS, "?? b.txt\0")
    h.type("u")
    h.wait
    t.assert_equal(["Changes", row("b.txt", "?")], panel_lines(h), "unstaged it is untracked again, under Changes")
    t.assert_equal(["#{WORDS} add -- b.txt", "#{WORDS} rm --cached --force -- b.txt"], [h.processes.captured[4], h.processes.captured[12]], "it was staged with add and unstaged with rm --cached --force, never restore")

    # Scenario "A staged rename is unstaged through both its paths".
    h = panel("R  n.txt\0o.txt\0", "0123456789abcdef\n")
    h.type("u")
    h.wait
    t.assert_equal([HEAD, "#{WORDS} restore --staged -- n.txt o.txt", TOPLEVEL, CONFIG, STATUS], after_open(h), "a staged rename is restored through its new and its original path")

    t.finish
  end
end

EditorGitUnstageTest.main if __FILE__ == $0
