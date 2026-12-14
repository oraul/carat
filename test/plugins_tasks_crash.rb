require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/fake_containers"
require_relative "../carat/doubles/fake_processes"
require_relative "../carat/doubles/fake_terminal"
require_relative "../carat/doubles/fixed_completions"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/doubles/manual_async"
require_relative "../carat/doubles/manual_clock"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/memory_queue"
require_relative "../carat/drivers/fiber_runner"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A task whose run raises (here a process port that cannot start a child)
# ends as a failure the owner hears: a plugin's task is delivered with the
# reason and gives its slot back, a program job tells its listener, and the
# child of a job is ended.
module PluginsTasksCrashTest
  # Processes whose children raise as they start.
  class Raising < Carat::Doubles::FakeProcesses
    # @rbs argv: Array[String]
    # @rbs environment: Hash[String, String]
    def begin_capture(argv, environment)
      raise "no pipe left"
    end

    # @rbs argv: Array[String]
    # @rbs environment: Hash[String, String]
    def begin_job(argv, environment)
      raise "no pipe left"
    end
  end

  # A plugin that submits a program task on demand and keeps what it heard.
  class Submitter < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?
    # @rbs @heard: Array[String]

    attr_reader :heard #: Array[String]

    #: () -> void
    def initialize
      @host = nil
      @heard = []
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "submitter", version: "1.0.0", api_version: "2.18",
        actions: {}, commands: {}, bindings: [],
        events: [], options: [], option_types: {}, filetypes: []
      )
    end

    #: (Carat::PluginApi::Host) -> void
    def activate(host)
      @host = host
    end

    # Submits a program task; whether the host took it.
    #: () -> bool
    def submit
      host = @host
      return false if host.nil?
      host.submit_task("program", ["git", "log"], "test task").ok
    end

    #: (Carat::PluginApi::TaskResult) -> void
    def on_task(result)
      @heard << (result.ok ? "ok" : "failed #{result.message}")
    end
  end

  # What a job told its owner.
  class Listening < Carat::Domain::JobListener
    # @rbs @ended: Array[String]

    attr_reader :ended_with #: Array[String]

    #: () -> void
    def initialize
      @ended_with = []
    end

    # @rbs status: Integer
    # @rbs failure: String
    def ended(status, failure)
      @ended_with << "#{status} #{failure}"
    end
  end

  # The task as the port takes it, typed as the base class: a subclass
  # handed whole to submit meets the other kinds of task and widens the
  # parameter of every submit (docs/spinel-notes.md).
  #: (Carat::Domain::AsyncTask) -> Carat::Domain::AsyncTask
  def self.as_task(job)
    job
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_tasks_crash")

    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 24, cols: 80)
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n"))
    processes = Raising.new
    processes.install("git")
    plugin = Submitter.new
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: config, processes: processes, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: runner, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [plugin])
    assembly.screen_presenter.enter
    assembly.open("a.txt")
    assembly.render(24, 80)
    assembly.plugins.idle

    # A plugin's program task that raised is delivered as a failure.
    t.assert_equal(true, plugin.submit, "the host takes the program task")
    runner.tick(0.0)
    t.assert_equal(["failed the task failed"], plugin.heard, "a task that raised is delivered to the plugin as a failure")

    # Its slot is given back: more than the plugin may hold at once ran.
    taken = 0
    20.times do
      taken += 1 if plugin.submit
      runner.tick(0.0)
    end
    t.assert_equal([20, 21], [taken, plugin.heard.length], "every failed task gives its slot back")

    # A program job that raised tells its listener.
    listening = Listening.new
    job = Carat::UseCases::ProgramJob.new(processes: processes, tasks: runner, listener: listening, argv: ["git", "log"], environment: {})
    runner.submit(as_task(job))
    runner.tick(0.0)
    t.assert_equal(["-1 the job failed"], listening.ended_with, "a job that raised tells its listener it failed")

    t.finish
  end
end

PluginsTasksCrashTest.main if __FILE__ == $0
