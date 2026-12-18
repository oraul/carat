require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DriversFiberRunnerNamesTest
  # A task that sleeps a second under the owner and label it was given.
  class Waiting < Carat::Domain::AsyncTask
    # @rbs @tasks: Carat::Ports::AsyncPort
    # @rbs @who: String
    # @rbs @what: String

    #: (Carat::Ports::AsyncPort, String, String) -> void
    def initialize(tasks, who, what)
      @tasks = tasks
      @who = who
      @what = what
    end

    #: () -> String
    def owner
      @who
    end

    #: () -> String
    def label
      @what
    end

    #: () -> String
    def run
      @tasks.sleep(1.0)
      ""
    end

    #: (String) -> void
    def apply(result)
    end
  end

  # A task that names nothing.
  class Quiet < Carat::Domain::AsyncTask
    #: () -> String
    def run
      ""
    end

    #: (String) -> void
    def apply(result)
    end
  end

  # Whether the block raises NotImplementedError, which is not a StandardError.
  #: () -> bool
  def self.unimplemented
    begin
      yield
    rescue NotImplementedError
      return true
    end
    false
  end

  # Each running task as "id|owner|label|started".
  #: (Array[Carat::Domain::RunningTask]) -> Array[String]
  def self.describe(list)
    out = []
    list.each { |r| out << "#{r.id}|#{r.owner}|#{r.task_label}|#{r.submitted_at}" }
    out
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
    t = Carat::Testing.new("drivers_fiber_runner_names")

    # The base names nothing, and the port's list is the adapter's.
    quiet = Quiet.new
    t.assert_equal(["", ""], [quiet.owner, quiet.label], "a task that names nothing has an empty owner and label")
    t.assert_true(unimplemented { Carat::Ports::AsyncPort.new.running }, "the port's running is the adapter's")

    # The fiber runner stamps the start at submit and lists a task from its
    # submit to its end or its cancel.
    # Scenario: A running task is listed with its names
    # Scenario: A cancelled or ended task is not listed
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    t.assert_equal([], describe(runner.running), "nothing runs before a submit")
    clock.advance(3.0)
    runner.submit(as_task(Waiting.new(runner, "editor", "git signs")))
    clock.advance(2.0)
    runner.submit(as_task(Waiting.new(runner, "finder", "grep load")))
    t.assert_equal(["1|editor|git signs|3.0", "2|finder|grep load|5.0"], describe(runner.running), "a task is listed from its submit, with its start time")
    runner.tick(0.0)
    t.assert_equal(["1|editor|git signs|3.0", "2|finder|grep load|5.0"], describe(runner.running), "a task that parks is still listed")
    runner.cancel(1)
    t.assert_equal(["2|finder|grep load|5.0"], describe(runner.running), "a cancelled task is no longer listed, before the next tick")
    clock.advance(2.0)
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal([], describe(runner.running), "an ended task is no longer listed")
    runner.submit(as_task(Quiet.new))
    t.assert_equal(["3|||7.0"], describe(runner.running), "a task that names nothing is listed with empty names")
    t.assert_equal(2.5, runner.running[0].age(9.5), "age is the time since the start")

    # The double lists what waits for a tick, at the time it was given.
    manual = Carat::Doubles::ManualAsync.new
    manual.stamp_at(4.0)
    manual.submit(as_task(Waiting.new(manual, "plugin", "build")))
    manual.stamp_at(6.5)
    gone = manual.submit(as_task(Waiting.new(manual, "editor", "idle work")))
    t.assert_equal(["1|plugin|build|4.0", "2|editor|idle work|6.5"], describe(manual.running), "the double lists its queued tasks")
    manual.cancel(gone)
    t.assert_equal(["1|plugin|build|4.0"], describe(manual.running), "a cancelled task leaves the double's list")
    manual.tick(0.0)
    t.assert_equal([], describe(manual.running), "a task the double ran leaves its list")

    # A program job belongs to the editor and says which program it runs.
    fake = Carat::Doubles::FakeProcesses.new
    job = Carat::UseCases::ProgramJob.new(processes: fake, tasks: manual, listener: Carat::Domain::JobListener.new, argv: ["git", "fetch"], environment: {})
    t.assert_equal(["editor", "program git"], [job.owner, job.label], "a program job is named after its program")

    # The idle work, over the editor's own assembly and the real runner.
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    pace = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: pace, rows: 10, cols: 40)
    idle_runner = Carat::Drivers::FiberRunner.new(clock: pace)
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.defaults)
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: pace, files: files, config: config, processes: Carat::Doubles::FakeProcesses.new, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: idle_runner, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [])
    assembly.screen_presenter.enter
    assembly.open("a.txt")
    assembly.render(10, 40)
    assembly.controller.pump(assembly.state)
    listed = idle_runner.running
    t.assert_equal([1, "editor", "idle work"], [listed.length, listed[0].owner, listed[0].task_label], "the idle work is named")

    t.finish
  end
end

DriversFiberRunnerNamesTest.main if __FILE__ == $0
