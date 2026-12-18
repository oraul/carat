require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DriversFiberRunnerResultsTest
  # A task that logs its steps through the port it parks at, then answers its
  # name; apply logs the result. A step names how it parks: "pass", "sleep",
  # or "read" (the pipe given).
  class Steps < Carat::Domain::AsyncTask
    # @rbs @tasks: Carat::Ports::AsyncPort
    # @rbs @name: String
    # @rbs @steps: Array[String]
    # @rbs @log: Array[String]
    # @rbs @pipe: IO

    #: (Carat::Ports::AsyncPort, String, Array[String], Array[String], IO) -> void
    def initialize(tasks, name, steps, log, pipe)
      @tasks = tasks
      @name = name
      @steps = steps
      @log = log
      @pipe = pipe
    end

    #: () -> String
    def run
      @log << "#{@name} start"
      i = 0
      while i < @steps.length
        step = @steps[i]
        @tasks.pass if step == "pass"
        @tasks.sleep(0.05) if step == "sleep"
        @tasks.wait_readable(@pipe) if step == "read"
        @log << "#{@name} #{step}"
        i += 1
      end
      "#{@name} result"
    end

    #: (String) -> void
    def apply(result)
      @log << "apply #{result}"
    end
  end

  # A task that cancels another when it runs.
  class Canceller < Carat::Domain::AsyncTask
    # @rbs @tasks: Carat::Ports::AsyncPort
    # @rbs @victim: Integer

    #: (Carat::Ports::AsyncPort, Integer) -> void
    def initialize(tasks, victim)
      @tasks = tasks
      @victim = victim
    end

    #: () -> String
    def run
      @tasks.cancel(@victim)
      "cancelled"
    end

    #: (String) -> void
    def apply(result)
    end
  end

  # A task that raises.
  class Broken < Carat::Domain::AsyncTask
    #: () -> String
    def run
      raise "broken"
    end

    #: (String) -> void
    def apply(result)
    end
  end

  #: (Carat::Drivers::FiberRunner, Integer) -> void
  def self.ticks(runner, count)
    i = 0
    while i < count
      runner.tick(0.0)
      i += 1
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
    t = Carat::Testing.new("drivers_fiber_runner_results")
    pipe, writer = IO.pipe

    # A result is applied by the tick in which its task ends, after the task
    # ran, and taken once.
    runner = Carat::Drivers::FiberRunner.new(clock: Carat::Doubles::ManualClock.new)
    log = []
    id = runner.submit(as_task(Steps.new(runner, "a", ["pass"], log, pipe)))
    t.assert_equal([1, [], false], [id, log, runner.take_applied], "submit answers an id and runs nothing before a tick")
    runner.tick(0.0)
    t.assert_equal([["a start"], false], [log, runner.take_applied], "a task that parked has delivered nothing")
    runner.tick(0.0)
    t.assert_equal([["a start", "a pass", "apply a result"], true, false], [log, runner.take_applied, runner.take_applied], "its result is applied when it ends, and the flag is taken once")
    t.assert_equal(0, runner.running.length, "the finished task is gone")

    # Results are applied in the order the tasks ran, several in one tick.
    log = []
    runner.submit(as_task(Steps.new(runner, "x", [], log, pipe)))
    runner.submit(as_task(Steps.new(runner, "y", [], log, pipe)))
    runner.tick(0.0)
    t.assert_equal(["x start", "y start", "apply x result", "apply y result"], log, "two tasks ending in one tick run, then apply in the order they ran")

    # Scenario: Cancel before the result
    # A cancelled task is never run and delivers nothing, wherever it waits.
    runner.take_applied
    log = []
    ready = runner.submit(as_task(Steps.new(runner, "ready", ["pass"], log, pipe)))
    runner.cancel(ready)
    ticks(runner, 2)
    t.assert_equal([[], 0], [log, runner.running.length], "a task cancelled before its first tick never runs")
    parked = runner.submit(as_task(Steps.new(runner, "parked", ["pass", "pass"], log, pipe)))
    runner.tick(0.0)
    runner.cancel(parked)
    ticks(runner, 3)
    t.assert_equal([["parked start"], false], [log, runner.take_applied], "a cancelled ready task is not resumed and delivers nothing")
    log = []
    asleep = runner.submit(as_task(Steps.new(runner, "asleep", ["sleep"], log, pipe)))
    runner.tick(0.0)
    runner.cancel(asleep)
    ticks(runner, 3)
    t.assert_equal([["asleep start"], 0], [log, runner.running.length], "a task cancelled on a timer is never resumed")
    log = []
    waiting = runner.submit(as_task(Steps.new(runner, "waiting", ["read"], log, pipe)))
    runner.tick(0.0)
    runner.cancel(waiting)
    writer.write("go")
    ticks(runner, 3)
    t.assert_equal([["waiting start"], false], [log, runner.take_applied], "a task cancelled on a handle that then becomes readable is not resumed")

    # A task cancelling another before its turn, in the same tick.
    log = []
    first = runner.submit(as_task(Steps.new(runner, "first", ["pass"], log, pipe)))
    runner.submit(as_task(Canceller.new(runner, first + 2)))
    runner.submit(as_task(Steps.new(runner, "late", [], log, pipe)))
    ticks(runner, 3)
    t.assert_equal(["first start", "first pass", "apply first result"], log, "a task cancelled by another before its turn never starts")

    # Cancelling an id that is not running changes nothing.
    runner.cancel(99)
    t.assert_equal(0, runner.running.length, "an unknown id is ignored")

    # A task that raises delivers nothing and the others go on.
    log = []
    failures = runner.failed.length
    runner.submit(as_task(Broken.new))
    runner.submit(as_task(Steps.new(runner, "ok", [], log, pipe)))
    runner.tick(0.0)
    t.assert_equal([failures + 1, ["ok start", "apply ok result"]], [runner.failed.length, log], "a raising task is counted and applies nothing")

    t.finish
  end
end

DriversFiberRunnerResultsTest.main if __FILE__ == $0
