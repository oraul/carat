require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A program task cancelled before it ends: the runner never resumes it,
# and its child is killed and reaped, not left running or as a zombie.
# Over a real child that sleeps half a minute, and over the process double.
module DriversProgramTaskCancelTest
  DIR = "build/test-files/program_cancel"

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

    # Takes the child's end, as a task whose child must not outlive it.
    #: () -> void
    def abandon
      @read.abandon
    end

    #: (String) -> void
    def apply(result)
      @answers << result
    end
  end

  # Makes a directory and those above it.
  #: (String) -> Integer
  def self.make_dirs(path)
    return if File.directory?(path)
    make_dirs(File.dirname(path))
    Dir.mkdir(path)
  end

  # Whether a process with the number still exists, a child not yet reaped
  # included.
  #: (Integer) -> bool
  def self.alive?(pid)
    Process.kill(0, pid)
    true
  rescue SystemCallError
    false
  end

  # Whether the process is gone within three seconds, waiting for the
  # thread that reaps it.
  #: (Integer) -> bool
  def self.gone?(pid)
    i = 0
    while i < 60
      return true unless alive?(pid)
      sleep 0.05
      i += 1
    end
    false
  end

  # Ticks until the child wrote its number to the file, at most 100 times;
  # 0 when it did not.
  #: (Carat::Drivers::FiberRunner, String) -> Integer
  def self.child_pid(runner, path)
    i = 0
    while i < 100
      runner.tick(0.05)
      pid = File.exist?(path) ? File.read(path).to_s.strip.to_i : 0
      return pid if pid > 0
      i += 1
    end
    0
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
    t = Carat::Testing.new("drivers_program_task_cancel")
    make_dirs(DIR)

    # A child that sleeps half a minute is killed and reaped by the cancel.
    path = "#{DIR}/pid.txt"
    File.delete(path) if File.exist?(path)
    clock = Carat::Drivers::MonotonicClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    processes = Carat::Drivers::ProcessRunner.new(messages: Carat::Drivers::RuntimeQueue.new)
    read = Carat::UseCases::ProgramRead.new(processes: processes, tasks: runner)
    job = Reading.new(read, ["sh", "-c", "echo $$ > #{path}; exec sleep 30"])
    id = runner.submit(as_task(job))
    pid = child_pid(runner, path)
    t.assert_equal([true, true], [pid > 0, alive?(pid)], "the child runs while the task waits for its output")
    runner.cancel(id)
    t.assert_equal(true, gone?(pid), "a cancelled program task's child is killed and reaped")
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal([[], 0], [job.answers, runner.running.length], "a cancelled program task delivers nothing and leaves the runner")

    # Over the double: a silent child cancelled is recorded as killed, one
    # that ended is not, and cancelling twice kills once.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    fake = Carat::Doubles::FakeProcesses.new
    fake.install("git")
    fake.time_out("git fetch")
    fake.script("git log", "done\n")
    read = Carat::UseCases::ProgramRead.new(processes: fake, tasks: runner)
    slow = Reading.new(read, ["git", "fetch"])
    id = runner.submit(as_task(slow))
    runner.tick(0.0)
    runner.cancel(id)
    runner.cancel(id)
    runner.tick(0.0)
    t.assert_equal([[true], [], 0], [fake.killed, slow.answers, runner.running.length], "a cancelled silent child is killed once and delivers nothing")
    quick = Reading.new(Carat::UseCases::ProgramRead.new(processes: fake, tasks: runner), ["git", "log"])
    id = runner.submit(as_task(quick))
    runner.tick(0.0)
    runner.tick(0.0)
    runner.cancel(id)
    t.assert_equal([["done\n"], [true, false]], [quick.answers, fake.killed], "a program that ended is not killed by a cancel after it")

    t.finish
  end
end

DriversProgramTaskCancelTest.main if __FILE__ == $0
