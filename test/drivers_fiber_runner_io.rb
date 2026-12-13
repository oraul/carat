require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DriversFiberRunnerIoTest
  # Ticks until the log holds count entries, at most 40 times.
  #: (Carat::Drivers::FiberRunner, Array[String], Integer) -> Integer
  def self.ticks_until(runner, log, count)
    i = 0
    while log.length < count && i < 40
      runner.tick(0.05)
      i += 1
    end
    i
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_io")
    clock = Carat::Drivers::MonotonicClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)

    # wait_readable parks the task until select reports the handle readable.
    reader, writer = IO.pipe
    log = []
    runner.spawn do
      log << "parked"
      runner.wait_readable(reader)
      log << "woken"
    end
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal(["parked"], log, "a task waiting on an empty pipe stays parked")
    writer.write("x")
    ticks_until(runner, log, 2)
    t.assert_equal(["parked", "woken"], log, "a byte on the pipe wakes the task")
    t.assert_equal(0, runner.running.length, "the woken task ran to its end")

    # The wait is a select: it ends at the timeout with nothing to read, and
    # at once when a handle is readable.
    reader2, writer2 = IO.pipe
    log = []
    runner.spawn do
      runner.wait_readable(reader2)
      log << "woken"
    end
    runner.tick(0.0)
    start = clock.now
    runner.tick(0.2)
    waited = clock.now - start
    t.assert_equal([true, true], [waited >= 0.15, waited < 1.0], "a tick with a parked handle waits about its timeout")
    writer2.write("y")
    start = clock.now
    runner.tick(5.0)
    waited = clock.now - start
    t.assert_equal(true, waited < 1.0, "a readable handle ends the wait long before the timeout")
    ticks_until(runner, log, 1)
    t.assert_equal(["woken"], log, "the task parked on it runs")

    # read_all reads to the end of file, parking while nothing can be read.
    reader3, writer3 = IO.pipe
    got = []
    runner.spawn do
      got << runner.read_all(reader3)
    end
    runner.tick(0.0)
    writer3.write("ab")
    runner.tick(0.05)
    runner.tick(0.05)
    t.assert_equal([[], 1], [got, runner.running.length], "read_all holds the task while the pipe is open")
    writer3.write("céd")
    runner.tick(0.05)
    runner.tick(0.05)
    writer3.close
    ticks_until(runner, got, 1)
    t.assert_equal(["abcéd"], got, "read_all answers everything written, as UTF-8 text, at the end of file")
    t.assert_equal(0, runner.running.length, "the reading task ended at the end of file")

    # Outside a task read_all answers what can be read now and never waits.
    reader4, writer4 = IO.pipe
    writer4.write("now")
    t.assert_equal("now", runner.read_all(reader4), "read_all outside a task answers the bytes ready and stops")
    t.assert_equal("", runner.read_all(reader4), "and nothing more when the pipe is open and empty")

    # A handle closed under a parked task wakes it instead of raising.
    reader5, writer5 = IO.pipe
    got = []
    runner.spawn do
      got << runner.read_all(reader5)
    end
    runner.tick(0.0)
    runner.tick(0.0)
    reader5.close
    ticks_until(runner, got, 1)
    t.assert_equal([[""], 0], [got, runner.running.length], "a closed handle ends the read with what it had")
    writer5.close

    t.finish
  end
end

DriversFiberRunnerIoTest.main if __FILE__ == $0
