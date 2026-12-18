require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Closing the assembly, the way out of the loop on a signal as on a quit,
# cancels every task still running, so the child of a program task is
# ended and reaped as the editor quits.
module AdaptersEditorAssemblyCloseTest
  # A test plugin that submits a sleep task on an action.
  class Sleeper < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?

    #: () -> void
    def initialize
      @host = nil
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "sleeper", version: "1.0.0", api_version: "2.18",
        actions: { "plugin.sleeper.go" => "Submit a sleep task" },
        commands: {},
        bindings: ["keymap.normal <leader>kg plugin.sleeper.go"],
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
      host.submit_task("sleep", ["250"], "test task")
    end
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_editor_assembly_close")

    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Sleeper.new])
    h.open("a.txt")
    h.type(" kg")
    t.assert_equal(true, h.tasks.pending > 0, "a task runs before the assembly closes")
    h.assembly.close
    t.assert_equal(0, h.tasks.pending, "closing the assembly cancels the tasks still running")

    t.finish
  end
end

AdaptersEditorAssemblyCloseTest.main if __FILE__ == $0
