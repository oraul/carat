require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A filter driver is a command a repository's own configuration names
# (filter.NAME.clean, .smudge, .process), which git runs on status, add,
# diff, blame, pull, and commit. Before the panel reads the status, stages
# a file, or asks the host to commit, the plugin reads `git config
# --includes --show-origin --show-scope --get-regexp` for those keys and
# refuses with a message while one comes from a scope the repository
# controls: its own file, a file that file includes, or config.worktree.
# The user's own global and system files, and a partial clone's
# remote.NAME.partialclonefilter, are not refused. A refused command runs
# no git beyond the check, so no filter runs.
module EditorGitFiltersTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  ADD = "#{SAFE} --literal-pathspecs -C /project add -- a.txt"
  HEAD = "#{SAFE} -C /project --no-optional-locks rev-parse --verify --quiet HEAD"
  RESTORE = "#{SAFE} --literal-pathspecs -C /project restore --staged -- a.txt"
  COMMIT = "#{SAFE} -c core.hooksPath=/dev/null -c commit.gpgsign=false commit -m fix a"
  LOCAL = "local\tfile:.git/config\tfilter.lfs.clean git-lfs clean -- %f\n"

  # A trusted editor over a.txt in a repository at /project whose
  # configuration answers the text for the filter keys, the panel not yet
  # opened.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.editor(config)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    configuration = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: configuration, rows: 24, cols: 80, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(CONFIG, config)
    h.processes.script(STATUS, "A  a.txt\0")
    h.processes.script(HEAD, "0123456789abcdef\n")
    h.open("a.txt")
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

  # The captured git commands that are not the root or the check.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.others(h)
    out = [""]
    out.clear
    h.processes.captured.each { |command| out << command unless command == TOPLEVEL || command == CONFIG }
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_filters")

    # Scenario "A filter driver of the repository's own file refuses the status".
    h = editor(LOCAL)
    h.type(" gs")
    h.wait
    t.assert_equal([TOPLEVEL, CONFIG], h.processes.captured, "the root and the check ran, and no status after them")
    t.assert_equal([true, true, 1], [h.message.include?("filter.lfs.clean"), h.state.message_error, panel_lines(h).length], "the message names the filter key and the panel's one row says so")
    t.assert_equal(true, panel_lines(h)[0].start_with?("git: refused"), "the row says the command was refused")

    # The three keys that run a command.
    ["clean", "smudge", "process"].each do |kind|
      h = editor("local\tfile:.git/config\tfilter.x.#{kind} cat\n")
      h.type(" gs")
      h.wait
      t.assert_equal([[TOPLEVEL, CONFIG], true], [h.processes.captured, h.message.include?("filter.x.#{kind}")], "filter.x.#{kind} of the repository's file is refused")
    end

    # Scenario "A filter driver of an included file or config.worktree refuses the status".
    h = editor("local\tfile:.git/extra\tfilter.x.smudge cat\n")
    h.type(" gs")
    h.wait
    t.assert_equal([TOPLEVEL, CONFIG], h.processes.captured, "a filter set through a file the repository's configuration includes is refused")
    h = editor("worktree\tfile:.git/config.worktree\tfilter.x.clean cat\n")
    h.type(" gs")
    h.wait
    t.assert_equal([TOPLEVEL, CONFIG], h.processes.captured, "a filter set in config.worktree is refused")

    # Scenario "The user's own configuration and a partial clone's filter are not refused".
    ["global\tfile:/home/me/.gitconfig\tfilter.lfs.clean git-lfs clean -- %f\n", "system\tfile:/etc/gitconfig\tfilter.lfs.smudge git-lfs smudge -- %f\n", "command\tcommand line:\tfilter.x.clean cat\n", "local\tfile:.git/config\tremote.origin.partialclonefilter blob:none\n", ""].each do |config|
      h = editor(config)
      h.type(" gs")
      h.wait
      t.assert_equal([[TOPLEVEL, CONFIG, STATUS], 2], [h.processes.captured, panel_lines(h).length], "the status runs for #{config.inspect}")
    end

    # A key holding an escape is shown safe.
    h = editor("local\tfile:.git/config\tfilter.a\e[31m.clean cat\n")
    h.type(" gs")
    h.wait
    t.assert_equal([false, false], [h.message.include?("\e"), panel_lines(h)[0].include?("\e")], "no escape of the key reaches the message or the panel")

    # Scenario "A filter driver refuses staging".
    h = editor("")
    h.type(" gs")
    h.wait
    h.processes.script(CONFIG, LOCAL)
    h.type("s")
    h.wait
    t.assert_equal([[STATUS], true, 2], [others(h), h.message.include?("filter.lfs.clean"), panel_lines(h).length], "s runs the check, then no add, and the list stays")
    h.type("u")
    h.wait
    t.assert_equal([STATUS, HEAD, RESTORE], others(h), "u runs no filter, so it is not refused")

    # Scenario "A filter driver refuses the commit".
    h = editor("")
    h.type(" gs")
    h.wait
    h.processes.script(CONFIG, LOCAL)
    h.type("c")
    h.type("fix a")
    h.type("<CR>")
    h.wait
    t.assert_equal([[STATUS], true], [others(h), h.message.include?("filter.lfs.clean")], "the commit is refused and no job runs")
    h.processes.script(CONFIG, "")
    h.type("c")
    h.type("fix a")
    h.type("<CR>")
    h.wait
    t.assert_equal(COMMIT, others(h)[1], "with no filter the commit runs after the check")

    # The check carries the safety words, the root, and no optional locks.
    h = editor("")
    h.type(" gs")
    h.wait
    t.assert_equal(true, h.processes.captured[1] == CONFIG, "the check is read-only: the safety words, -C ROOT, --no-optional-locks")

    t.finish
  end
end

EditorGitFiltersTest.main if __FILE__ == $0
