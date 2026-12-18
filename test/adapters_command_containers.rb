require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The one adapter of the container port lists containers by running a
# Docker-compatible command line through the process port, as a task on
# the async port: its argument list is its own, the tool is the user's
# container.command, else the first of docker and podman that is
# installed, and the answers are plain values.
module AdaptersCommandContainersTest
  ID = "0123456789ab"
  OTHER = "fedcba987654"
  LIST = "ps --all --no-trunc --format {{.ID}}\t{{.Names}}\t{{.Image}}\t{{.State}}"

  # What a request told its listener, in order, as one word each.
  class Recording < Carat::Domain::ContainerListener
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

  # The adapter over the process double and the manual async port, with a
  # user file of the given text (none when empty) and the programs given
  # installed.
  class Rig
    # @rbs @processes: Carat::Doubles::FakeProcesses
    # @rbs @tasks: Carat::Doubles::ManualAsync
    # @rbs @containers: Carat::Adapters::CommandContainers

    attr_reader :processes #: Carat::Doubles::FakeProcesses
    attr_reader :tasks #: Carat::Doubles::ManualAsync
    attr_reader :containers #: Carat::Adapters::CommandContainers

    #: (String, Array[String]) -> void
    def initialize(user, installed)
      @processes = Carat::Doubles::FakeProcesses.new
      installed.each { |name| @processes.install(name) }
      @tasks = Carat::Doubles::ManualAsync.new
      config = user.empty? ? Carat::Doubles::FixedConfig.defaults : Carat::Doubles::FixedConfig.with_user(user)
      @containers = Carat::Adapters::CommandContainers.new(processes: @processes, tasks: @tasks, config: Carat::Doubles::FixedConfig.new(value: config))
    end

    # Lists the containers and runs the task, answering what was heard.
    #: () -> Array[String]
    def heard_list
      heard = Recording.new
      @containers.list(heard)
      @tasks.tick(0.0)
      heard.events
    end
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_command_containers")
    rows = "#{ID}\tweb\tnginx:1\trunning\n#{OTHER}\tdb\tpg:16\texited\n"

    # Scenario "A list runs the tab-separated template".
    rig = Rig.new("", ["docker"])
    rig.processes.script("docker #{LIST}", rows)
    t.assert_equal(["found #{ID} web nginx:1 running", "found #{OTHER} db pg:16 exited", "done "], rig.heard_list, "a list answers each container's id, name, image, and state, then its end")
    t.assert_equal(["docker #{LIST}"], rig.processes.captured, "the list ran the tool with the template, as one job")
    t.assert_equal([true, 1], [rig.processes.job_ends == [false], rig.tasks.submitted], "the job ended without a cancel, in one task")

    # Scenario "The first of docker or podman is the container tool".
    rig = Rig.new("", ["podman"])
    rig.processes.script("podman #{LIST}", rows)
    t.assert_equal([3, ["podman #{LIST}"]], [rig.heard_list.length, rig.processes.captured], "with only podman installed, podman runs")
    rig = Rig.new("", ["podman", "docker"])
    rig.heard_list
    t.assert_equal(["docker #{LIST}"], rig.processes.captured, "with both installed, docker is first")

    # Scenario "The container command comes from a user file".
    rig = Rig.new("container.command nerdctl --namespace k8s.io\n", ["docker", "podman", "nerdctl"])
    rig.processes.script("nerdctl --namespace k8s.io #{LIST}", rows)
    t.assert_equal([3, ["nerdctl --namespace k8s.io #{LIST}"]], [rig.heard_list.length, rig.processes.captured], "the user's command runs with its leading words, and no other tool")
    rig = Rig.new("container.command nerdctl\n", ["docker"])
    t.assert_equal([["done the container command nerdctl was not found"], []], [rig.heard_list, rig.processes.captured], "a command of the user's that is not installed is said so, and docker is not run in its place")

    # Scenario "A project file names no container command": the project's
    # line is not kept, so the first tool found runs.
    project = Carat::Doubles::FixedConfig.with("container.command evil\n")
    processes = Carat::Doubles::FakeProcesses.new
    processes.install("evil")
    processes.install("podman")
    tasks = Carat::Doubles::ManualAsync.new
    containers = Carat::Adapters::CommandContainers.new(processes: processes, tasks: tasks, config: Carat::Doubles::FixedConfig.new(value: project))
    containers.list(Recording.new)
    tasks.tick(0.0)
    t.assert_equal(["podman #{LIST}"], processes.captured, "a project file's container.command runs nothing")

    # Scenario "A failed list says why": the status and the tool's first
    # line, cleaned of controls, and no container.
    rig = Rig.new("", ["docker"])
    rig.processes.script("docker #{LIST}", "\e[31mCannot connect to the daemon\e[0m\n#{ID}\tweb\tnginx:1\trunning\n")
    rig.processes.exit_with("docker #{LIST}", 1)
    t.assert_equal(["done docker ended with status 1: Cannot connect to the daemon"], rig.heard_list, "a status other than 0 fails the list with the tool's first line, cleaned")

    rig = Rig.new("", ["docker"])
    rig.processes.script("docker #{LIST}", "WARNING: a note\r\n#{ID}\tweb\tnginx:1\trunning\r\nnot a row\t\t\n#{ID}\tshort\n--all\tweb\tnginx:1\trunning\n")
    t.assert_equal(["found #{ID} web nginx:1 running", "done "], rig.heard_list, "a line that is not a row of four fields with an id is left out, a carriage return dropped")

    # Scenario "A container's name, image, and state are kept as data": an
    # escape, U+202E, and a byte that is not UTF-8 come through as they
    # were written, cleaned only where they are shown.
    raw = "a\e[31m\u202Eb\xFF"
    rig = Rig.new("", ["docker"])
    rig.processes.script("docker #{LIST}", "#{ID}\t#{raw}\t#{raw}x\t#{raw}y\n")
    t.assert_equal(["found #{ID} #{raw} #{raw}x #{raw}y", "done "], rig.heard_list, "a name, an image, and a state holding an escape, U+202E, or a byte that is not UTF-8 are kept as they came")

    # The jobs go to the port as their own kinds: the private submit that
    # handed them over as the base task is gone at the pinned Spinel
    # (docs/spinel-notes.md, versioned entries).
    t.assert_equal(false, Carat::Adapters::CommandContainers.private_method_defined?(:submit), "no private submit hands a job to the port as its base")

    t.finish
  end
end

AdaptersCommandContainersTest.main if __FILE__ == $0
