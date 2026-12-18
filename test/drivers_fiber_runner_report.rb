require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# AsyncPort#report answers the listing :tasks shows, on demand and never per
# key (docs/design.md section 8): one row per failure, running task, and the
# session's slowest step, with the record header padded to the widest plus
# 2, the label padded to the widest plus 2, an age or duration right
# aligned, 2 cells, and the detail; a section with nothing is left out, and
# the editor's idle work is never listed as running. clear_report forgets
# the failures and the slowest step.
#
# Scenario: With nothing to report the listing is empty.
# Scenario: Failures, running tasks, and the slowest step are listed in columns.
# Scenario: A section with nothing is left out and an unlabelled task is named.
# Scenario: The editor's idle work is never listed as running.
# Scenario: Clearing the report forgets the failures and the slowest step.
# Scenario: The double answers the text a test sets and counts the clears.
module DriversFiberRunnerReportTest
  # A task that raises its reason, with a label.
  class Raising < Carat::Domain::AsyncTask
    # @rbs @label: String
    # @rbs @reason: String

    #: (String, String) -> void
    def initialize(label, reason)
      @label = label
      @reason = reason
    end

    #: () -> String
    def run
      raise @reason
    end

    #: (String) -> void
    def apply(result)
      nil
    end

    #: () -> String
    def label
      @label
    end
  end

  # A task whose one step takes the seconds it advances the clock by.
  class Step < Carat::Domain::AsyncTask
    # @rbs @clock: Carat::Doubles::ManualClock
    # @rbs @label: String
    # @rbs @seconds: Float

    #: (Carat::Doubles::ManualClock, String, Float) -> void
    def initialize(clock, label, seconds)
      @clock = clock
      @label = label
      @seconds = seconds
    end

    #: () -> String
    def run
      @clock.advance(@seconds)
      ""
    end

    #: (String) -> void
    def apply(result)
      nil
    end

    #: () -> String
    def label
      @label
    end
  end

  # A task that parks for a long time, with an owner and a label.
  class Parked < Carat::Domain::AsyncTask
    # @rbs @runner: Carat::Drivers::FiberRunner
    # @rbs @owner: String
    # @rbs @label: String

    #: (Carat::Drivers::FiberRunner, String, String) -> void
    def initialize(runner, owner, label)
      @runner = runner
      @owner = owner
      @label = label
    end

    #: () -> String
    def run
      @runner.sleep(1000.0)
      ""
    end

    #: (String) -> void
    def apply(result)
      nil
    end

    #: () -> String
    def owner
      @owner
    end

    #: () -> String
    def label
      @label
    end
  end

  # The task as the port takes it, typed as the base class (docs/spinel-notes.md).
  #: (Carat::Domain::AsyncTask) -> Carat::Domain::AsyncTask
  def self.as_task(job)
    job
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_report")

    # Scenario: With nothing to report the listing is empty.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    t.assert_equal("", runner.report, "a runner that ran nothing has an empty report")
    runner.submit(as_task(Step.new(clock, "Quick", 0.01)))
    runner.tick(0.0)
    t.assert_equal("", runner.report, "a step under the limit and a task that ended list nothing")

    # Scenario: Failures, running tasks, and the slowest step are listed in columns.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    runner.submit(as_task(Raising.new("Format buffer", "no formatter\nsecond line")))
    runner.submit(as_task(Step.new(clock, "Build index", 0.212)))
    runner.tick(0.0)
    clock.advance(120.0)
    runner.submit(as_task(Parked.new(runner, "git", "Fetch tags")))
    runner.tick(0.0)
    clock.advance(0.4)
    listing = ["Failed        Format buffer   2 min  no formatter", "Running       Fetch tags      0.4 s  git", "Slowest step  Build index    212 ms"].join("\n")
    t.assert_equal(listing, runner.report, "the failure, the running task, and the slowest step are rows of one listing")
    t.assert_equal(listing, runner.report, "a report changes nothing, so a second one is the same")

    # Scenario: A section with nothing is left out and an unlabelled task is named.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    runner.spawn { raise "boom\tnow" }
    runner.tick(0.0)
    clock.advance(0.9)
    t.assert_equal("Failed  background task  0.9 s  boom now", runner.report, "a block that raised is a background task, a tab in the reason is a space, and the other sections are left out")

    # Scenario: The editor's idle work is never listed as running.
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 10, cols: 40)
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.defaults)
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: config, processes: Carat::Doubles::FakeProcesses.new, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: runner, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [])
    assembly.screen_presenter.enter
    assembly.open("a.txt")
    assembly.render(10, 40)
    assembly.controller.pump(assembly.state)
    t.assert_equal([1, "editor", true], [runner.running.length, runner.running[0].owner, Carat::Domain::AsyncTask.new.listed?], "an idle read starts the idle task, which runs, and a task lists unless it says not")
    t.assert_equal("", runner.report, "the idle work is never listed")
    runner.submit(as_task(Parked.new(runner, "editor", "Reading view")))
    runner.tick(0.0)
    t.assert_equal("Running  Reading view  0.0 s  editor", runner.report, "another task of the editor is listed beside the idle work, which is not")

    # Scenario: Clearing the report forgets the failures and the slowest step.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    runner.submit(as_task(Raising.new("Format buffer", "no formatter")))
    runner.submit(as_task(Step.new(clock, "Build index", 0.3)))
    runner.submit(as_task(Parked.new(runner, "git", "Fetch tags")))
    runner.tick(0.0)
    runner.clear_report
    t.assert_equal([[], 0.0, "", "Running  Fetch tags  0.3 s  git"], [runner.failed, runner.slowest, runner.slowest_label, runner.report], "clearing forgets the failures and the slowest step, and the running task stays listed")

    # Scenario: The double answers the text a test sets and counts the clears.
    manual = Carat::Doubles::ManualAsync.new
    t.assert_equal(["", 0], [manual.report, manual.cleared], "a double that was told nothing reports nothing")
    manual.report_with("Failed  Job  1.0 s  broke")
    t.assert_equal("Failed  Job  1.0 s  broke", manual.report, "the double reports the text a test set")
    manual.clear_report
    t.assert_equal(["", 1], [manual.report, manual.cleared], "clearing empties the double's report and is counted")

    t.finish
  end
end

DriversFiberRunnerReportTest.main if __FILE__ == $0
