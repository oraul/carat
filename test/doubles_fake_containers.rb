require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The container port answers plain values to a listener, each request a
# task of the async port, and FakeContainers is the double the panel and
# the logs are tested against: a scripted list, calls recorded, a request
# held until it is released, a failure, and scripted logs.
module DoublesFakeContainersTest
  ID = "0123456789ab"
  OTHER = "fedcba987654"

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

  #: () -> void
  def self.main
    t = Carat::Testing.new("doubles_fake_containers")

    tasks = Carat::Doubles::ManualAsync.new
    containers = Carat::Doubles::FakeContainers.new(tasks: tasks)
    containers.add(ID, "web", "nginx:1", "running")
    containers.add(OTHER, "db", "pg:16", "exited")

    # A list is a task of the async port: nothing is heard before the tick.
    heard = Recording.new
    task = containers.list(heard)
    t.assert_equal([true, 0, 1], [task > 0, heard.events.length, tasks.pending], "a list is a task of the async port, heard at the tick")
    tasks.tick(0.0)
    t.assert_equal(["found #{ID} web nginx:1 running", "found #{OTHER} db pg:16 exited", "done "], heard.events, "a list answers each container's id, name, image, and state, then its end")

    # Scenario "Actions put the id after a double dash": the double records
    # each verb with the id, and a refused id runs nothing.
    heard = Recording.new
    containers.start(ID, heard)
    containers.stop(OTHER, heard)
    containers.restart(ID, heard)
    tasks.tick(0.0)
    t.assert_equal(["done ", "done ", "done "], heard.events, "start, stop, and restart each end once")
    t.assert_equal(["list", "start #{ID}", "stop #{OTHER}", "restart #{ID}"], containers.calls, "the calls are recorded with their ids")

    heard = Recording.new
    refused = containers.stop("--all", heard)
    t.assert_equal([0, ["done not a container id"], 0, 4], [refused, heard.events, tasks.pending, containers.calls.length], "an id that is not 12 to 64 hexadecimal digits is refused at once, nothing submitted")

    containers.fail_with("no container tool was found")
    heard = Recording.new
    containers.list(heard)
    tasks.tick(0.0)
    t.assert_equal(["done no container tool was found"], heard.events, "a failure ends a list with its reason and no container")
    containers.fail_with("")

    # A held request waits as a slow tool does: the tick applies nothing
    # until the test releases it.
    containers.hold
    heard = Recording.new
    containers.list(heard)
    tasks.tick(0.0)
    t.assert_equal([], heard.events, "a held list is not answered at a tick")
    containers.release
    t.assert_equal(["found #{ID} web nginx:1 running", "found #{OTHER} db pg:16 exited", "done "], heard.events, "release answers the held list")

    # Logs: each scripted line, then the end with its status.
    containers.script_logs(ID, ["one", "two"], 3)
    heard = Recording.new
    containers.logs(ID, heard)
    tasks.tick(0.0)
    t.assert_equal(["line one", "line two", "ended 3 "], heard.events, "logs answer each line, then the end with the status")
    heard = Recording.new
    containers.logs(OTHER, heard)
    tasks.tick(0.0)
    t.assert_equal(["ended 0 "], heard.events, "logs with no script end at once with status 0")

    # A cancelled request is recorded and answers nothing.
    heard = Recording.new
    task = containers.logs(ID, heard)
    tasks.cancel(task)
    tasks.tick(0.0)
    t.assert_equal([[], ["logs #{ID}"]], [heard.events, containers.cancelled], "a cancelled request answers nothing and is recorded")

    # A streaming logs request stays open after its tick: push_line gives
    # each open request of the id a line, finish_logs ends it with a status,
    # and the async port records every cancel, one of a task that ended too.
    containers.stream_logs(ID)
    heard = Recording.new
    containers.logs(ID, heard)
    tasks.tick(0.0)
    t.assert_equal([], heard.events, "a streaming logs request has heard nothing at its tick")
    containers.push_line(ID, "one")
    containers.push_line(OTHER, "elsewhere")
    containers.push_line(ID, "two")
    t.assert_equal(["line one", "line two"], heard.events, "push_line gives each line to the open request of that id")
    containers.finish_logs(ID, 4)
    containers.push_line(ID, "late")
    t.assert_equal(["line one", "line two", "ended 4 "], heard.events, "finish_logs ends the request once and later lines are not heard")
    heard = Recording.new
    task = containers.logs(ID, heard)
    tasks.tick(0.0)
    tasks.cancel(task)
    t.assert_equal(true, tasks.cancels.include?(task), "the async port records the cancel of a request that was applied")

    # The call goes to the port as its own kind: the private submit that
    # handed it over as the base task is gone at the pinned Spinel.
    t.assert_equal(false, Carat::Doubles::FakeContainers.private_method_defined?(:submit), "no private submit hands a call to the port as its base")

    # The lines a test pushes into a log page are the double's own, LogLines
    # nested in FakeContainers, so no file is new: line i is the same text
    # for the same i.
    t.assert_equal("I, [2026-12-09T08:14:01.000001 #1]  INFO -- : [0b7e4d19-3a2c-4f81-b6e5-d29c7a000001] Completed 200 OK in 1ms", Carat::Doubles::FakeContainers::LogLines.line(1), "LogLines, nested in FakeContainers, gives the text of line i")

    t.finish
  end
end

DoublesFakeContainersTest.main if __FILE__ == $0
