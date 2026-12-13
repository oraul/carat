require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# With no container.command and neither docker nor podman installed, every
# request of the container adapter answers a message that no container
# tool was found and runs nothing: no task, no program. The actions say the
# same in test/adapters_command_container_actions.rb.
module AdaptersCommandContainersMissingTest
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

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_command_containers_missing")
    processes = Carat::Doubles::FakeProcesses.new
    tasks = Carat::Doubles::ManualAsync.new
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.defaults)
    containers = Carat::Adapters::CommandContainers.new(processes: processes, tasks: tasks, config: config)

    # Scenario "No container tool found runs nothing".
    heard = Recording.new
    task = containers.list(heard)
    tasks.tick(0.0)
    t.assert_equal([0, ["done no container tool was found"]], [task, heard.events], "a list answers that no container tool was found, and no task")
    t.assert_equal([0, 0, [], 0], [processes.attempts, tasks.submitted, processes.captured, processes.spawned.length], "nothing was started: no program tried, no task submitted")

    t.finish
  end
end

AdaptersCommandContainersMissingTest.main if __FILE__ == $0
