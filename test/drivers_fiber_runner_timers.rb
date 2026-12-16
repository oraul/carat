require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DriversFiberRunnerTimersTest
  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_timers")

    # Over a manual clock the wait is a sleep of the clock: it lasts to the
    # next timer when that is sooner than the timeout.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    log = []
    runner.spawn do
      log << "start"
      runner.sleep(1.0)
      log << "end"
    end
    runner.tick(5.0)
    t.assert_equal([["start"], 1.0], [log, clock.now], "a tick sleeps to the next timer, not to its timeout")
    runner.tick(5.0)
    t.assert_equal([["start", "end"], 6.0], [log, clock.now], "the due timer wakes the task, and the idle tick then sleeps its timeout")

    # A timeout shorter than the timer bounds the wait.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    log = []
    runner.spawn do
      runner.sleep(2.0)
      log << "end"
    end
    i = 0
    while i < 4
      runner.tick(0.5)
      i += 1
    end
    t.assert_equal([[], 2.0, 1], [log, clock.now, runner.running.length], "four ticks of half a second reach the timer and the task still sleeps")
    runner.tick(0.5)
    t.assert_equal([["end"], 0], [log, runner.running.length], "the next tick finds the timer due and the task ends")

    # Timers wake in the order they fall due.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    log = []
    runner.spawn do
      runner.sleep(0.3)
      log << "slow"
    end
    runner.spawn do
      runner.sleep(0.1)
      log << "fast"
    end
    runner.tick(1.0)
    runner.tick(1.0)
    t.assert_equal([["fast"], 0.3], [log, clock.now], "the earlier timer wakes first and the wait runs on to the later one")
    runner.tick(1.0)
    t.assert_equal(["fast", "slow"], log, "then the later one")

    # A ready task, one that passed, keeps the tick from waiting at all.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    steps = []
    runner.spawn do
      steps << 1
      runner.pass
      steps << 2
    end
    runner.tick(5.0)
    t.assert_equal([[1], 0.0], [steps, clock.now], "a task that passed is ready, so the tick does not wait")
    runner.tick(5.0)
    t.assert_equal([[1, 2], 5.0], [steps, clock.now], "with nothing left the tick waits its timeout")

    # A sleep with no seconds, or outside a task, parks nothing.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    log = []
    runner.sleep(3.0)
    runner.spawn do
      runner.sleep(0.0)
      log << "done"
    end
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal([["done"], 0.0], [log, clock.now], "a zero sleep ends at the next tick and sleep outside a task returns at once")

    # Over the real clock: the wait is real, bounded by the timeout and by
    # the timer, and a parked handle does not hide a due timer.
    real = Carat::Drivers::MonotonicClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: real)
    start = real.now
    runner.tick(0.1)
    waited = real.now - start
    t.assert_equal([true, true], [waited >= 0.08, waited < 0.5], "an idle tick sleeps about its timeout")
    reader, writer = IO.pipe
    log = []
    runner.spawn do
      runner.wait_readable(reader)
      log << "read"
    end
    runner.spawn do
      runner.sleep(0.15)
      log << "timer"
    end
    runner.tick(0.0)
    start = real.now
    runner.tick(5.0)
    waited = real.now - start
    t.assert_equal([true, true], [waited >= 0.1, waited < 1.0], "a parked handle and a timer: the wait ends at the timer")
    runner.tick(0.0)
    t.assert_equal(["timer"], log, "the timer's task ran and the handle's still waits")
    writer.write("x")
    runner.tick(0.1)
    runner.tick(0.0)
    t.assert_equal(["timer", "read"], log, "the handle wakes its task when it can be read")

    t.finish
  end
end

DriversFiberRunnerTimersTest.main if __FILE__ == $0
