require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A job whose redraw? raises, as the tick applies its result, never ends
# the editor: the raise is counted as a failure and the next task goes on.
module DriversFiberRunnerRedrawRaiseTest
  # A task whose redraw? raises a ScriptError.
  class Unsure < Carat::Domain::AsyncTask
    # @rbs @log: Array[String]

    #: (Array[String]) -> void
    def initialize(log)
      @log = log
    end

    #: () -> String
    def run
      ""
    end

    #: (String) -> void
    def apply(result)
      @log << "apply"
    end

    #: () -> bool
    def redraw?
      raise NotImplementedError, "redraw not done"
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
    t = Carat::Testing.new("drivers_fiber_runner_redraw_raise")

    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    log = [""]
    log.clear
    runner.submit(as_task(Unsure.new(log)))
    runner.spawn do
      log << "after"
    end
    runner.tick(0.0)
    t.assert_equal([["after", "apply"], 1], [log, runner.failed.length], "a raising redraw? is counted and the tick goes on")

    t.finish
  end
end

DriversFiberRunnerRedrawRaiseTest.main if __FILE__ == $0
