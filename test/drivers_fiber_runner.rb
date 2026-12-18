require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DriversFiberRunnerTest
  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner")
    runner = Carat::Drivers::FiberRunner.new(clock: Carat::Drivers::MonotonicClock.new)

    # spawn makes a task a fiber that starts at the first tick; pass hands the
    # turn back, so tasks interleave one step per tick.
    log = []
    first = runner.spawn do
      log << "a1"
      runner.pass
      log << "a2"
      runner.pass
      log << "a3"
    end
    second = runner.spawn do
      log << "b1"
      runner.pass
      log << "b2"
    end
    t.assert_equal([1, 2, 2, []], [first, second, runner.running.length, log], "spawn answers ids and starts nothing before a tick")
    left = runner.tick(0.0)
    t.assert_equal([["a1", "b1"], 0.0], [log, left], "the first tick starts each task and answers no wait left")
    runner.tick(0.0)
    t.assert_equal([["a1", "b1", "a2", "b2"], 1], [log, runner.running.length], "a pass lets the next task step, and an ended task is dropped")
    runner.tick(0.0)
    t.assert_equal([["a1", "b1", "a2", "b2", "a3"], 0], [log, runner.running.length], "the last task ends and none is left")
    t.assert_equal(0.0, runner.tick(0.0), "a tick with no task answers at once")

    # A task spawned by a task starts at the next tick.
    log = []
    runner.spawn do
      log << "outer"
      runner.spawn { log << "inner" }
      runner.pass
      log << "outer again"
    end
    runner.tick(0.0)
    t.assert_equal(["outer"], log, "a task spawned in a tick waits for the next one")
    runner.tick(0.0)
    t.assert_equal(["outer", "outer again", "inner"], log, "the spawned task starts at the next tick, after the older one")

    # pass outside a task is a no-op.
    runner.pass
    t.assert_equal(0, runner.running.length, "pass outside a task parks nothing")

    # A task that raises ends alone: the others go on and tick does not raise.
    log = []
    runner.spawn { raise "boom" }
    runner.spawn { log << "after" }
    runner.tick(0.0)
    t.assert_equal([["after"], 1, 0], [log, runner.failed.length, runner.running.length], "a raising task is dropped and counted, the next one runs")

    t.finish
  end
end

DriversFiberRunnerTest.main if __FILE__ == $0
