require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A task whose run raised is asked whether its owner already told the user
# (AsyncTask#crashed answers a bool, false by default): the runner keeps a
# failure for take_failure only when nobody did, so a plugin task and the
# container list, which report their own failure, raise no notification
# (docs/design.md section 8).
#
# Scenario: A task nobody told keeps its failure and a task whose owner told is skipped.
# Scenario: A plugin task and the container list answer that they told the user.
module DriversFiberRunnerToldTest
  # A task that raises; its crashed answers whether it told the user.
  class Raising < Carat::Domain::AsyncTask
    # @rbs @label: String
    # @rbs @told: bool

    #: (String, bool) -> void
    def initialize(label, told)
      @label = label
      @told = told
    end

    #: () -> String
    def run
      raise "it failed"
    end

    #: (String) -> void
    def apply(result)
      nil
    end

    #: () -> String
    def label
      @label
    end

    #: () -> bool
    def crashed
      @told
    end
  end

  # What a container list told its listener, nothing kept.
  class Mute < Carat::Domain::ContainerListener
    # @rbs container: Carat::Domain::Container
    def found(container)
      nil
    end

    # @rbs failure: String
    def done(failure)
      nil
    end

    # @rbs text: String
    def line(text)
      nil
    end

    # @rbs status: Integer
    # @rbs failure: String
    def ended(status, failure)
      nil
    end
  end

  # A test plugin that submits a sleep task from a key binding.
  class Sleeper < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?

    #: () -> void
    def initialize
      @host = nil
    end

    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "sleeper", version: "1.0.0", api_version: "2.18",
        actions: {"plugin.sleeper.nap" => "Sleep as a task"},
        commands: {},
        bindings: ["keymap.normal <leader>pn plugin.sleeper.nap"],
        events: [], options: [], option_types: {}, filetypes: []
      )
    end

    #: (Carat::PluginApi::Host) -> void
    def activate(host)
      @host = host
    end

    #: (String, Carat::PluginApi::Context) -> void
    def on_action(name, context)
      host = @host
      return if host.nil?
      host.submit_task("sleep", ["10"], "nap") if name == "plugin.sleeper.nap"
      nil
    end
  end

  # The task as the port takes it, typed as the base class (docs/spinel-notes.md).
  #: (Carat::Domain::AsyncTask) -> Carat::Domain::AsyncTask
  def self.as_task(job)
    job
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_told")
    clock = Carat::Doubles::ManualClock.new

    # Scenario: A task nobody told keeps its failure and a task whose owner told is skipped.
    t.assert_equal(false, Carat::Domain::AsyncTask.new.crashed, "a task nobody wrote crashed for has told nobody")
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    runner.submit(as_task(Raising.new("Own surface", true)))
    runner.tick(0.0)
    t.assert_equal("", runner.take_failure, "a task whose owner told the user keeps no failure")
    runner.submit(as_task(Raising.new("Own surface", true)))
    runner.submit(as_task(Raising.new("Silent", false)))
    runner.tick(0.0)
    t.assert_equal(["Silent failed: it failed", ""], [runner.take_failure, runner.take_failure], "a task nobody told keeps its failure, after one told")

    # Scenario: A plugin task and the container list answer that they told the user.
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 24, cols: 80, plugins: [Sleeper.new])
    h.open("a.txt")
    h.type(" pn")
    queued = h.tasks.queued
    t.assert_equal([1, true], [queued.length, queued[0].owner == "sleeper" && queued[0].crashed], "a plugin task answers that its plugin is told")
    processes = Carat::Doubles::FakeProcesses.new
    listing = Carat::Adapters::ContainerListing.new(processes: processes, tasks: h.tasks, listener: Mute.new, argv: ["docker", "ps"])
    t.assert_equal(true, listing.crashed, "the container list answers that its failure is shown")

    t.finish
  end
end

DriversFiberRunnerToldTest.main if __FILE__ == $0
