require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A task whose run raised is ended in an order no step can skip: its empty
# result is applied whatever abandon or crashed do, and a task that
# cancelled itself before it raised is not abandoned a second time.
module DriversFiberRunnerCrashOrderTest
  # A task that raises, whose abandon raises too.
  class Stubborn < Carat::Domain::AsyncTask
    # @rbs @log: Array[String]

    #: (Array[String]) -> void
    def initialize(log)
      @log = log
    end

    #: () -> String
    def run
      raise "run failed"
    end

    #: (String) -> void
    def apply(result)
      @log << "apply"
    end

    #: () -> void
    def abandon
      @log << "abandon"
      raise "abandon failed"
    end

    #: () -> bool
    def crashed
      @log << "crashed"
      false
    end
  end

  # A task that cancels itself, then raises.
  class Quitter < Carat::Domain::AsyncTask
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
      @tasks.cancel(@id[0])
      raise "run failed"
    end

    #: (String) -> void
    def apply(result)
      @log << "apply"
    end

    #: () -> void
    def abandon
      @log << "abandon"
    end

    #: () -> bool
    def crashed
      @log << "crashed"
      false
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
    t = Carat::Testing.new("drivers_fiber_runner_crash_order")

    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    log = [""]
    log.clear
    runner.submit(as_task(Stubborn.new(log)))
    runner.tick(0.0)
    t.assert_equal([["abandon", "crashed", "apply"], 0], [log, runner.running.length], "a raising abandon neither keeps crashed from being called nor the result from being applied")

    log.clear
    id = [0]
    id[0] = runner.submit(as_task(Quitter.new(runner, id, log)))
    runner.tick(0.0)
    t.assert_equal([["abandon"], 0], [log, runner.running.length], "a task that cancelled itself before it raised is abandoned once and not applied")

    t.finish
  end
end

DriversFiberRunnerCrashOrderTest.main if __FILE__ == $0
