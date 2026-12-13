require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A container list has a deadline: a tool that stays silent for four reads
# of the async port, or whose exit status stays unknown for 1500 polls
# after its output ended, is ended with a cancel and the list fails saying
# the tool did not answer, instead of waiting for ever. A tool that
# answers after a few silent reads still lists. The doubles here end a
# wait that is not bounded after 50 reads or 5000 polls, so a list with
# no deadline finishes, and the test shows it did not fail.
module AdaptersContainerListingDeadlineTest
  ID = "0123456789ab"

  # What a list told its listener, in order, as one word each.
  class Recording < Carat::Domain::ContainerListener
    # @rbs @events: Array[String]

    attr_reader :events #: Array[String]

    #: () -> void
    def initialize
      @events = []
    end

    # @rbs container: Carat::Domain::Container
    def found(container)
      @events << "found #{container.id}"
    end

    # @rbs failure: String
    def done(failure)
      @events << "done #{failure}"
    end

    # @rbs text: String
    def line(text)
      @events << "line #{text}"
    end

    # @rbs status: Integer
    # @rbs failure: String
    def ended(status, failure)
      @events << "ended #{status} #{failure}"
    end
  end

  # An async port whose first reads answer nothing, as a silent tool, and
  # that counts its reads and its sleeps. After 50 reads a silent tool is
  # read as ended, so a wait with no deadline still returns.
  class Counting < Carat::Doubles::ManualAsync
    # @rbs @quiet: Integer
    # @rbs @reads: Integer
    # @rbs @sleeps: Integer

    attr_reader :reads #: Integer
    attr_reader :sleeps #: Integer

    # The reads that answer nothing before the tool's own output.
    #: (Integer) -> void
    def initialize(quiet)
      super()
      @quiet = quiet
      @reads = 0
      @sleeps = 0
    end

    # @rbs io: IO
    # @rbs limit: Integer
    # @rbs seconds: Float
    def read_within(io, limit, seconds)
      @reads += 1
      return nil if @reads <= @quiet && @reads <= 50
      return "" if @reads <= @quiet
      chunk = io.read_nonblock(16384, exception: false)
      return "" if chunk.nil?
      return nil unless chunk.is_a?(String)
      chunk.force_encoding(Encoding::UTF_8)
    end

    #: (Float) -> void
    def sleep(seconds)
      @sleeps += 1
    end
  end

  # Processes whose job's status is unknown for the first 5000 asks.
  class Unknown < Carat::Doubles::FakeProcesses
    # @rbs @asks: Integer

    #: () -> void
    def initialize
      super()
      @asks = 0
    end

    # @rbs output: IO
    def job_status(output)
      @asks += 1
      @asks <= 5000 ? -1 : 0
    end
  end

  # Runs one list of the tool and answers what it told its listener.
  #: (Carat::Doubles::FakeProcesses, Counting) -> Array[String]
  def self.heard(processes, tasks)
    listener = Recording.new
    listing = Carat::Adapters::ContainerListing.new(processes: processes, tasks: tasks, listener: listener, argv: ["docker", "ps"])
    listing.apply(listing.run)
    listener.events
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_container_listing_deadline")

    # Scenario "A hung container tool ends the list with a failure": a tool
    # silent on every read.
    processes = Carat::Doubles::FakeProcesses.new
    processes.install("docker")
    processes.time_out("docker ps")
    tasks = Counting.new(1000)
    t.assert_equal(["done docker did not answer"], heard(processes, tasks), "a tool silent past the deadline fails the list saying it did not answer")
    t.assert_equal([4, [true]], [tasks.reads, processes.job_ends], "the list gave up after four silent reads and ended the child with a cancel")

    # An exit status that stays unknown after the output ended.
    unknown = Unknown.new
    unknown.install("docker")
    tasks = Counting.new(0)
    t.assert_equal(["done docker did not answer"], heard(unknown, tasks), "a status unknown past the deadline fails the list saying the tool did not answer")
    t.assert_equal([1500, [true]], [tasks.sleeps, unknown.job_ends], "the list gave up after 1500 polls and ended the child with a cancel")

    # A tool that answers after some silent reads still lists.
    processes = Carat::Doubles::FakeProcesses.new
    processes.install("docker")
    processes.script("docker ps", "#{ID}\tweb\tnginx:1\trunning\n")
    tasks = Counting.new(3)
    t.assert_equal(["found #{ID}", "done "], heard(processes, tasks), "a tool that answers after three silent reads lists its container")
    t.assert_equal([false], processes.job_ends, "and its job ended without a cancel")

    t.finish
  end
end

AdaptersContainerListingDeadlineTest.main if __FILE__ == $0
