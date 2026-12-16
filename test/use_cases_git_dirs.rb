require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The directory check of the host reads the global options of a git argv
# before its subcommand: a -C directory, and the value of --git-dir or
# --work-tree (in the form --git-dir=VALUE too), must be an absolute path
# with no dot segment under a root of language.trusted_roots, or run_program
# and the program task refuse the argv with nothing started. Under the
# trusted root they run, since the repository git ends up reading is then
# one the editor trusts.
module UseCasesGitDirsTest
  WHY = "a git -C, --git-dir, or --work-tree directory is outside every root of language.trusted_roots"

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
    t = Carat::Testing.new("use_cases_git_dirs")
    sender = Sender.new
    h = editor(sender)

    # Scenario "A git-dir or a work-tree outside every trusted root is refused".
    refused = [
      "git --git-dir=/elsewhere/.git status",
      "git --git-dir /elsewhere/.git log",
      "git --work-tree /elsewhere status",
      "git --work-tree=/elsewhere status",
      "git -C /project --git-dir=/elsewhere/.git status",
      "git --git-dir=/project/.git --work-tree=/elsewhere status",
      "git --git-dir=.git status",
      "git --work-tree=sub status",
      "git --git-dir=/project/../elsewhere/.git status",
      "git --git-dir"
    ]
    refused.each do |line|
      t.assert_equal([WHY, WHY], [sender.run(words(line)), sender.submit(words(line))], "#{line} is refused by run_program and by the program task")
    end
    t.assert_equal([0, []], [h.tasks.pending, h.processes.captured], "a refused request starts nothing and holds no task")

    # Scenario "A git-dir or a work-tree under a trusted root runs".
    allowed = [
      "git --git-dir=/project/.git status",
      "git --git-dir /project/.git --work-tree /project status",
      "git -C /project --git-dir=/project/.git log",
      "git --work-tree=/project/sub status",
      "git status"
    ]
    allowed.each do |line|
      t.assert_equal(["ok", "ok"], [sender.run(words(line)), sender.submit(words(line))], "#{line} is not refused")
      h.wait
    end

    t.finish
  end
end

UseCasesGitDirsTest.main if __FILE__ == $0
