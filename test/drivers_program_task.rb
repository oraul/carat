require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A program runs as a task on the fiber runner over real children: its
# output is read without blocking, so the loop keeps turning while a child
# sleeps a second. The bound on the gap between turns is several times the
# tick's own timeout, so a loaded machine does not fail the test.
module DriversProgramTaskTest
  TIMEOUT = 0.05
  BOUND = 0.3

  # A task that reads one program and keeps what it answered.
  class Reading < Carat::Domain::AsyncTask
    # @rbs @read: Carat::UseCases::ProgramRead
    # @rbs @argv: Array[String]
    # @rbs @environment: Hash[String, String]
    # @rbs @answers: Array[String]

    attr_reader :answers #: Array[String]

    #: (Carat::UseCases::ProgramRead, Array[String]) -> void
    def initialize(read, argv)
      @read = read
      @argv = argv
      @environment = {}
      @answers = []
    end

    #: () -> String
    def run
      @read.read(@argv, @environment).text
    end

    #: (String) -> void
    def apply(result)
      @answers << result
    end
  end

  # What a tick loop saw: the turns it took and the longest gap between two.
  class Turns
    attr_reader :count #: Integer
    attr_reader :longest #: Float

    #: (Integer, Float) -> void
    def initialize(count, longest)
      @count = count
      @longest = longest
    end
  end

  # Ticks until no task is left, timing the gap between turns.
  #: (Carat::Drivers::FiberRunner, Carat::Drivers::MonotonicClock) -> DriversProgramTaskTest::Turns
  def self.turn(runner, clock)
    count = 0
    longest = 0.0
    last = clock.now
    while runner.running.length > 0 && count < 2000
      runner.tick(TIMEOUT)
      now = clock.now
      longest = now - last if now - last > longest
      last = now
      count += 1
    end
    Turns.new(count, longest)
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
    t = Carat::Testing.new("drivers_program_task")
    clock = Carat::Drivers::MonotonicClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    processes = Carat::Drivers::ProcessRunner.new(messages: Carat::Drivers::RuntimeQueue.new)

    # A child that sleeps a second leaves the loop turning, and its output
    # arrives whole when it ends.
    job = Reading.new(Carat::UseCases::ProgramRead.new(processes: processes, tasks: runner), ["sh", "-c", "sleep 1; echo one; echo two"])
    runner.submit(as_task(job))
    start = clock.now
    turns = turn(runner, clock)
    took = clock.now - start
    t.assert_equal(["one\ntwo\n"], job.answers, "the task answers the program's whole output once it ends")
    t.assert_equal([true, true], [took >= 0.9, took < 5.0], "the program ran about as long as it slept")
    t.assert_equal(true, turns.count >= 10, "the loop turned many times while the child slept")
    t.assert_equal(true, turns.longest < BOUND, "the longest gap between loop turns stays under #{BOUND} seconds")

    # Two programs run side by side on the one thread.
    first = Reading.new(Carat::UseCases::ProgramRead.new(processes: processes, tasks: runner), ["sh", "-c", "sleep 0.3; echo a"])
    second = Reading.new(Carat::UseCases::ProgramRead.new(processes: processes, tasks: runner), ["sh", "-c", "sleep 0.3; echo b"])
    runner.submit(as_task(first))
    runner.submit(as_task(second))
    start = clock.now
    turn(runner, clock)
    took = clock.now - start
    t.assert_equal([["a\n"], ["b\n"]], [first.answers, second.answers], "each program answers its own output")
    t.assert_equal(true, took < 0.55, "two programs that sleep 0.3 seconds each ran together, not one after the other")

    t.finish
  end
end

DriversProgramTaskTest.main if __FILE__ == $0
