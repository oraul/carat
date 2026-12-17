require_relative "../carat/doubles/manual_clock"
require_relative "../carat/drivers/fiber_runner"
require_relative "../carat/testing"
require_relative "../carat/use_cases/plugins/program_read"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A program task whose output passes the 64 KiB limit has its child killed
# as the read stops, since it may be blocked on a full pipe and never
# write again; a child whose whole output came under the limit is ended
# without a kill.
module PluginsProgramTaskLimitTest
  DIR = "build/test-files/program_limit"

  # A process port whose child answers a file's text at once and notes
  # whether it was killed when the read ended.
  class Spill < Carat::Ports::ProcessPort
    # @rbs @text: String
    # @rbs @ends: Integer
    # @rbs @killed: bool

    # How many times a read ended its child, and whether the last one was
    # killed. A scalar each: a list of the flags, returned through a method,
    # widened to untyped in the compile of the whole runner at the pin
    # (docs/spinel-notes.md).
    attr_reader :ends #: Integer
    attr_reader :killed #: bool

    #: (String) -> void
    def initialize(text)
      @text = text
      @ends = 0
      @killed = false
    end

    #: (Array[String], Hash[String, String]) -> IO?
    def begin_capture(argv, environment)
      path = "#{DIR}/spill.txt"
      File.write(path, @text)
      File.open(path, "r")
    end

    #: (IO, bool) -> void
    def end_capture(output, kill)
      output.close
      @ends += 1
      @killed = kill
      nil
    end
  end

  # A task that reads one program.
  class Reading < Carat::Domain::AsyncTask
    # @rbs @read: Carat::UseCases::ProgramRead
    # @rbs @argv: Array[String]
    # @rbs @environment: Hash[String, String]

    #: (Carat::UseCases::ProgramRead, Array[String]) -> void
    def initialize(read, argv)
      @read = read
      @argv = argv
      @environment = {}
    end

    #: () -> String
    def run
      @read.read(@argv, @environment).text
    end

    #: (String) -> void
    def apply(result)
    end
  end

  # Makes a directory and those above it.
  #: (String) -> Integer
  def self.make_dirs(path)
    return if File.directory?(path)
    make_dirs(File.dirname(path))
    Dir.mkdir(path)
  end

  # Reads the text through the real runner and answers what the child's end
  # was told: killed, whole (not killed), or none when it did not end once.
  #: (String) -> String
  def self.ended(text)
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    processes = Spill.new(text)
    read = Carat::UseCases::ProgramRead.new(processes: processes, tasks: runner)
    runner.submit(as_task(Reading.new(read, ["git", "log"])))
    i = 0
    while runner.running.length > 0 && i < 100
      runner.tick(0.0)
      i += 1
    end
    return "none" unless processes.ends == 1
    processes.killed ? "killed" : "whole"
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
    t = Carat::Testing.new("plugins_program_task_limit")
    make_dirs(DIR)

    t.assert_equal("killed", ended("a" * 70000), "a child whose output passed the limit is killed as the read stops")
    t.assert_equal("whole", ended("short\n"), "a child whose output came whole under the limit is not killed")

    t.finish
  end
end

PluginsProgramTaskLimitTest.main if __FILE__ == $0
