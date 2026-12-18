require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module PluginsTasksTest
  # A test plugin that submits tasks from key bindings, reports every
  # response in the message row, and reports each result it receives.
  class Tasker < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?
    # @rbs @raises: bool

    #: () -> void
    def initialize
      @host = nil
      @raises = false
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "tasker", version: "1.0.0", api_version: "2.18",
        actions: {
          "plugin.tasker.go" => "Submit a sleep task",
          "plugin.tasker.kind" => "Submit a task of a kind the host lacks",
          "plugin.tasker.arg" => "Submit a sleep with a bad argument",
          "plugin.tasker.many" => "Submit more tasks than one plugin may run",
          "plugin.tasker.raise" => "Raise when the next result arrives"
        },
        commands: {},
        bindings: ["keymap.normal <leader>kg plugin.tasker.go", "keymap.normal <leader>kk plugin.tasker.kind", "keymap.normal <leader>ka plugin.tasker.arg", "keymap.normal <leader>km plugin.tasker.many", "keymap.normal <leader>kr plugin.tasker.raise"],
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
      when "plugin.tasker.go" then report(host.submit_task("sleep", ["250"], "test task"))
      when "plugin.tasker.kind" then report(host.submit_task("walk", [], "test task"))
      when "plugin.tasker.arg" then report(host.submit_task("sleep", ["soon"], "test task"))
      when "plugin.tasker.many" then many(host)
      when "plugin.tasker.raise" then @raises = true
      end
      nil
    end

    #: (Carat::PluginApi::TaskResult) -> void
    def on_task(result)
      raise "boom" if @raises
      host = @host
      return if host.nil?
      host.message("task #{result.id} #{result.ok ? "ok" : "failed"} #{result.text.inspect}", !result.ok)
      nil
    end

    private

    #: (Carat::PluginApi::Host) -> void
    def many(host)
      accepted = 0
      last = ""
      i = 0
      while i < 20
        response = host.submit_task("sleep", ["10"], "test task")
        if response.ok
          accepted += 1
        else
          last = response.message
        end
        i += 1
      end
      host.message("accepted #{accepted}: #{last}", false)
      nil
    end

    #: (Carat::PluginApi::Response) -> void
    def report(response)
      host = @host
      return if host.nil?
      host.message("#{response.ok ? "submitted" : "failed"} #{response.ok ? response.number : response.message}", !response.ok)
      nil
    end
  end

  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    plugins = [Tasker.new]
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, plugins)
    h.open("a.txt")
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_tasks")

    # Scenario: A result is delivered on the editor thread
    # Scenario "A plugin submits a task": the task waits for a tick, and the
    # tick delivers its result to the plugin, on the editor thread.
    h = editor
    h.type(" kg")
    submitted = h.message
    id = submitted.sub("submitted ", "")
    t.assert_equal([true, 1], [submitted.start_with?("submitted "), h.tasks.pending], "a task submitted through the host waits for a tick")
    h.wait
    t.assert_equal(["task #{id} ok \"\"", 0], [h.message, h.tasks.pending], "the tick delivers the task's result to the plugin, naming the task")
    h.wait
    t.assert_equal("task #{id} ok \"\"", h.message, "the result is delivered once")

    # The host refuses a task it cannot run, with a reason, and runs nothing.
    h = editor
    h.type(" kk")
    t.assert_equal(["failed No task kind walk", 0], [h.message, h.tasks.pending], "an unknown kind is refused")
    h.type(" ka")
    t.assert_equal(["failed sleep takes milliseconds, 1 to 60000", 0], [h.message, h.tasks.pending], "a sleep that is not a number of milliseconds is refused")

    # One plugin holds at most 16 tasks.
    h = editor
    h.type(" km")
    t.assert_equal(["accepted 16: Too many tasks", 16], [h.message, h.tasks.pending], "a plugin holds at most 16 tasks")

    # A plugin that raises in on_task is disabled, as in any plugin call.
    h = editor
    h.type(" kr kg")
    h.wait
    t.assert_equal(["Plugin tasker disabled: boom", false], [h.message, h.plugins.enabled?("tasker")], "a plugin that raises when a result arrives is disabled")

    # A task answers for its plugin and its id itself: it is owned by one
    # plugin, matches its own id of that plugin alone, cancels itself on the
    # port it is handed, and reports its result, or why it failed, to the
    # plugin that submitted it.
    h = editor
    h.type(" kk")
    job = Carat::UseCases::PluginTask.new(owner: "tasker", label: "mine", kind: "sleep", milliseconds: 5, argv: [], environment: {}, tasks: h.tasks, read: Carat::UseCases::ProgramRead.new(processes: h.processes, tasks: h.tasks), requests: h.assembly.task_requests)
    job.numbered(7)
    t.assert_equal([true, false], [job.owned_by?("tasker"), job.owned_by?("sweeper")], "a task is owned by the plugin that submitted it")
    t.assert_equal([true, false, false], [job.matches?(7, "tasker"), job.matches?(7, "sweeper"), job.matches?(8, "tasker")], "a task matches its own id of its own plugin alone")
    job.cancelled_on(h.tasks)
    t.assert_equal([7], h.tasks.cancels, "a task cancels itself on the port under its id")
    h.assembly.task_requests.deliver(job, "later")
    t.assert_equal("task 7 ok \"later\"", h.message, "a task reports its text to its plugin under its id")
    job.crashed
    h.assembly.task_requests.deliver(job, "")
    t.assert_equal("task 7 failed \"\"", h.message, "a task reports why it failed to its plugin under its id")

    t.finish
  end
end

PluginsTasksTest.main if __FILE__ == $0
