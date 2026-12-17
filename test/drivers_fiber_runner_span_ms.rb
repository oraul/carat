require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The duration of the slowest step is shown in milliseconds under a second,
# and a duration that rounds up to 1000 ms reads as 1.0 s, so a row never
# reads "1000 ms" (docs/design.md section 8).
#
# Scenario: A duration that rounds up to a second reads as a second.
module DriversFiberRunnerSpanMsTest
  # A task whose one step takes the seconds it advances the clock by.
  class Step < Carat::Domain::AsyncTask
    # @rbs @clock: Carat::Doubles::ManualClock
    # @rbs @seconds: Float

    #: (Carat::Doubles::ManualClock, Float) -> void
    def initialize(clock, seconds)
      @clock = clock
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
      "Slow step"
    end
  end

  # The task as the port takes it, typed as the base class (docs/spinel-notes.md).
  #: (Carat::Domain::AsyncTask) -> Carat::Domain::AsyncTask
  def self.as_task(job)
    job
  end

  # The report of a runner whose one step took the given seconds.
  #: (Float) -> String
  def self.stepped(seconds)
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    runner.submit(as_task(Step.new(clock, seconds)))
    runner.tick(0.0)
    runner.report
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_span_ms")

    # Scenario: A duration that rounds up to a second reads as a second.
    t.assert_equal("Slowest step  Slow step  999 ms", stepped(0.9994), "a duration that rounds down to 999 ms stays in milliseconds")
    t.assert_equal("Slowest step  Slow step  1.0 s", stepped(0.9996), "a duration of 999.6 ms rounds up to a second, not to 1000 ms")
    t.assert_equal("Slowest step  Slow step  1.0 s", stepped(0.9999), "a duration of 999.9 ms rounds up to a second, not to 1000 ms")
    t.assert_equal("Slowest step  Slow step  1.0 s", stepped(1.0), "a duration of a second is a second")

    t.finish
  end
end

DriversFiberRunnerSpanMsTest.main if __FILE__ == $0
