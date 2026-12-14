require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module PluginsTasksCancelTest
  # A test plugin that submits a task, cancels it, and reports every
  # response and every result in the message row.
  class Canceller < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?
    # @rbs @last: Integer

    #: () -> void
    def initialize
      @host = nil
      @last = 0
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "canceller", version: "1.0.0", api_version: "2.18",
        actions: {
          "plugin.canceller.go" => "Submit a sleep task",
          "plugin.canceller.stop" => "Cancel the last task",
          "plugin.canceller.both" => "Submit a sleep task and cancel it",
          "plugin.canceller.far" => "Cancel a task that does not exist",
          "plugin.canceller.boom" => "Submit a sleep task and raise",
          "plugin.canceller.leave" => "Submit a sleep task and quit"
        },
        commands: { "Cgo" => "" },
        bindings: ["keymap.normal <leader>kg plugin.canceller.go", "keymap.normal <leader>kc plugin.canceller.stop", "keymap.normal <leader>kx plugin.canceller.both", "keymap.normal <leader>kf plugin.canceller.far", "keymap.normal <leader>kb plugin.canceller.boom", "keymap.normal <leader>kq plugin.canceller.leave"],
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
      when "plugin.canceller.go" then submit(host)
      when "plugin.canceller.stop" then report(host.cancel_task(@last))
      when "plugin.canceller.both" then both(host)
      when "plugin.canceller.far" then report(host.cancel_task(9999))
      when "plugin.canceller.boom" then boom(host)
      when "plugin.canceller.leave" then leave(host)
      end
      nil
    end

    #: (Carat::PluginApi::Command) -> void
    def on_command(command)
      host = @host
      return if host.nil?
      submit(host)
      nil
    end

    #: (Carat::PluginApi::TaskResult) -> void
    def on_task(result)
      host = @host
      return if host.nil?
      host.message("task #{result.id} done", false)
      nil
    end

    private

    #: (Carat::PluginApi::Host) -> void
    def both(host)
      submit(host)
      response = host.cancel_task(@last)
      host.message(response.ok ? "cancelled #{@last}" : "failed #{response.message}", !response.ok)
      nil
    end

    #: (Carat::PluginApi::Host) -> void
    def boom(host)
      submit(host)
      raise "boom"
    end

    #: (Carat::PluginApi::Host) -> void
    def leave(host)
      submit(host)
      host.run_ex("q")
    end

    #: (Carat::PluginApi::Host) -> void
    def submit(host)
      response = host.submit_task("sleep", ["250"], "test task")
      @last = response.number
      host.message("submitted #{response.number}", false)
      nil
    end

    #: (Carat::PluginApi::Response) -> void
    def report(response)
      host = @host
      return if host.nil?
      host.message(response.ok ? "cancelled ok" : "failed #{response.message}", !response.ok)
      nil
    end
  end

  # A second plugin that tries every task number, which cancels none of
  # the first plugin's tasks.
  class Sweeper < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?

    #: () -> void
    def initialize
      @host = nil
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "sweeper", version: "1.0.0", api_version: "2.18",
        actions: { "plugin.sweeper.sweep" => "Cancel every task number" },
        commands: {},
        bindings: ["keymap.normal <leader>ks plugin.sweeper.sweep"],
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
      host.run_ex("Cgo")
      cancelled = 0
      id = 1
      while id < 60
        cancelled += 1 if host.cancel_task(id).ok
        id += 1
      end
      host.message("swept #{cancelled}", false)
      nil
    end
  end

  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    plugins = [Canceller.new, Sweeper.new]
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, plugins)
    h.open("a.txt")
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_tasks_cancel")

    # Scenario: A cancel stops the task
    # Scenario "A plugin cancels a task": it never delivers its result.
    h = editor
    h.type(" kx")
    id = h.message.sub("cancelled ", "")
    t.assert_equal([true, 0], [h.message.start_with?("cancelled "), h.tasks.pending], "a task cancelled before its result arrives is stopped")
    h.wait
    t.assert_equal("cancelled #{id}", h.message, "and its result is never delivered")
    h.type(" kc")
    t.assert_equal("failed No task #{id}", h.message, "a task already cancelled is no task")
    h.type(" kf")
    t.assert_equal("failed No task 9999", h.message, "a task that never existed is refused")

    # A task that delivered its result is no task.
    h = editor
    h.type(" kg")
    id = h.message.sub("submitted ", "")
    h.type(" kc")
    t.assert_equal("failed No task #{id}", h.message, "a task that delivered its result is no task")

    # Another plugin cannot cancel the task, and its result still arrives.
    h = editor
    h.type(" ks")
    t.assert_equal(["swept 0", 1], [h.message, h.tasks.pending], "a plugin cancels only its own tasks")
    h.wait
    t.assert_equal([true, 0], [h.message.start_with?("task ") && h.message.end_with?(" done"), h.tasks.pending], "the owner's task still delivers its result")

    # A plugin disabled with a task running has it cancelled.
    h = editor
    h.type(" kb")
    t.assert_equal(["Plugin canceller disabled: boom", 0], [h.message, h.tasks.pending], "a plugin disabled with a task running has the task cancelled")
    h.wait
    t.assert_equal("Plugin canceller disabled: boom", h.message, "and no result is delivered")

    # Scenario: A deactivated plugin's tasks end
    # A plugin deactivated as the editor ends has its tasks cancelled.
    h = editor
    h.type(" kq")
    t.assert_equal([true, 0], [h.state.quit, h.tasks.pending], "a deactivated plugin's tasks are cancelled as the editor ends")

    t.finish
  end
end

PluginsTasksCancelTest.main if __FILE__ == $0
