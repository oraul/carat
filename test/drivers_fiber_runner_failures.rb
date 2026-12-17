require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The port answers the first failure of a task as one line of text,
# "<label> failed: <first line of the reason>" ("A background task failed:
# ..." for a task with no label), taken once, and "" when there is none, so
# the input controller can raise one notification (docs/design.md section
# 8) and a key never allocates for it.
#
# Scenario: A task that raised is taken once as its label and its reason.
# Scenario: A task with no label is named a background task.
# Scenario: The first failure wins and the text is one line, cut.
# Scenario: With no failure a take allocates nothing.
module DriversFiberRunnerFailuresTest
  # A task that raises its message, with a label.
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

  # The task as the port takes it, typed as the base class (docs/spinel-notes.md).
  #: (Carat::Domain::AsyncTask) -> Carat::Domain::AsyncTask
  def self.as_task(job)
    job
  end

  # The bytes count takes of a port with no failure cost, the reading of the
  # figure itself included, -1 when a collection ran.
  #: (Carat::Drivers::FiberRunner, Integer) -> Integer
  def self.cost(runner, count)
    cycle = GC.stat("cycle")
    before = GC.stat("bytes")
    n = 0
    while n < count
      runner.take_failure
      n += 1
    end
    after = GC.stat("bytes")
    cycle == GC.stat("cycle") ? after - before : -1
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_failures")
    clock = Carat::Doubles::ManualClock.new

    # Scenario: A task that raised is taken once as its label and its reason.
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    t.assert_equal("", runner.take_failure, "a port that ran nothing has no failure")
    runner.submit(as_task(Raising.new("Format buffer", "no formatter")))
    runner.tick(0.0)
    t.assert_equal(["Format buffer failed: no formatter", ""], [runner.take_failure, runner.take_failure], "a failed task is taken once")

    # Scenario: A task with no label is named a background task.
    runner.submit(as_task(Raising.new("", "disk full")))
    runner.tick(0.0)
    t.assert_equal("A background task failed: disk full", runner.take_failure, "a task with no label is named a background task")
    runner.spawn { raise "bare block" }
    runner.tick(0.0)
    t.assert_equal("A background task failed: bare block", runner.take_failure, "a block that raised is a task with no label")

    # Scenario: The first failure wins and the text is one line, cut.
    runner.submit(as_task(Raising.new("First", "one\ntwo")))
    runner.submit(as_task(Raising.new("Second", "other")))
    runner.tick(0.0)
    t.assert_equal(["First failed: one", ""], [runner.take_failure, runner.take_failure], "the first failure wins and only the first line of its reason is kept")
    runner.submit(as_task(Raising.new("Long", "x" * 500)))
    runner.tick(0.0)
    taken = runner.take_failure
    t.assert_equal([Carat::Drivers::FiberRunner::FAILURE_LIMIT, "Long failed: xxx"], [taken.bytesize, taken[0, 16]], "a long reason is cut at the limit")

    # Scenario: With no failure a take allocates nothing.
    # The figure's own reading costs bytes, so the takes are the difference
    # between a run of 200 and a run of none, the least of a few tries that
    # no collection spoiled.
    bare = 1_000_000
    taking = 1_000_000
    tries = 0
    while tries < 5
      spent = cost(runner, 0)
      bare = spent if spent >= 0 && spent < bare
      spent = cost(runner, 200)
      taking = spent if spent >= 0 && spent < taking
      tries += 1
    end
    t.assert_equal(0, taking - bare, "a take with no failure allocates nothing")

    t.finish
  end
end

DriversFiberRunnerFailuresTest.main if __FILE__ == $0
