require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The container adapter over real children and the fiber runner: a stub
# `docker` script on an absolute PATH entry is found by the process
# runner, a list that takes a second to answer leaves the loop turning,
# keys handled and frames drawn, and an action that fails says why. The
# bound on the gap between turns is several times the tick's own timeout,
# so a loaded machine does not fail the test.
module DriversCommandContainersTest
  TIMEOUT = 0.05
  BOUND = 0.3
  ID = "0123456789ab"

  # What a request told its listener, in order, as one word each.
  class Listening < Carat::Domain::ContainerListener
    # @rbs @events: Array[String]

    attr_reader :events #: Array[String]

    #: () -> void
    def initialize
      @events = []
    end

    # @rbs container: Carat::Domain::Container
    def found(container)
      @events << "found #{container.id} #{container.name} #{container.image} #{container.state}"
    end

    # @rbs failure: String
    def done(failure)
      @events << "done #{failure}"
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
  #: (Carat::Drivers::FiberRunner, Carat::Drivers::MonotonicClock) -> DriversCommandContainersTest::Turns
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

  # A directory of the stub docker, absolute, written for this run.
  #: () -> String
  def self.stub_directory
    base = "#{Dir.pwd}/build/test-files"
    Dir.mkdir(base) unless File.directory?(base)
    dir = "#{base}/containers"
    Dir.mkdir(dir) unless File.directory?(dir)
    script = "#!/bin/sh\ncase \"$1\" in\n  ps) sleep 1; printf '#{ID}\\tweb\\tnginx:1\\trunning\\n' ;;\n  stop) echo 'Error: no such container'; exit 1 ;;\n  *) exit 0 ;;\nesac\n"
    File.write("#{dir}/docker", script)
    File.chmod(0o755, "#{dir}/docker")
    File.write("#{dir}/carat-planted-tool", "#!/bin/sh\nexit 0\n")
    File.chmod(0o755, "#{dir}/carat-planted-tool")
    dir
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_command_containers")
    clock = Carat::Drivers::MonotonicClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    processes = Carat::Drivers::ProcessRunner.new(messages: Carat::Drivers::RuntimeQueue.new)
    directory = stub_directory
    saved = ENV["PATH"].to_s

    # The runner finds a program only on an absolute PATH entry.
    ENV["PATH"] = "#{directory}:#{saved}"
    t.assert_equal([true, true, false, true], [processes.installed?("docker"), processes.installed?("carat-planted-tool"), processes.installed?("carat-no-such-tool"), processes.installed?("#{directory}/docker")], "a program on an absolute PATH entry is installed, a missing one and a path to it as given")
    ENV["PATH"] = "build/test-files/containers:#{saved}"
    t.assert_equal(false, processes.installed?("carat-planted-tool"), "a relative PATH entry holds no installed program")
    ENV["PATH"] = "#{directory}:#{saved}"

    # Scenario "A slow container tool leaves keys handled and frames drawn".
    containers = Carat::Adapters::CommandContainers.new(processes: processes, tasks: runner, config: Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.defaults))
    listening = Listening.new
    containers.list(listening)
    began = clock.now
    turns = turn(runner, clock)
    took = clock.now - began
    t.assert_equal(["found #{ID} web nginx:1 running", "done "], listening.events, "the stub's list reaches the listener")
    t.assert_equal(true, took >= 0.9, "the list took the stub's second to answer")
    t.assert_equal(true, turns.count >= 10, "the loop turned many times while the tool ran")
    t.assert_equal(true, turns.longest < BOUND, "the longest gap between loop turns stays under #{BOUND} seconds")

    # An action that fails says why, the tool's line cleaned.
    listening = Listening.new
    containers.stop(ID, listening)
    turn(runner, clock)
    t.assert_equal(["done docker ended with status 1: Error: no such container"], listening.events, "a stop the tool refuses fails with its status and its line")

    ENV["PATH"] = saved
    t.finish
  end
end

DriversCommandContainersTest.main if __FILE__ == $0
