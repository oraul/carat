require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Every git argv of the git plugin carries the safety words, and the
# read-only ones (rev-parse, ls-files, cat-file, config, diff, blame,
# status) carry --no-optional-locks as well. Argv builds each argv, and
# safe? is the stub git's check: it fails an argv without the words, which
# the plugin never submits. A session of the panel (list, stage, unstage
# with and without a commit) is run against that check, every git command
# it captured.
module EditorGitWordsTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  HEAD = "#{SAFE} -C /project --no-optional-locks rev-parse --verify --quiet HEAD"
  READ_ONLY = ["rev-parse", "ls-files", "cat-file", "config", "diff", "blame", "status"]

  # The words of a command line, split at spaces.
  #: (String) -> Array[String]
  def self.words(line)
    line.split(" ")
  end

  # A trusted editor in a repository at /project, the panel open on a
  # modified file, a staged one, and a renamed one, HEAD answering the text.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.panel(head)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, " M a.txt\0A  b.txt\0R  n.txt\0o.txt\0")
    h.processes.script(HEAD, head)
    h.open("a.txt")
    h.type(" gs")
    h.wait
    h
  end

  # Every captured git command that the stub git would fail: one that is
  # not safe.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.failed(h)
    out = [""]
    out.clear
    h.processes.captured.each { |command| out << command unless Carat::Plugins::Git::Argv.safe?(words(command)) }
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_words")
    argv = Carat::Plugins::Git::Argv

    # Scenario "Every read-only git argv carries the safety words and no optional locks".
    READ_ONLY.each do |name|
      t.assert_equal("#{SAFE} -C /project --no-optional-locks #{name} x", argv.read("/project", [name, "x"]).join(" "), "#{name} runs from the root with the safety words and --no-optional-locks")
    end
    t.assert_equal(TOPLEVEL, argv.read("", ["rev-parse", "--show-toplevel"]).join(" "), "the root question has no -C, and still the words and --no-optional-locks")

    # Scenario "A command that is not read-only is not built as one".
    t.assert_equal([[], [], []], [argv.read("/project", ["add", "--", "x"]), argv.read("/project", ["commit", "-m", "x"]), argv.read("/project", [])], "add, commit, and no command are not built as read-only argvs")
    t.assert_equal("#{SAFE} --literal-pathspecs -C /project add -- x", argv.change("/project", ["add", "--", "x"]).join(" "), "a change of the index reads its paths literally and takes no lock option")
    t.assert_equal([[], [], [], [], []], [argv.change("/project", ["status"]), argv.change("/project", ["commit", "-m", "x"]), argv.change("/project", ["push"]), argv.change("/project", ["pull"]), argv.change("", ["add", "--", "x"])], "status, commit, push, pull, and a change with no root are not built as changes")

    # Scenario "A stub git fails an argv without the words".
    rows = [
      [SAFE + " --no-optional-locks status", true],
      [SAFE + " -C /project --no-optional-locks diff HEAD", true],
      [SAFE + " --literal-pathspecs -C /project rm --cached --force -- x", true],
      ["git status", false],
      ["git -c protocol.ext.allow=never status", false],
      [SAFE + " -C /project status", false],
      [SAFE + " -C /project blame --porcelain x", false],
      [SAFE + " commit -m x", false],
      ["git -c core.fsmonitor=false -c protocol.ext.allow=never --no-optional-locks status", false]
    ]
    rows.each do |row|
      line = row[0].to_s
      t.assert_equal(row[1] == true, argv.safe?(words(line)), "the stub git #{row[1] == true ? "runs" : "fails"} #{line}")
    end

    # Scenario "A session of the panel runs only safe git".
    h = panel("0123456789abcdef\n")
    h.type("s")
    h.wait
    h.type("ju")
    h.wait
    h.type("jju")
    h.wait
    t.assert_equal([[], 18], [failed(h), h.processes.captured.length], "listing, staging, and unstaging with a commit ran eighteen git commands, each with the words")
    h = panel("")
    h.type("ju")
    h.wait
    t.assert_equal([[], 8], [failed(h), h.processes.captured.length], "unstaging with no commit ran eight git commands, each with the words")

    t.finish
  end
end

EditorGitWordsTest.main if __FILE__ == $0
