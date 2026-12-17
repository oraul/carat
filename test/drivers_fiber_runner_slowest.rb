require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The runner keeps the last 5 failures and the session's slowest step with
# its task label, what :tasks lists (docs/design.md section 8); it counts
# no overruns, and the per-tick overrun stays for the tests and the bench.
#
# Scenario: The runner keeps the last 5 failures, the oldest dropped.
# Scenario: The slowest step of the session is kept with its task label.
# Scenario: A step under the limit is never the slowest step.
# Scenario: The per-tick overrun is cleared by the next tick and the slowest step is not.
module DriversFiberRunnerSlowestTest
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

  # The task as the port takes it, typed as the base class (docs/spinel-notes.md).
  #: (Carat::Domain::AsyncTask) -> Carat::Domain::AsyncTask
  def self.as_task(job)
    job
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_slowest")
    limit = Carat::Drivers::FiberRunner::OVERRUN_SECONDS

    # Scenario: The runner keeps the last 5 failures, the oldest dropped.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    t.assert_equal([], runner.failed, "a runner that ran nothing has no failure")
    n = 1
    while n <= 7
      reason = "boom #{n}"
      runner.spawn { raise reason }
      runner.tick(0.0)
      n += 1
    end
    t.assert_equal(["A background task failed: boom 3", "A background task failed: boom 4", "A background task failed: boom 5", "A background task failed: boom 6", "A background task failed: boom 7"], runner.failed, "the last 5 failures are kept, oldest first")

    # Scenario: The slowest step of the session is kept with its task label.
    t.assert_equal([0.0, ""], [runner.slowest, runner.slowest_label], "no step ran past the limit yet")
    runner.submit(as_task(Step.new(clock, "Index files", 0.2)))
    runner.tick(0.0)
    t.assert_equal([true, true, "Index files"], [runner.slowest > 0.19, runner.slowest < 0.21, runner.slowest_label], "a step past the limit is the slowest, with its label")
    runner.submit(as_task(Step.new(clock, "Scan tags", 0.1)))
    runner.tick(0.0)
    t.assert_equal([true, "Index files"], [runner.slowest > 0.19, runner.slowest_label], "a faster step keeps the slowest")
    runner.submit(as_task(Step.new(clock, "Build index", 0.4)))
    runner.tick(0.0)
    t.assert_equal([true, true, "Build index"], [runner.slowest > 0.39, runner.slowest < 0.41, runner.slowest_label], "a new maximum replaces the slowest, with its label")
    runner.spawn { clock.advance(0.6) }
    runner.tick(0.0)
    t.assert_equal([true, ""], [runner.slowest > 0.59, runner.slowest_label], "a block task has no label")

    # Scenario: A step under the limit is never the slowest step.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    runner.submit(as_task(Step.new(clock, "Quick", limit / 2.0)))
    runner.tick(0.0)
    t.assert_equal([0.0, ""], [runner.slowest, runner.slowest_label], "a step under the limit is not kept")

    # Scenario: The per-tick overrun is cleared by the next tick and the slowest step is not.
    runner.submit(as_task(Step.new(clock, "Long", 0.3)))
    runner.tick(0.0)
    t.assert_equal([true, true], [runner.overrun > 0.29, runner.slowest > 0.29], "the tick reports the step and the session keeps it")
    runner.tick(0.0)
    t.assert_equal([0.0, true, "Long"], [runner.overrun, runner.slowest > 0.29, runner.slowest_label], "the next tick clears the overrun, the slowest step stays")

    t.finish
  end
end

DriversFiberRunnerSlowestTest.main if __FILE__ == $0
