require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A job whose abandon raises while its task is cancelled never ends the
# editor: the raise is counted as a failure and the cancel goes on.
module DriversFiberRunnerCancelRaiseTest
  # A task that parks and whose abandon raises a ScriptError.
  class Fragile < Carat::Domain::AsyncTask
    # @rbs @tasks: Carat::Ports::AsyncPort

    #: (Carat::Ports::AsyncPort) -> void
    def initialize(tasks)
      @tasks = tasks
    end

    #: () -> String
    def run
      @tasks.sleep(1.0)
      ""
    end

    #: (String) -> void
    def apply(result)
    end

    #: () -> void
    def abandon
      raise NotImplementedError, "abandon not done"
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
    t = Carat::Testing.new("drivers_fiber_runner_cancel_raise")

    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    id = runner.submit(as_task(Fragile.new(runner)))
    runner.tick(0.0)
    runner.cancel(id)
    t.assert_equal([1, 0], [runner.failed.length, runner.running.length], "a raising abandon is counted at the cancel, which still stops the task")

    t.finish
  end
end

DriversFiberRunnerCancelRaiseTest.main if __FILE__ == $0
