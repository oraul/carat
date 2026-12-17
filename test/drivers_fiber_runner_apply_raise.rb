require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A job whose apply raises may have changed the state before it did, so the
# tick still asks for a redraw, counting the raise as a failure.
module DriversFiberRunnerApplyRaiseTest
  # A task whose apply raises.
  class Halfway < Carat::Domain::AsyncTask
    #: () -> String
    def run
      ""
    end

    #: (String) -> void
    def apply(result)
      raise "apply failed"
    end
  end

  # The task as the runner takes it, typed as the base class: a subclass
  # handed whole to submit meets the other tests' subclasses and widens it.
  #: () -> Carat::Domain::AsyncTask
  def self.halfway
    Halfway.new
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_apply_raise")

    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    runner.submit(halfway)
    runner.tick(0.0)
    t.assert_equal([1, true], [runner.failed.length, runner.take_applied], "a raising apply is counted and the screen is drawn again")

    t.finish
  end
end

DriversFiberRunnerApplyRaiseTest.main if __FILE__ == $0
