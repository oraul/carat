require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A task that cancels itself stays cancelled when it next sleeps, parks on a
# handle, or waits on one until a time: it is never resumed, delivers
# nothing, and is no longer listed.
module DriversFiberRunnerSelfCancelTest
  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_self_cancel")

    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    keys, sender = IO.pipe
    sender.write("x")
    log = [""]
    log.clear
    holder = [0, 0, 0]

    holder[0] = runner.spawn do
      runner.cancel(holder[0])
      runner.sleep(0.05)
      log << "after sleep"
    end
    holder[1] = runner.spawn do
      runner.cancel(holder[1])
      runner.wait_readable(keys)
      log << "after wait_readable"
    end
    holder[2] = runner.spawn do
      runner.cancel(holder[2])
      runner.read_within(keys, 100, 5.0)
      log << "after read_within"
    end
    runner.tick(0.0)
    clock.advance(10.0)
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal([[], 0], [log, runner.running.length], "a task that cancelled itself is not resumed after it slept or waited on a handle")

    keys.close
    sender.close
    t.finish
  end
end

DriversFiberRunnerSelfCancelTest.main if __FILE__ == $0
