require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git plugin pushes and pulls the current branch with a command and a
# key each, as jobs of the host's transport request: the key asks and
# returns, the job's lines are shown as untrusted text and its exit status
# is reported, a cancel ends the job and lets the next one start, and when
# a job ends the branch segment of git_signs, whose ahead and behind counts
# a push or a pull changes, and the panel's list, when it is open, are read
# again. Over the process double, with git answering what each test
# scripted.
module EditorGitPushPullTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  POLICY = "-c core.hooksPath=/dev/null -c core.sshCommand=ssh -o BatchMode=yes -c credential.helper= -c core.askPass= -c push.gpgSign=false -c merge.verifySignatures=false -c gpg.program= -c gpg.ssh.program="
  PUSH = "#{SAFE} #{POLICY} push"
  PULL = "#{SAFE} #{POLICY} pull --ff-only --no-edit"
  BRANCH = "#{SAFE} symbolic-ref --short -q HEAD"
  COUNTS = "#{SAFE} rev-list --left-right --count HEAD...@{upstream}"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"

  # The segment of git_signs, "" for none.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.segment(h)
    segments = h.assembly.plugin_ui.segments
    segments.key?("git_signs") ? segments["git_signs"].to_s : ""
  end

  # A trusted editor over a.txt in a repository on branch main, one commit
  # ahead of its upstream, the git plugin and git_signs registered.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.editor(roots)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots #{roots}\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Git::Plugin.new, Carat::Plugins::GitSigns::Plugin.new])
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    h.processes.script(COUNTS, "1\t0\n")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, " M a.txt\0")
    h.open("a.txt")
    h.wait
    h
  end

  # Lets the tasks and the jobs run, and what they cause, to their end.
  #: (Carat::Doubles::EditorHarness) -> void
  def self.settle(h)
    6.times { h.wait }
  end

  # The git commands run that are a push or a pull, in order.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.runs(h)
    out = [""]
    out.clear
    h.processes.captured.each { |command| out << command if command == PUSH || command == PULL }
    out
  end

  def self.main
    t = Carat::Testing.new("editor_git_push_pull")

    # Scenario "A command pushes as a job".
    h = editor("/project")
    t.assert_equal("± main ↑1", segment(h), "the segment shows the commit ahead before the push")
    h.processes.script(PUSH, "Everything up-to-date\n")
    h.type(":GitPush<CR>")
    t.assert_equal([[], 1], [runs(h), h.tasks.pending], "the command asks the host for the job and returns: nothing ran yet")
    h.type("l")
    t.assert_equal([0, 1], h.cursor, "keys are handled while the job waits")
    settle(h)
    t.assert_equal([PUSH], runs(h), "git runs the host-built push")
    t.assert_equal(["git push done: Everything up-to-date", false], [h.message, h.state.message_error], "the last line and the exit status are shown when the job ends")

    # Scenario "A key pushes, a key pulls".
    h = editor("/project")
    h.type(" gp")
    settle(h)
    t.assert_equal([PUSH], runs(h), "<leader>gp pushes")
    h.type(" gl")
    settle(h)
    t.assert_equal([PUSH, PULL], runs(h), "<leader>gl pulls, fast-forward only")
    h = editor("/project")
    h.type(":GitPull<CR>")
    settle(h)
    t.assert_equal([PULL], runs(h), "the command :GitPull pulls")

    # Scenario "The job's lines are untrusted text and its status is reported".
    h = editor("/project")
    h.processes.script(PUSH, "remote: \e[31mred\e[0m ‮end\n")
    h.processes.exit_with(PUSH, 1)
    h.type(" gp")
    settle(h)
    t.assert_equal([false, true, true], [h.message.include?("\e"), h.message.start_with?("git push failed with status 1: remote: "), h.state.message_error], "a failing status is an error and no escape reaches the message row")

    # Scenario "A cancel ends the job".
    h = editor("/project")
    h.type(":GitPush<CR>")
    t.assert_equal(1, h.tasks.pending, "the push waits for its turn")
    h.type(":GitCancel<CR>")
    t.assert_equal([0, [], "git: Cancelled the push"], [h.tasks.pending, runs(h), h.message], "a cancel stops the job before it runs and says so")
    h.type(":GitCancel<CR>")
    t.assert_equal("git: No push or pull is running", h.message, "a cancel with nothing running says so")
    h.type(":GitPull<CR>")
    settle(h)
    t.assert_equal([PULL], runs(h), "a pull starts after the cancel")

    # Scenario "The branch counts are read again when a job ends".
    h = editor("/project")
    h.processes.script(COUNTS, "0\t0\n")
    h.type(" gp")
    settle(h)
    t.assert_equal("± main", segment(h), "the segment drops the ahead count once the push ended")
    h.processes.script(COUNTS, "0\t3\n")
    h.type(" gl")
    settle(h)
    t.assert_equal("± main ↓3", segment(h), "and shows the behind count the pull left")

    # Scenario "The panel's list is read again when a job ends".
    h = editor("/project")
    h.type(" gs")
    settle(h)
    before = h.processes.captured.length
    h.type(" gp")
    settle(h)
    t.assert_equal(true, h.processes.captured.slice(before, h.processes.captured.length - before).include?(STATUS), "an open panel lists the changed files again after the push")

    # Scenario "A push runs only under a trusted root".
    h = editor("/other")
    h.type(" gp")
    settle(h)
    t.assert_equal([[], true], [runs(h), h.message.include?("language.trusted_roots")], "outside a trusted root nothing runs and the message says why")

    t.finish
  end
end

EditorGitPushPullTest.main if __FILE__ == $0
