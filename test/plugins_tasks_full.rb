require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/plugins/git_signs/plugin"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The refusal for lack of room, which a plugin holding 16 tasks gets, is said
# once, as Carat::PluginApi::TASKS_FULL: the host refuses with it, and git
# signs, which waits on such a refusal, compares to the same words.
module PluginsTasksFullTest
  # A test plugin that submits sleep tasks until the host refuses one and
  # reports the refusal's message.
  class Filler < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?

    #: () -> void
    def initialize
      @host = nil
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "filler", version: "1.0.0", api_version: "2.18",
        actions: {"plugin.filler.fill" => "Submit sleep tasks until one is refused"},
        commands: {},
        bindings: ["keymap.normal <leader>kf plugin.filler.fill"],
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
      last = ""
      i = 0
      while i < 20
        response = host.submit_task("sleep", ["10"], "test task")
        last = response.message unless response.ok
        i += 1
      end
      host.message(last, false)
      nil
    end
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_tasks_full")

    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Filler.new])
    h.open("a.txt")
    h.type(" kf")
    t.assert_equal([Carat::PluginApi::TASKS_FULL, "Too many tasks"], [h.message, Carat::PluginApi::TASKS_FULL], "the host refuses for lack of room with the words the API names")
    t.assert_equal(Carat::PluginApi::TASKS_FULL, Carat::Plugins::GitSigns::Plugin::FULL, "git signs waits on the same words")

    t.finish
  end
end

PluginsTasksFullTest.main if __FILE__ == $0
