require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The runner catches what the plugin host catches, so a ScriptError such as
# NotImplementedError raised by a task's run, its apply, or a bare task
# counts as a failure and never ends the editor.
module DriversFiberRunnerScriptErrorTest
  # A task whose run or apply raises NotImplementedError.
  class Unfinished < Carat::Domain::AsyncTask
    # @rbs @in_apply: bool

    #: (bool) -> void
    def initialize(in_apply)
      @in_apply = in_apply
    end

    #: () -> String
    def run
      raise NotImplementedError, "not done" unless @in_apply
      ""
    end

    #: (String) -> void
    def apply(result)
      raise NotImplementedError, "not done" if @in_apply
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
    t = Carat::Testing.new("drivers_fiber_runner_script_error")

    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    log = [""]
    log.clear
    runner.submit(as_task(Unfinished.new(false)))
    runner.spawn do
      raise NotImplementedError, "not done"
    end
    runner.submit(as_task(Unfinished.new(true)))
    runner.spawn do
      log << "after"
    end
    runner.tick(0.0)
    t.assert_equal([["after"], 3, 0], [log, runner.failed.length, runner.running.length], "a NotImplementedError in a task's run, a bare task, or an apply is counted and the next task runs")

    t.finish
  end
end

DriversFiberRunnerScriptErrorTest.main if __FILE__ == $0
