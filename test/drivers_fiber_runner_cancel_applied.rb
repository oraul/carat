require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A cancel that lands while a task's result is applied abandons nothing: the
# run ended, and abandon is never called for a task that ended.
module DriversFiberRunnerCancelAppliedTest
  # A task that cancels itself from its apply and logs its abandon.
  class Settling < Carat::Domain::AsyncTask
    # @rbs @tasks: Carat::Ports::AsyncPort
    # @rbs @id: Array[Integer]
    # @rbs @log: Array[String]

    #: (Carat::Ports::AsyncPort, Array[Integer], Array[String]) -> void
    def initialize(tasks, id, log)
      @tasks = tasks
      @id = id
      @log = log
    end

    #: () -> String
    def run
      ""
    end

    #: (String) -> void
    def apply(result)
      @log << "apply"
      @tasks.cancel(@id[0])
      nil
    end

    #: () -> void
    def abandon
      @log << "abandon"
    end
  end

  # The task as the runner takes it, typed as the base class: a subclass
  # handed whole to submit meets the other tests' subclasses and widens it.
  #: (Carat::Ports::AsyncPort, Array[Integer], Array[String]) -> Carat::Domain::AsyncTask
  def self.settling(tasks, id, log)
    Settling.new(tasks, id, log)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_cancel_applied")

    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    log = [""]
    log.clear
    id = [0]
    id[0] = runner.submit(settling(runner, id, log))
    runner.tick(0.0)
    t.assert_equal([["apply"], 0], [log, runner.running.length], "a cancel while the result is applied abandons nothing")

    t.finish
  end
end

DriversFiberRunnerCancelAppliedTest.main if __FILE__ == $0
