require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git panel stages and unstages the file under the cursor: s runs
# `git --literal-pathspecs add -- PATH` and u `restore --staged -- PATH`,
# each with the safety words and -C ROOT as a task of the async port, then
# the list is read again. A file named --help or :(glob)* is staged by
# itself: the argv holds its name after --, one path, as git reads it
# literally.
module EditorGitStageTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  HEAD = "#{SAFE} -C /project --no-optional-locks rev-parse --verify --quiet HEAD"
  CHANGES = " M a.txt\0?? --help\0?? :(glob)*\0A  s.txt\0"
  WIDTH = 40

  # The argv that stages the path.
  #: (String) -> String
  def self.add(path)
    "#{SAFE} --literal-pathspecs -C /project add -- #{path}"
  end

  # The argv that unstages the path.
  #: (String) -> String
  def self.restore(path)
    "#{SAFE} --literal-pathspecs -C /project restore --staged -- #{path}"
  end

  # A panel row: the path, then the one letter in the second to last cell.
  #: (String, String) -> String
  def self.row(name, letter)
    "#{name}#{" " * (WIDTH - name.length - 2)}#{letter} "
  end

  # A trusted editor over a.txt in a repository at /project whose status is
  # the text, the panel open.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.panel(status)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\nplugin.git.width 40\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, status)
    h.processes.script(HEAD, "0123456789abcdef\n")
    h.open("a.txt")
    h.type(" gs")
    h.wait
    h
  end

  # The captured git commands that run the subcommand, in order.
  #: (Carat::Doubles::EditorHarness, String) -> Array[String]
  def self.runs(h, subcommand)
    out = [""]
    out.clear
    h.processes.captured.each { |command| out << command if command.include?(" #{subcommand} ") }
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
    t = Carat::Testing.new("editor_git_stage")

    # Scenario "s stages the file under the cursor".
    h = panel(CHANGES)
    h.processes.script(STATUS, "A  a.txt\0?? --help\0?? :(glob)*\0A  s.txt\0")
    h.type("jjs")
    t.assert_equal([[], [], 1], [runs(h, "add"), runs(h, "restore"), h.tasks.pending], "s asks git as a task and returns: nothing ran yet")
    h.wait
    t.assert_equal([add("a.txt")], runs(h, "add"), "the add on the row of a.txt stages a.txt alone, with the safety words and -C ROOT")
    t.assert_equal(row("a.txt", "A"), panel_lines(h)[1], "the list is read again and shows the file staged under Staged")
    t.assert_equal([TOPLEVEL, CONFIG, STATUS, CONFIG, add("a.txt"), TOPLEVEL, CONFIG, STATUS], h.processes.captured, "git ran the root, the check, the status, the check, the add, then the root, the check, and the status again, and no other command")
    t.assert_equal("GIT_NO_LAZY_FETCH=1 GIT_ALLOW_PROTOCOL=", h.processes.environments[4], "the add runs with lazy fetching off and no transport allowed")

    # Scenario "A name that looks like an option or a pathspec stages itself".
    h = panel(CHANGES)
    h.type("jjjs")
    h.wait
    h.type("gg")
    h.type("jjjjjs")
    h.wait
    t.assert_equal([add("--help"), add(":(glob)*")], runs(h, "add"), "a file named --help and one named :(glob)* are each staged alone, after --")

    # Scenario "u unstages the file under the cursor".
    h = panel(CHANGES)
    h.type("u")
    h.wait
    t.assert_equal([[restore("s.txt")], []], [runs(h, "restore"), runs(h, "add")], "u on the staged s.txt restores it from the index alone")

    # A row that is no file stages nothing.
    h = panel("")
    h.type("s")
    h.wait
    t.assert_equal([[], []], [runs(h, "add"), runs(h, "restore")], "a clean tree has no row to stage")

    # Scenario "A failed add is shown and the list stays".
    h = panel(CHANGES)
    h.processes.time_out(add("a.txt"))
    h.type("jjs")
    h.wait
    t.assert_equal([true, 6], [h.message.include?("git:"), panel_lines(h).length], "an add that fails says so and the list stays")

    t.finish
  end
end

EditorGitStageTest.main if __FILE__ == $0
