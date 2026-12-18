require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Start, stop, restart, and logs run the tool's verb with `--` before the
# id, as jobs of the async port: the end of an action is one done with how
# it went, the logs are the job's lines and its end. An id that is not 12
# to 64 hexadecimal digits is refused before any argument list exists, and
# with no tool to run each answers that none was found.
module AdaptersCommandContainerActionsTest
  ID = "0123456789ab"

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

    # Asks for the verb on the id, runs the task, and answers what was
    # heard, the task's id first.
    #: (String, String) -> Array[String]
    def heard(verb, id)
      listener = Recording.new
      task = 0
      task = @containers.start(id, listener) if verb == "start"
      task = @containers.stop(id, listener) if verb == "stop"
      task = @containers.restart(id, listener) if verb == "restart"
      task = @containers.logs(id, listener) if verb == "logs"
      @tasks.tick(0.0)
      ["task #{task > 0 ? "yes" : "no"}"] + listener.events
    end
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_command_container_actions")

    # Scenario "Actions put the id after a double dash".
    rig = Rig.new("", ["docker"])
    t.assert_equal(["task yes", "done "], rig.heard("start", ID), "start ends with done and no failure")
    t.assert_equal(["task yes", "done "], rig.heard("stop", ID), "stop ends with done and no failure")
    t.assert_equal(["task yes", "done "], rig.heard("restart", ID), "restart ends with done and no failure")
    rig.heard("logs", ID)
    t.assert_equal(["docker start -- #{ID}", "docker stop -- #{ID}", "docker restart -- #{ID}", "docker logs --follow -- #{ID}"], rig.processes.captured, "each verb ran with -- before the id, logs following")
    t.assert_equal([false, false, false, false], rig.processes.job_ends, "each job ended without a cancel")

    # A status other than 0 fails the action with the tool's last line.
    rig = Rig.new("", ["docker"])
    rig.processes.script("docker stop -- #{ID}", "first\n\e[31mError: no such container\e[0m\n")
    rig.processes.exit_with("docker stop -- #{ID}", 1)
    t.assert_equal(["task yes", "done docker ended with status 1: Error: no such container"], rig.heard("stop", ID), "a status other than 0 fails the action with the tool's last line, cleaned")

    # Logs: each line as it is read, then the end with the status.
    rig = Rig.new("", ["docker"])
    rig.processes.script("docker logs --follow -- #{ID}", "one\ntwo\r\n\e[1mthree")
    rig.processes.exit_with("docker logs --follow -- #{ID}", 3)
    t.assert_equal(["task yes", "line one", "line two", "line \e[1mthree", "ended 3 "], rig.heard("logs", ID), "logs give each line raw, then the end with the status")

    # The user's command is the program of the verb.
    rig = Rig.new("container.command nerdctl --namespace k8s.io\n", ["docker", "nerdctl"])
    rig.heard("restart", ID)
    t.assert_equal(["nerdctl --namespace k8s.io restart -- #{ID}"], rig.processes.captured, "the user's command and its leading words run the verb")

    # An id that is not 12 to 64 hexadecimal digits is refused before any
    # argument list is built, whichever verb.
    rig = Rig.new("", ["docker"])
    bad = ["--all", "0123456789a", "0123456789ab\n", "0123456789ab; rm", "../etc/passwd", ""]
    refused = []
    bad.each do |id|
      refused << rig.heard("start", id).join("|")
      refused << rig.heard("logs", id).join("|")
    end
    t.assert_equal(["task no|done not a container id"] * 12, refused, "a start or logs of a bad id is refused with a reason and no task")
    t.assert_equal([[], 0, 0], [rig.processes.captured, rig.processes.attempts, rig.tasks.submitted], "a refused id built no argument list and ran no program")

    # With no tool to run, each verb answers that none was found.
    rig = Rig.new("", [])
    none = []
    ["start", "stop", "restart", "logs"].each { |verb| none << rig.heard(verb, ID).join("|") }
    t.assert_equal(["task no|done no container tool was found"] * 4, none, "start, stop, restart, and logs answer that no container tool was found, and no task")
    t.assert_equal([[], 0, 0], [rig.processes.captured, rig.processes.attempts, rig.tasks.submitted], "and nothing ran")

    t.finish
  end
end

AdaptersCommandContainerActionsTest.main if __FILE__ == $0
