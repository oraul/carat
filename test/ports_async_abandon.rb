require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The manual port, like the fiber runner, has a cancelled task abandon what
# it holds, once, and never runs or applies it, so a test that drives the
# editor over it sees the cancel-to-abandon path.
module PortsAsyncAbandonTest
  # A task that logs its run, apply, and abandon.
  class Holding < Carat::Domain::AsyncTask
    # @rbs @log: Array[String]

    #: (Array[String]) -> void
    def initialize(log)
      @log = log
    end

    #: () -> String
    def run
      @log << "run"
      "answer"
    end

    #: (String) -> void
    def apply(result)
      @log << "apply"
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
    t = Carat::Testing.new("ports_async_abandon")

    log = [""]
    log.clear
    port = Carat::Doubles::ManualAsync.new
    id = port.submit(as_task(Holding.new(log)))
    port.cancel(id)
    port.tick(0.0)
    t.assert_equal(["abandon"], log, "a cancelled task abandons what it holds, once, and is never run or applied")

    port.cancel(id)
    t.assert_equal(["abandon"], log, "a second cancel of the same id abandons nothing more")

    t.finish
  end
end

PortsAsyncAbandonTest.main if __FILE__ == $0
