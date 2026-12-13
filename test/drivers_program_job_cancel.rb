require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A job cancelled before its end: the runner never resumes it, its listener
# hears nothing more, and its child gets TERM, then KILL after STOP_SECONDS
# if it ignores TERM, and is reaped, without the cancel waiting. Over real
# children, one that ends on TERM and one that ignores it, and over the
# process double.
module DriversProgramJobCancelTest
  DIR = "build/test-files/program_job_cancel"

  # What a job told its owner.
  class Listening < Carat::Domain::JobListener
    # @rbs @events: Array[String]

    attr_reader :events #: Array[String]

    #: () -> void
    def initialize
      @events = []
    end

    # @rbs text: String
    def line(text)
      @events << "line #{text}"
    end

    # @rbs status: Integer
    # @rbs failure: String
    def ended(status, failure)
      @events << "ended #{status}"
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

  # The text of a file, "" when it is not there.
  #: (String) -> String
  def self.read(path)
    File.exist?(path) ? File.read(path).to_s : ""
  end

  # Starts a job of the shell script, ticks until it wrote its number to
  # the file, and answers the job's id and the number.
  #: (Carat::Drivers::FiberRunner, Carat::Drivers::ProcessRunner, Listening, String, String) -> Array[Integer]
  def self.begin_child(runner, processes, listening, script, path)
    File.delete(path) if File.exist?(path)
    job = Carat::UseCases::ProgramJob.new(processes: processes, tasks: runner, listener: listening, argv: ["sh", "-c", script], environment: {})
    id = runner.submit(as_task(job))
    [id, child_pid(runner, path)]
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
    t = Carat::Testing.new("drivers_program_job_cancel")
    make_dirs(DIR)
    clock = Carat::Drivers::MonotonicClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    processes = Carat::Drivers::ProcessRunner.new(messages: Carat::Drivers::RuntimeQueue.new)
    stop = Carat::Drivers::ProcessRunner::STOP_SECONDS

    # A child that ends on TERM is told so, and is gone and reaped; the
    # cancel returns at once and the listener hears nothing.
    pid_path = "#{DIR}/term_pid.txt"
    marker = "#{DIR}/term_marker.txt"
    File.delete(marker) if File.exist?(marker)
    listening = Listening.new
    started = begin_child(runner, processes, listening, "trap 'kill $!; echo term > #{marker}; exit 0' TERM; echo $$ > #{pid_path}; sleep 30 & wait", pid_path)
    pid = started[1]
    t.assert_equal([true, true], [pid > 0, alive?(pid)], "the child runs while the job waits for its output")
    before = clock.now
    runner.cancel(started[0])
    t.assert_equal(true, clock.now - before < 0.2, "the cancel does not wait for the child")
    t.assert_equal(true, gone?(pid), "a cancelled job's child is ended and reaped")
    t.assert_equal("term\n", read(marker), "the child was told to end with TERM")
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal([[], 0], [listening.events, runner.running.length], "a cancelled job tells its listener nothing and leaves the runner")

    # A child that ignores TERM is still there before STOP_SECONDS, and
    # killed and reaped after it.
    pid_path = "#{DIR}/kill_pid.txt"
    listening = Listening.new
    started = begin_child(runner, processes, listening, "trap '' TERM; echo $$ > #{pid_path}; exec sleep 30", pid_path)
    pid = started[1]
    t.assert_equal([true, true], [pid > 0, alive?(pid)], "the child that ignores TERM runs")
    before = clock.now
    runner.cancel(started[0])
    t.assert_equal(true, clock.now - before < 0.2, "the cancel of a child that ignores TERM does not wait either")
    sleep stop / 2.0
    t.assert_equal(true, alive?(pid), "a child that ignores TERM is not ended before STOP_SECONDS")
    t.assert_equal(true, gone?(pid), "it is killed and reaped after STOP_SECONDS")
    t.assert_equal([], listening.events, "its listener heard nothing")

    # Over the double: a silent job cancelled is recorded as cancelled,
    # once, one that ended is not, and a job not yet started has no child to
    # end.
    manual = Carat::Doubles::ManualAsync.new
    fake = Carat::Doubles::FakeProcesses.new
    fake.install("git")
    fake.time_out("git fetch")
    fake.script("git log", "done\n")
    listening = Listening.new
    stepped = Carat::Drivers::FiberRunner.new(clock: Carat::Doubles::ManualClock.new)
    slow = Carat::UseCases::ProgramJob.new(processes: fake, tasks: stepped, listener: listening, argv: ["git", "fetch"], environment: {})
    id = stepped.submit(as_task(slow))
    stepped.cancel(id)
    stepped.tick(0.0)
    t.assert_equal([[], 0], [fake.job_ends, stepped.running.length], "a job cancelled before it started has no child to end")
    id = stepped.submit(as_task(slow))
    stepped.tick(0.0)
    stepped.cancel(id)
    stepped.cancel(id)
    stepped.tick(0.0)
    t.assert_equal([[true], [], 0], [fake.job_ends, listening.events, stepped.running.length], "a silent job cancelled is ended once and tells nothing")
    quick = Carat::UseCases::ProgramJob.new(processes: fake, tasks: manual, listener: listening, argv: ["git", "log"], environment: {})
    manual.submit(as_task(quick))
    manual.tick(0.0)
    quick.abandon
    t.assert_equal([true, false], fake.job_ends, "a job that ended is ended once, not cancelled, after the cancelled one, and a later abandon changes nothing")
    t.assert_equal(["line done", "ended 0"], listening.events, "the job that ended told its listener")

    t.finish
  end
end

DriversProgramJobCancelTest.main if __FILE__ == $0
