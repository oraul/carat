require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module PortsAsyncTest
  # A task that answers its name and writes what was applied into a log.
  class Named < Carat::Domain::AsyncTask
    # @rbs @name: String
    # @rbs @log: Array[String]

    #: (String, Array[String]) -> void
    def initialize(name, log)
      @name = name
      @log = log
    end

    #: () -> String
    def run
      @log << "run #{@name}"
      @name
    end

    #: (String) -> void
    def apply(result)
      @log << "apply #{result}"
    end
  end

  # Whether the block raises NotImplementedError, which is not a StandardError.
  #: () -> bool
  def self.unimplemented
    begin
      yield
    rescue NotImplementedError
      return true
    end
    false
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
    t = Carat::Testing.new("ports_async")

    # The base port names each method and answers nothing itself.
    port = Carat::Ports::AsyncPort.new
    task = Carat::Domain::AsyncTask.new
    t.assert_true(unimplemented { port.submit(as_task(task)) }, "the port's submit is the adapter's")
    t.assert_true(unimplemented { port.cancel(1) }, "the port's cancel is the adapter's")
    t.assert_true(unimplemented { port.pass }, "the port's pass is the adapter's")
    t.assert_true(unimplemented { port.wait_readable(STDIN) }, "the port's wait_readable is the adapter's")
    t.assert_true(unimplemented { port.wait_writable(STDOUT) }, "the port's wait_writable is the adapter's")
    t.assert_true(unimplemented { port.in_task? }, "the port's in_task? is the adapter's")
    t.assert_true(unimplemented { port.read_all(STDIN) }, "the port's read_all is the adapter's")
    t.assert_true(unimplemented { port.sleep(0.0) }, "the port's sleep is the adapter's")
    t.assert_true(unimplemented { port.tick(0.0) }, "the port's tick is the adapter's")
    t.assert_true(unimplemented { port.take_applied }, "the port's take_applied is the adapter's")
    t.assert_true(unimplemented { port.report }, "the port's report is the adapter's")
    t.assert_true(unimplemented { port.clear_report }, "the port's clear_report is the adapter's")
    t.assert_true(unimplemented { port.overrun }, "the port's overrun is the adapter's")
    t.assert_true(unimplemented { task.run }, "a task's run is the subclass's")
    t.assert_true(unimplemented { task.apply("") }, "a task's apply is the subclass's")

    # The double runs a submitted task only when a tick is given, and applies
    # its result then, in submission order.
    log = []
    tasks = Carat::Doubles::ManualAsync.new
    first = tasks.submit(as_task(Named.new("a", log)))
    second = tasks.submit(as_task(Named.new("b", log)))
    t.assert_equal([1, 2, 2], [first, second, tasks.pending], "a submit answers a positive id and waits for a tick")
    t.assert_equal([], log, "nothing runs before a tick")
    t.assert_equal(false, tasks.take_applied, "nothing was applied before a tick")
    left = tasks.tick(0.5)
    t.assert_equal(["run a", "apply a", "run b", "apply b"], log, "a tick runs each task and applies its result on the calling thread")
    t.assert_equal([0.5, 0, [0.5]], [left, tasks.pending, tasks.ticks], "a tick answers the whole timeout, as the double waited for none, and records it")
    t.assert_equal([true, false], [tasks.take_applied, tasks.take_applied], "the applied flag is taken once")

    # A cancelled task is never run and delivers nothing.
    log = []
    kept = tasks.submit(as_task(Named.new("kept", log)))
    gone = tasks.submit(as_task(Named.new("gone", log)))
    tasks.cancel(gone)
    tasks.tick(0.0)
    t.assert_equal(["run kept", "apply kept"], log, "a cancelled task is not run and delivers no result")
    t.assert_equal([true, 3, 4], [kept < gone, kept, gone], "ids keep counting up")
    tasks.cancel(99)
    t.assert_equal(0, tasks.pending, "cancelling an unknown id changes nothing")

    # The waits park nothing in the double.
    tasks.pass
    tasks.wait_readable(STDIN)
    tasks.sleep(1.0)
    t.assert_equal(["", false], [tasks.read_all(STDIN), tasks.overrun > 0.0], "the double's waits return at once and it reports no overrun")

    t.finish
  end
end

PortsAsyncTest.main if __FILE__ == $0
