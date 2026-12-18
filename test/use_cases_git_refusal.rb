require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The generic program requests, run_program and the program task, refuse a
# git argv whose subcommand is commit, push, or pull, however the global
# options before it are written, so a plugin cannot run what only the
# host's own requests run under their policy words. Any other subcommand
# still runs, and a word after -- or an argument that only reads like a
# subcommand is no subcommand.
module UseCasesGitRefusalTest
  WHY = "git commit, push, and pull run only through the host's own requests"

  # A test plugin that keeps its host so the test can send each argv by
  # both requests.
  class Sender < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?

    #: () -> void
    def initialize
      @host = nil
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "sender", version: "1.0.0", api_version: "2.18",
        actions: { "plugin.sender.wake" => "Activate the plugin" },
        commands: {},
        bindings: ["keymap.normal <leader>kw plugin.sender.wake"],
        events: [], options: [], option_types: {}, filetypes: []
      )
    end

    #: (Carat::PluginApi::Host) -> void
    def activate(host)
      @host = host
    end

    # What run_program answers for the words: "ok" or the failure message.
    #: (Array[String]) -> String
    def run(words)
      host = @host
      return "no host" if host.nil?
      response = host.run_program(words)
      response.ok ? "ok" : response.message
    end

    # What submit_task answers for the words as a program task: "ok" or the
    # failure message.
    #: (Array[String]) -> String
    def submit(words)
      host = @host
      return "no host" if host.nil?
      response = host.submit_task("program", words, "test task")
      response.ok ? "ok" : response.message
    end
  end

  # An editor over a.txt with the plugin active, git installed, /project
  # trusted.
  #: (Sender) -> Carat::Doubles::EditorHarness
  def self.editor(sender)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [sender])
    h.open("a.txt")
    h.processes.install("git")
    h.processes.install("echo")
    h.type(" kw")
    h
  end

  # The argv from a line of words separated by spaces.
  #: (String) -> Array[String]
  def self.words(line)
    line.split(" ")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_git_refusal")
    sender = Sender.new
    h = editor(sender)

    # Scenario "The generic requests refuse commit, push, and pull".
    refused = [
      "git commit -m x",
      "git push",
      "git pull --ff-only",
      "git -c core.hooksPath=/dev/null commit -m x",
      "git -C /project commit -m x",
      "git --no-pager push origin main",
      "git --git-dir /project/.git commit",
      "git --work-tree=/project pull",
      "git -c a=b -C /project --no-optional-locks push",
      "git --literal-pathspecs commit",
      "git -c alias.ci=commit ci -m x",
      "git -c alias.up=!git-push up",
      "git --config-env=alias.go=GO go"
    ]
    refused.each do |line|
      t.assert_equal([WHY, WHY], [sender.run(words(line)), sender.submit(words(line))], "#{line} is refused by run_program and by the program task")
    end
    t.assert_equal([0, []], [h.tasks.pending, h.processes.captured], "a refused request starts nothing and holds no task")

    # Scenario "Other git subcommands and words that only read like one still run".
    allowed = [
      "git status",
      "git log --grep commit",
      "git -C /project diff -- commit",
      "git cat-file -p HEAD:push",
      "git rev-parse --verify pull",
      "git -c protocol.ext.allow=never -c core.fsmonitor=false --no-optional-locks status --porcelain -z",
      "git -c core.pager=cat log"
    ]
    allowed.each do |line|
      t.assert_equal(["ok", "ok"], [sender.run(words(line)), sender.submit(words(line))], "#{line} is not refused")
      h.wait
    end

    # Scenario "A program other than git is not read as git".
    t.assert_equal(["ok", "ok"], [sender.run(["echo", "commit"]), sender.submit(["echo", "push"])], "a program that is not git runs whatever its words")

    t.finish
  end
end

UseCasesGitRefusalTest.main if __FILE__ == $0
