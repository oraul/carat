require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A program job hands its listener no line longer than 64 KiB, whether the
# line break comes in the chunk that fills the limit or a later one: a line
# of 70000 bytes arrives as a piece of 65536 bytes and one of 4464. A line
# of continuation bytes alone, which no character boundary lies in, is cut at
# the limit all the same, and ends the job instead of cutting for ever.
module DriversProgramJobLongTest
  DIR = "build/test-files/program_job_long"

  # A process port whose job's output is a file written at once, ended with
  # status 0.
  class Filed < Carat::Ports::ProcessPort
    # @rbs @text: String
    # @rbs @ended: Array[bool]

    #: (String) -> void
    def initialize(text)
      @text = text
      @ended = []
    end

    # @rbs argv: Array[String]
    # @rbs environment: Hash[String, String]
    def begin_job(argv, environment)
      path = "#{DIR}/out.txt"
      File.write(path, @text)
      File.open(path, "r")
    end

    # @rbs output: IO
    def job_status(output)
      0
    end

    # @rbs output: IO
    # @rbs cancel: bool
    def end_job(output, cancel)
      output.close
      @ended << cancel
      nil
    end
  end

  # What a job told its owner: the size of each line.
  class Sizes < Carat::Domain::JobListener
    # @rbs @sizes: Array[Integer]
    # @rbs @texts: Array[String]

    attr_reader :sizes #: Array[Integer]
    attr_reader :texts #: Array[String]

    #: () -> void
    def initialize
      @sizes = []
      @texts = []
    end

    # @rbs text: String
    def line(text)
      @sizes << text.bytesize
      @texts << (text.bytesize > 8 ? "long" : text)
    end

    # @rbs status: Integer
    # @rbs failure: String
    def ended(status, failure)
    end
  end

  # Makes a directory and those above it.
  def self.make_dirs(path)
    return if File.directory?(path)
    make_dirs(File.dirname(path))
    Dir.mkdir(path)
  end

  # The sizes of the lines a job of the output told its listener.
  #: (String) -> Sizes
  def self.heard(output)
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    listener = Sizes.new
    job = Carat::UseCases::ProgramJob.new(processes: Filed.new(output), tasks: runner, listener: listener, argv: ["git", "log"], environment: {})
    runner.submit(job)
    i = 0
    while runner.running.length > 0 && i < 200
      runner.tick(0.0)
      i += 1
    end
    listener
  end

  def self.main
    t = Carat::Testing.new("drivers_program_job_long")
    make_dirs(DIR)

    long = heard("#{"a" * 70000}\nb\n")
    t.assert_equal([[65536, 4464, 1], ["long", "long", "b"]], [long.sizes, long.texts], "a line of 70000 bytes ended by a break in a later chunk arrives in pieces of at most 64 KiB")

    exact = heard("#{"a" * 65536}\nb\n")
    t.assert_equal([65536, 1], exact.sizes, "a line of exactly 64 KiB arrives whole")

    wide = heard("#{"é" * 40000}\nb\n")
    t.assert_equal([65536, 14464, 1], wide.sizes, "a cut of a long line falls before a character, never inside one")

    # No lead byte for the cut to back up to: the line is cut at the limit and
    # each piece, not UTF-8, is replaced by the note.
    bytes = heard("#{"\x80" * 70000}\nb\n")
    t.assert_equal([26, 26, 1], bytes.sizes, "a line of continuation bytes alone is cut at the limit, not cut for ever")

    t.finish
  end
end

DriversProgramJobLongTest.main if __FILE__ == $0
