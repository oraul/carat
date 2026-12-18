require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A task whose run raises ends as a cancelled one does: the runner has it
# abandon what it holds, tells it it crashed, and applies its empty result,
# so its owner learns the task is over.
module DriversFiberRunnerCrashTest
  # A task that raises and logs what the runner does with it afterwards.
  class Crashing < Carat::Domain::AsyncTask
    # @rbs @log: Array[String]

    #: (Array[String]) -> void
    def initialize(log)
      @log = log
    end

    #: () -> String
    def run
      @log << "run"
      raise "crashed on purpose"
    end

    #: (String) -> void
    def apply(result)
      @log << "apply #{result.length}"
    end

    #: () -> void
    def abandon
      @log << "abandon"
    end

    #: () -> bool
    def crashed
      @log << "crashed"
      false
    end
  end

  # Language services whose poll raises.
  class Failing < Carat::Doubles::FakeLanguageServices
    #: (Carat::Domain::EditorState) -> bool
    def poll(state)
      raise "poll failed"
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
    t = Carat::Testing.new("drivers_fiber_runner_crash")

    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    log = [""]
    log.clear
    runner.submit(as_task(Crashing.new(log)))
    runner.tick(0.0)
    t.assert_equal([["run", "abandon", "crashed", "apply 0"], 1, 0], [log, runner.failed.length, runner.running.length], "a task that raised abandons what it holds, is told it crashed, and applies an empty result")

    # The idle task whose slice raises is done, so the idle work starts again.
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 10, cols: 40)
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.defaults)
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: config, processes: Carat::Doubles::FakeProcesses.new, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: runner, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [])
    idle = Carat::Adapters::IdleTask.new(state: assembly.state, tasks: runner, clock: clock, services: Failing.new, notices: assembly.notices, show_completion: assembly.show_completion, completion_request: assembly.completions.shared_request, show_hover: assembly.show_hover, hover: assembly.hover, definition: assembly.definition, show_definition: assembly.show_definition, show_signature: assembly.show_signature, signature: assembly.signature, plugins: assembly.plugins)
    runner.submit(as_task(idle))
    runner.tick(0.0)
    t.assert_equal([true, 2, 0], [idle.done, runner.failed.length, runner.running.length], "an idle task whose slice raised is done")

    t.finish
  end
end

DriversFiberRunnerCrashTest.main if __FILE__ == $0
