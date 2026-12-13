require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Git runs through a pipe as a task while a CPU task, cut into small steps,
# passes between its reads and the loop keeps turning. The scratch proof on
# Spinel at the pinned commit read 300 lines of git log in 17 ms with its
# longest gap between loop turns 19.9 ms; the bound here is several times
# that, so a loaded machine does not fail the test.
module DriversFiberRunnerGitTest
  DIR = "build/test-files/fiber"
  BOUND = 0.25
  SLICE = 0.002
  SLICES = 40

  # Makes a directory and those above it.
  #: (String) -> Integer
  def self.make_dirs(path)
    return if File.directory?(path)
    make_dirs(File.dirname(path))
    Dir.mkdir(path)
  end

  # The CPU task's one step: busy for SLICE seconds, never parking inside it.
  #: (Carat::Drivers::MonotonicClock) -> void
  def self.work(clock)
    stop = clock.now + SLICE
    while clock.now < stop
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
  #: (Carat::Drivers::FiberRunner, Carat::Drivers::MonotonicClock) -> DriversFiberRunnerGitTest::Turns
  def self.turn(runner, clock)
    count = 0
    longest = 0.0
    last = clock.now
    while runner.running.length > 0 && count < 100000
      runner.tick(0.005)
      now = clock.now
      longest = now - last if now - last > longest
      last = now
      count += 1
    end
    Turns.new(count, longest)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_git")
    clock = Carat::Drivers::MonotonicClock.new
    make_dirs(DIR)

    # Scenario: Git is read through a pipe while the loop keeps turning
    # git log through a pipe, read whole by read_all, beside a CPU task.
    expected_path = "#{DIR}/git_log.txt"
    pid = Process.spawn("git", "log", "--stat", "-n", "300", in: File::NULL, out: expected_path, err: File::NULL)
    Process.wait(pid)
    expected = File.read(expected_path).to_s
    reader, writer = IO.pipe
    child = Process.spawn("git", "log", "--stat", "-n", "300", in: File::NULL, out: writer, err: File::NULL)
    writer.close
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    output = []
    cpu = []
    cpu_when_read = []
    runner.spawn do
      output << runner.read_all(reader)
      cpu_when_read << cpu.length
    end
    runner.spawn do
      i = 0
      while i < SLICES
        work(clock)
        cpu << i
        runner.pass
        i += 1
      end
    end
    turns = turn(runner, clock)
    Process.wait(child)
    t.assert_equal([true, true], [expected.length > 0, output == [expected]], "the task reads the whole of git log through the pipe")
    t.assert_equal([true, SLICES], [cpu_when_read[0] > 0, cpu.length], "the CPU task passed between the reads and ran to its end")
    t.assert_equal(true, turns.longest < BOUND, "the longest gap between loop turns stays under #{BOUND} seconds")

    # read_all passes after every chunk it reads, so a source that is always
    # readable, a file, still lets the loop turn once per chunk.
    path = "#{DIR}/big.txt"
    chunks = 6
    File.write(path, "x" * (chunks * Carat::Drivers::FiberRunner::READ_CHUNK - 1))
    file = File.open(path, "r")
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    got = []
    runner.spawn { got << runner.read_all(file).length }
    turns = turn(runner, clock)
    file.close
    t.assert_equal([chunks * Carat::Drivers::FiberRunner::READ_CHUNK - 1, true], [got[0], turns.count >= chunks], "read_all lets the loop turn after each chunk it reads")

    t.finish
  end
end

DriversFiberRunnerGitTest.main if __FILE__ == $0
