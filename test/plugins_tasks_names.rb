require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/plugins/finder/plugin"
require_relative "../carat/plugins/git_signs/plugin"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module PluginsTasksNamesTest
  # A test plugin that submits a sleep task under the label of each key
  # binding and reports the response in the message row.
  class Namer < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?

    #: () -> void
    def initialize
      @host = nil
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "namer", version: "1.0.0", api_version: "2.18",
        actions: {
          "plugin.namer.plain" => "Submit a task with a plain label",
          "plugin.namer.empty" => "Submit a task with an empty label",
          "plugin.namer.blank" => "Submit a task with a blank label",
          "plugin.namer.messy" => "Submit a task with control and format characters",
          "plugin.namer.long" => "Submit a task with a long label",
          "plugin.namer.wide" => "Submit a task with a wide label",
          "plugin.namer.bytes" => "Submit a task with a byte that is not UTF-8",
          "plugin.namer.padded" => "Submit a task with blanks around the label",
          "plugin.namer.pose" => "Submit a task whose label names another owner"
        },
        commands: {},
        bindings: ["keymap.normal <leader>np plugin.namer.plain", "keymap.normal <leader>ne plugin.namer.empty", "keymap.normal <leader>nb plugin.namer.blank", "keymap.normal <leader>nm plugin.namer.messy", "keymap.normal <leader>nl plugin.namer.long", "keymap.normal <leader>nw plugin.namer.wide", "keymap.normal <leader>ny plugin.namer.bytes", "keymap.normal <leader>nd plugin.namer.padded", "keymap.normal <leader>ns plugin.namer.pose"],
        events: [], options: [], option_types: {}, filetypes: []
      )
    end

    #: (Carat::PluginApi::Host) -> void
    def activate(host)
      @host = host
    end

    #: (String, Carat::PluginApi::Context) -> void
    def on_action(name, context)
      host = @host
      return if host.nil?
      case name
      when "plugin.namer.plain" then report(host.submit_task("sleep", ["250"], "build index"))
      when "plugin.namer.empty" then report(host.submit_task("sleep", ["250"], ""))
      when "plugin.namer.blank" then report(host.submit_task("sleep", ["250"], " \n\t "))
      when "plugin.namer.messy" then report(host.submit_task("sleep", ["250"], "a\nb\e[31m‎c"))
      when "plugin.namer.long" then report(host.submit_task("sleep", ["250"], "x" * 60))
      when "plugin.namer.wide" then report(host.submit_task("sleep", ["250"], "漢" * 25))
      when "plugin.namer.bytes" then report(host.submit_task("sleep", ["250"], "ok\xFFgo"))
      when "plugin.namer.padded" then report(host.submit_task("sleep", ["250"], "  tidy  "))
      when "plugin.namer.pose" then report(host.submit_task("sleep", ["250"], "editor: idle work"))
      end
      nil
    end

    private

    #: (Carat::PluginApi::Response) -> void
    def report(response)
      host = @host
      return if host.nil?
      host.message("#{response.ok ? "submitted" : "failed"} #{response.ok ? response.number : response.message}", !response.ok)
      nil
    end
  end

  # The owner and label of the newest running task, as "owner|label", or
  # "none" when no task runs.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.newest(h)
    list = h.tasks.running
    return "none" if list.empty?
    last = list[list.length - 1]
    "#{last.owner}|#{last.task_label}"
  end

  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Namer.new])
    h.open("a.txt")
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_tasks_names")

    # The host sets the owner to the plugin's name, and the label is the
    # plugin's own.
    # Scenario: The owner is the plugin's name
    h = editor
    h.type(" np")
    t.assert_equal(["submitted 1", "namer|build index"], [h.message, newest(h)], "a plugin's task is listed under its name and its label")
    h.type(" ns")
    t.assert_equal("namer|editor: idle work", newest(h), "a label that names another owner leaves the owner the plugin's own")

    # An empty label is refused, and nothing is submitted.
    # Scenario: An empty label is refused
    h = editor
    h.type(" ne")
    t.assert_equal(["failed A task needs a label", "none"], [h.message, newest(h)], "an empty label is refused")
    h.type(" nb")
    t.assert_equal(["failed A task needs a label", "none"], [h.message, newest(h)], "a label of blanks alone is refused")

    # The label is one line, safe, and at most 40 cells.
    # Scenario: A label is cleaned and cut
    h = editor
    h.type(" nm")
    t.assert_equal("namer|a b [31m c", newest(h), "control and format characters are shown as spaces")
    h.type(" nl")
    t.assert_equal("namer|#{"x" * 40}", newest(h), "a long label is cut at 40 cells")
    h.type(" nw")
    t.assert_equal("namer|#{"漢" * 20}", newest(h), "a wide label is cut at 40 cells, not 40 characters")
    h.type(" ny")
    t.assert_equal("namer|ok?go", newest(h), "a byte that is not UTF-8 is shown as a question mark")
    h.type(" nd")
    t.assert_equal("namer|tidy", newest(h), "blanks around the label are dropped")

    # The editor's own plugins name their tasks.
    files = Carat::Doubles::MemoryFiles.new
    files.put("docs/guide.md", "one\ntwo\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 24, cols: 80, plugins: [Carat::Plugins::Finder::Plugin.new])
    h.open("docs/guide.md")
    h.type("<Space>fg")
    t.assert_equal("finder|grep load", newest(h), "the grep picker's load is named")

    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/project")
    files.put("a.txt", "one\ntwo\n")
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    files.put(".git/refs/heads/main", "1111111\n")
    files.put(".git/logs/HEAD", "one entry\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::GitSigns::Plugin.new])
    h.processes.install("git")
    h.processes.script("git -c protocol.ext.allow=never -c core.fsmonitor=false symbolic-ref --short -q HEAD", "main\n")
    h.open("a.txt")
    h.wait
    h.type(":w<CR>")
    t.assert_equal("git_signs|git signs", newest(h), "git's ask for the signs is named")

    t.finish
  end
end

PluginsTasksNamesTest.main if __FILE__ == $0
