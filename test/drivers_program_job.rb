require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A program runs as a job on the fiber runner, past the 2 seconds a program
# task is given: its output lines reach the listener in order as they are
# read, its exit status is reported once when it ends, and the loop keeps
# turning throughout. Over real children, then over the process double and
# the manual port. The bound on the gap between turns is several times the
# tick's own timeout, so a loaded machine does not fail the test.
module DriversProgramJobTest
  TIMEOUT = 0.05
  BOUND = 0.3

  # What a job told its owner: each line and the end, in order, and when
  # each line came.
  class Listening < Carat::Domain::JobListener
    # @rbs @clock: Carat::Ports::ClockPort
    # @rbs @events: Array[String]
    # @rbs @lines: Array[String]
    # @rbs @times: Array[Float]
    # @rbs @statuses: Array[Integer]
    # @rbs @failures: Array[String]

    attr_reader :events #: Array[String]
    attr_reader :lines #: Array[String]
    attr_reader :times #: Array[Float]
    attr_reader :statuses #: Array[Integer]
    attr_reader :failures #: Array[String]

    #: (Carat::Ports::ClockPort) -> void
    def initialize(clock)
      @clock = clock
      @events = []
      @lines = []
      @times = []
      @statuses = []
      @failures = []
    end

    # @rbs text: String
    def line(text)
      @events << "line #{text}"
      @lines << text
      @times << @clock.now
    end

    # @rbs status: Integer
    # @rbs failure: String
    def ended(status, failure)
      @events << "ended #{status}"
      @statuses << status
      @failures << failure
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
  #: (Carat::Drivers::FiberRunner, untyped) -> DriversProgramJobTest::Turns # a table value is mixed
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

  # The job of the words, submitted to the port and listened to.
  #: (Carat::Drivers::ProcessRunner, Carat::Ports::AsyncPort, Listening, Array[String]) -> Integer
  def self.start(processes, tasks, listening, argv)
    job = Carat::UseCases::ProgramJob.new(processes: processes, tasks: tasks, listener: listening, argv: argv, environment: {})
    tasks.submit(as_task(job))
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
    t = Carat::Testing.new("drivers_program_job")
    clock = Carat::Drivers::MonotonicClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    processes = Carat::Drivers::ProcessRunner.new(messages: Carat::Drivers::RuntimeQueue.new)

    # A child that runs 2.4 seconds, past the 2 a program task is given,
    # writes a line at 0, 1.2, and 2.4 seconds: each reaches the listener as
    # it is written, the last with no line break, and the status 3 comes last.
    listening = Listening.new(clock)
    start(processes, runner, listening, ["sh", "-c", "echo a; sleep 1.2; echo b; sleep 1.2; printf c; exit 3"])
    began = clock.now
    turns = turn(runner, clock)
    took = clock.now - began
    t.assert_equal(["line a", "line b", "line c", "ended 3"], listening.events, "the lines come in order, then the end with the exit status")
    t.assert_equal([[""], 1], [listening.failures, listening.statuses.length], "the end is reported once, with no failure")
    t.assert_equal(true, took >= 2.3, "the job ran past the 2 seconds of a program task")
    t.assert_equal([true, true, true], [listening.times[0] - began < 1.15, listening.times[1] - began >= 1.1, listening.times[2] - began >= 2.3], "each line came when it was written, not when the job ended")
    t.assert_equal(true, turns.count >= 30, "the loop turned many times while the job ran")
    t.assert_equal(true, turns.longest < BOUND, "the longest gap between loop turns stays under #{BOUND} seconds")

    # A line split between two reads is joined, a carriage return before
    # the line break dropped, and the error output comes in order with the
    # standard output.
    listening = Listening.new(clock)
    start(processes, runner, listening, ["sh", "-c", "printf 'one\\ntw'; sleep 0.3; printf 'o\\r\\nthree\\n'; echo err >&2; exit 0"])
    turn(runner, clock)
    t.assert_equal([["one", "two", "three", "err"], [0]], [listening.lines, listening.statuses], "a split line is joined, and the error output follows the standard output")

    # A child killed by a signal ends with 128 and its number, one that
    # cannot start with a failure and no line.
    listening = Listening.new(clock)
    start(processes, runner, listening, ["sh", "-c", "kill -TERM $$"])
    turn(runner, clock)
    t.assert_equal([[143], [""], []], [listening.statuses, listening.failures, listening.lines], "a child ended by TERM ends with 143")
    listening = Listening.new(clock)
    start(processes, runner, listening, ["no-such-program-for-carat"])
    turn(runner, clock)
    t.assert_equal([[-1], ["cannot run no-such-program-for-carat"], []], [listening.statuses, listening.failures, listening.lines], "a program that cannot start is reported with its name")

    # A line past 64 KiB is cut there, in pieces, so one line never holds
    # the editor's memory.
    listening = Listening.new(clock)
    start(processes, runner, listening, ["sh", "-c", "head -c 150000 /dev/zero | tr '\\0' a"])
    turn(runner, clock)
    sizes = []
    listening.lines.each { |text| sizes << text.bytesize }
    t.assert_equal([[65_536, 65_536, 18_928], [0]], [sizes, listening.statuses], "a line without a break is cut at 64 KiB")

    # Bytes that are not UTF-8 never reach the owner as text.
    listening = Listening.new(clock)
    start(processes, runner, listening, ["sh", "-c", "printf 'ok\\n\\377bad\\n'"])
    turn(runner, clock)
    t.assert_equal(["ok", "(bytes that are not UTF-8)"], listening.lines, "a line that is not UTF-8 is replaced by a note")

    # Two jobs run side by side, each with its own listener.
    first = Listening.new(clock)
    second = Listening.new(clock)
    start(processes, runner, first, ["sh", "-c", "sleep 0.3; echo a"])
    start(processes, runner, second, ["sh", "-c", "sleep 0.3; echo b"])
    began = clock.now
    turn(runner, clock)
    took = clock.now - began
    t.assert_equal([["a"], ["b"]], [first.lines, second.lines], "each job reports its own lines")
    t.assert_equal(true, took < 0.55, "two jobs that sleep 0.3 seconds each ran together")

    # Over the process double and the manual port: the scripted output as
    # lines, the scripted status, a program not installed, and the command
    # and environment recorded.
    manual = Carat::Doubles::ManualAsync.new
    fake = Carat::Doubles::FakeProcesses.new
    fake.install("git")
    fake.script("git commit", "one\ntwo\n")
    fake.exit_with("git commit", 5)
    clock = Carat::Doubles::ManualClock.new
    listening = Listening.new(clock)
    job = Carat::UseCases::ProgramJob.new(processes: fake, tasks: manual, listener: listening, argv: ["git", "commit"], environment: {})
    manual.submit(as_task(job))
    t.assert_equal([], listening.events, "a job reports nothing before its tick")
    manual.tick(0.0)
    t.assert_equal(["line one", "line two", "ended 5"], listening.events, "the double's output and status reach the listener")
    t.assert_equal([["git commit"], [false]], [fake.captured, fake.job_ends], "the child was started once and ended without a kill")
    listening = Listening.new(clock)
    job = Carat::UseCases::ProgramJob.new(processes: fake, tasks: manual, listener: listening, argv: ["hg", "commit"], environment: {})
    manual.submit(as_task(job))
    manual.tick(0.0)
    t.assert_equal([[-1], ["cannot run hg"]], [listening.statuses, listening.failures], "a program that is not installed cannot run")

    t.finish
  end
end

DriversProgramJobTest.main if __FILE__ == $0
