require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The commit is a host request with a fixed argv: `git commit -m MESSAGE`
# under the safety words, with hooks and signing off on the command line
# and GIT_EDITOR=true in the environment, run as a job on the async port.
# The git panel reads the message through a prompt on c, the job's first
# line says that hooks and signing are off, its exit status is shown, and
# the list is read again when it ends. The message is the request's only
# input, so a plugin cannot run a commit without the policy words, and one
# commit runs at a time, only under a trusted root.
module EditorGitCommitTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  NOTE = "git commit: hooks and signing are off for this commit"

  # The argv the host builds for the message.
  #: (String) -> String
  def self.commit(message)
    "#{SAFE} -c core.hooksPath=/dev/null -c commit.gpgsign=false commit -m #{message}"
  end

  # A test plugin that asks the host to commit, to prove the request with
  # no panel in between.
  class Committer < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?

    #: () -> void
    def initialize
      @host = nil
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "committer", version: "1.0.0", api_version: Carat::PluginApi::VERSION,
        actions: { "plugin.committer.wake" => "Activate the plugin" },
        commands: {},
        bindings: ["keymap.normal <leader>kw plugin.committer.wake"],
        events: [], options: [], option_types: {}, filetypes: []
      )
    end

    #: (Carat::PluginApi::Host) -> void
    def activate(host)
      @host = host
    end

    # "ok" when the host started the commit, else its message.
    #: (String) -> String
    def send_commit(message)
      host = @host
      return "no host" if host.nil?
      response = host.commit(message)
      response.ok ? "ok" : response.message
    end
  end

  # A trusted editor over a.txt in a repository at /project, the git panel
  # open, the commit scripted.
  #: (String, Committer) -> Carat::Doubles::EditorHarness
  def self.panel(roots, committer)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots #{roots}\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Git::Plugin.new, committer])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, "A  a.txt\0")
    h.open("a.txt")
    h
  end

  # Runs the message through the panel: c, the message, Enter.
  #: (Carat::Doubles::EditorHarness, String) -> void
  def self.type_commit(h, message)
    h.type("c")
    h.type(message)
    h.type("<CR>")
  end

  # The git commands run that are commits, in order.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.commits(h)
    out = [""]
    out.clear
    h.processes.captured.each { |command| out << command if command.include?(" commit -m ") }
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_commit")
    t.assert_equal([2, true], [Carat::PluginApi::MAJOR, Carat::PluginApi::MINOR >= 20], "the plugin API has 2.20, the version that adds the push and pull request")

    # Scenario "c reads the message through a prompt and commits as a job".
    # Scenario "c opens a prompt and the list is read again after the commit".
    h = panel("/project", Committer.new)
    h.processes.script(commit("fix a"), "[main 1a2b3c4] fix a\n")
    h.type(" gs")
    h.wait
    h.type("c")
    t.assert_equal([Carat::Domain::Mode::CMDLINE, []], [h.mode, commits(h)], "c opens a prompt for the message and runs nothing yet")
    h.type("fix a")
    h.type("<CR>")
    t.assert_equal([[], 1], [commits(h), h.tasks.pending], "Enter asks for the filter drivers first and starts no commit yet")
    h.wait
    t.assert_equal(true, h.state.message_history.to_s.include?(NOTE), "the job's first line says hooks and signing are off")
    t.assert_equal([commit("fix a")], commits(h), "git runs the host-built argv: the safety words, hooks and signing off, the message after -m")
    t.assert_equal("GIT_NO_LAZY_FETCH=1 GIT_ALLOW_PROTOCOL= GIT_EDITOR=true", h.processes.environments[4], "the commit runs with no editor, no transport, and lazy fetching off")
    t.assert_equal(["git commit done: [main 1a2b3c4] fix a", false], [h.message, h.state.message_error], "the exit status and the last line are shown when the job ends")
    t.assert_equal([TOPLEVEL, CONFIG, STATUS, CONFIG, commit("fix a"), TOPLEVEL, CONFIG, STATUS], h.processes.captured, "the filter check ran before the commit, and the list is read again when it ends")

    # Scenario "A commit that fails shows its status".
    h = panel("/project", Committer.new)
    h.processes.script(commit("fix a"), "nothing to commit\n")
    h.processes.exit_with(commit("fix a"), 1)
    h.type(" gs")
    h.wait
    type_commit(h, "fix a")
    h.wait
    t.assert_equal(["git commit failed with status 1: nothing to commit", true], [h.message, h.state.message_error], "a status that is not 0 is shown as an error with the last line")

    # Scenario "A line of the job is shown as safe text".
    h = panel("/project", Committer.new)
    h.processes.script(commit("fix a"), "done \e[31mred\e[0m ‮end\n")
    h.type(" gs")
    h.wait
    type_commit(h, "fix a")
    h.wait
    t.assert_equal(false, h.message.include?("\e"), "an escape of the job's output does not reach the message")

    # Scenario "A cancelled prompt and an empty message run nothing".
    h = panel("/project", Committer.new)
    h.type(" gs")
    h.wait
    h.type("c")
    h.type("<Esc>")
    h.wait
    t.assert_equal([], commits(h), "a cancelled prompt runs no commit")
    h.type("c")
    h.type("<CR>")
    h.wait
    t.assert_equal([[], true], [commits(h), h.message.include?("message")], "an empty message runs no commit and says why")

    # Scenario "One commit runs at a time": no key between the two requests
    # lets the port run the first job.
    committer = Committer.new
    h = panel("/project", committer)
    h.type(" kw")
    t.assert_equal(["ok", NOTE], [committer.send_commit("one"), h.message], "the request shows the job's first line at once")
    t.assert_equal(["A commit is already running", 1], [committer.send_commit("two"), h.tasks.pending], "a second commit while the first has not ended is refused and starts no second job")
    h.wait
    t.assert_equal([commit("one")], commits(h), "only the first commit ran")
    t.assert_equal("ok", committer.send_commit("three"), "a commit may start once the one before ended")
    h.wait
    t.assert_equal([commit("one"), commit("three")], commits(h), "the third commit ran after the first ended")

    # Scenario "The request builds the argv from the message alone".
    committer = Committer.new
    h = panel("/project", committer)
    h.type(" kw")
    t.assert_equal("ok", committer.send_commit("-m x --amend"), "a message that reads like options is accepted as one word")
    h.wait
    t.assert_equal([commit("-m x --amend")], commits(h), "the message is one word after -m, and no option of the plugin's reaches the argv")
    t.assert_equal(["A commit needs a message", "A commit needs a message"], [committer.send_commit(""), committer.send_commit("   ")], "an empty or blank message is refused")
    t.assert_equal("a message holding NUL cannot be run", committer.send_commit("a\0b"), "a message holding NUL is refused")

    # Scenario "A commit runs only under a trusted root".
    committer = Committer.new
    h = panel("/other", committer)
    h.type(" kw")
    t.assert_equal(["a program runs only under a root of language.trusted_roots", [], 0], [committer.send_commit("x"), h.processes.captured, h.tasks.pending], "outside a trusted root the commit starts nothing")

    t.finish
  end
end

EditorGitCommitTest.main if __FILE__ == $0
