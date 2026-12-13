require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DriversFiberRunnerOverrunTest
  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_overrun")
    limit = Carat::Drivers::FiberRunner::OVERRUN_SECONDS

    # Over a manual clock a step takes the time the task advances it by.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    t.assert_equal([true, true], [limit > 0.0, limit <= 0.1], "the limit is a stated fraction of a second")
    runner.spawn { clock.advance(limit / 2.0) }
    runner.tick(0.0)
    t.assert_equal([0.0, 0], [runner.overrun, runner.overruns], "a step under the limit reports nothing")

    runner.spawn { clock.advance(0.3) }
    runner.tick(0.0)
    t.assert_equal([true, true, 1], [runner.overrun > 0.25, runner.overrun < 0.35, runner.overruns], "a task that never yields past the limit is reported by the tick that ran it")

    runner.spawn { clock.advance(0.0) }
    runner.tick(0.0)
    t.assert_equal([0.0, 1], [runner.overrun, runner.overruns], "the next tick clears the report and the count keeps the total")

    # The longest step of the tick is the one reported, each counted.
    runner.spawn { clock.advance(0.1) }
    runner.spawn { clock.advance(0.2) }
    runner.spawn { clock.advance(0.1) }
    runner.tick(0.0)
    t.assert_equal([true, true, 4], [runner.overrun > 0.15, runner.overrun < 0.25, runner.overruns], "the longest of several steps is reported and every one counted")

    # A task that parks between its slices is never reported, however long it
    # lives: the limit is on one step, not on the task.
    runner.spawn do
      i = 0
      while i < 10
        clock.advance(limit / 2.0)
        runner.pass
        i += 1
      end
    end
    i = 0
    longest = 0.0
    while i < 12
      runner.tick(0.0)
      longest = runner.overrun if runner.overrun > longest
      i += 1
    end
    t.assert_equal([0.0, 0], [longest, runner.running.length], "a task in slices under the limit is never reported")

    # Scenario: An overrun is reported
    # Over the real clock a busy loop that never parks is caught.
    real = Carat::Drivers::MonotonicClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: real)
    runner.spawn do
      stop = real.now + limit * 2.0
      while real.now < stop
      end
    end
    runner.tick(0.0)
    t.assert_equal([true, 1], [runner.overrun >= limit, runner.overruns], "a busy task is reported over the real clock")

    t.finish
  end
end

DriversFiberRunnerOverrunTest.main if __FILE__ == $0
