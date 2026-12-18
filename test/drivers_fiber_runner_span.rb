require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The age a :tasks row shows is rounded to a tenth of a second under a
# minute, and a minute count follows the rounded figure, so an age that
# rounds up to a minute never reads "0 min" (docs/design.md section 8).
#
# Scenario: An age that rounds up to a minute reads as a minute.
module DriversFiberRunnerSpanTest
  # The report of a runner whose one task failed the given seconds ago.
  #: (Float) -> String
  def self.failed_ago(seconds)
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    runner.spawn { raise "boom" }
    runner.tick(0.0)
    clock.advance(seconds)
    runner.report
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_span")

    # Scenario: An age that rounds up to a minute reads as a minute.
    t.assert_equal("Failed  background task  59.9 s  boom", failed_ago(59.94), "an age that rounds down to 59.9 s stays in seconds")
    t.assert_equal("Failed  background task  1 min  boom", failed_ago(59.96), "an age of 59.96 s rounds up to a minute, not to 0 min")
    t.assert_equal("Failed  background task  1 min  boom", failed_ago(59.99), "an age of 59.99 s rounds up to a minute, not to 0 min")
    t.assert_equal("Failed  background task  1 min  boom", failed_ago(60.0), "an age of a minute is a minute")

    t.finish
  end
end

DriversFiberRunnerSpanTest.main if __FILE__ == $0
