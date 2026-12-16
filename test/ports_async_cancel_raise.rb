require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The manual port, like the fiber runner, guards the abandon a cancel calls:
# one that raises is neither an error of the cancel nor a reason for the
# assembly's close to leave the other tasks running.
module PortsAsyncCancelRaiseTest
  # A task whose abandon raises, then logs when it does not.
  class Raising < Carat::Domain::AsyncTask
    #: () -> String
    def run
      "answer"
    end

    #: (String) -> void
    def apply(result)
    end

    #: () -> void
    def abandon
      raise "abandon failed"
    end
  end

  # A task that logs its abandon.
  class Holding < Carat::Domain::AsyncTask
    # @rbs @log: Array[String]

    #: (Array[String]) -> void
    def initialize(log)
      @log = log
    end

    #: () -> String
    def run
      "answer"
    end

    #: (String) -> void
    def apply(result)
    end

    #: () -> void
    def abandon
      @log << "abandon"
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
    t = Carat::Testing.new("ports_async_cancel_raise")

    log = [""]
    log.clear
    port = Carat::Doubles::ManualAsync.new
    first = port.submit(as_task(Raising.new))
    second = port.submit(as_task(Holding.new(log)))
    raised = false
    begin
      port.cancel(first)
    rescue StandardError
      raised = true
    end
    t.assert_equal(false, raised, "a cancel whose task's abandon raises does not raise")
    port.cancel(second)
    t.assert_equal([["abandon"], 0], [log, port.running.length], "the other task is still cancelled and abandoned")

    t.finish
  end
end

PortsAsyncCancelRaiseTest.main if __FILE__ == $0
