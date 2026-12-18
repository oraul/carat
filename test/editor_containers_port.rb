require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The editor is assembled over a container port: the assembly keeps it in
# a reader, the one object the harness's double is, and a request that is
# held, as a slow tool's is, leaves keys handled and frames drawn.
module EditorContainersPortTest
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
      @events << "found #{container.name}"
    end

    # @rbs failure: String
    def done(failure)
      @events << "done #{failure}"
    end
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_port")

    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    h = Carat::Doubles::EditorHarness.default(files, 24, 80)
    h.open("a.txt")

    # Scenario "The assembly shares the one port".
    t.assert_equal(true, h.assembly.containers.equal?(h.containers), "the assembly's container port is the harness's one object")

    # The window requests the container requests open logs through hold
    # the one file port and the one buffer list; the assembly's ledger
    # answers them, the requests have no reader to ask.
    w = h.assembly.wiring
    t.assert_equal([true, true, true], [w.held("window_requests", "files").equal?(h.files), w.held("window_requests", "buffers").equal?(w.held("container_requests", "buffers")), w.held("window_requests", "registry").equal?(h.assembly.registry)], "the container requests' windows hold the one file port, buffer list, and registry")

    # Scenario "A slow container tool leaves keys handled and frames drawn":
    # a request the double holds is not answered at a tick, and keys and
    # frames go on.
    h.containers.add(ID, "web", "nginx:1", "running")
    h.containers.hold
    heard = Recording.new
    h.assembly.containers.list(heard)
    h.type("j")
    h.tasks.tick(0.0)
    h.type("j")
    t.assert_equal([[2, 0], []], [h.cursor, heard.events], "two keys moved the cursor while the list was held")
    t.assert_equal(true, h.row(0).include?("one"), "a frame was drawn with the buffer's text")
    h.containers.release
    t.assert_equal(["found web", "done "], heard.events, "the list is answered when the tool answers")

    t.finish
  end
end

EditorContainersPortTest.main if __FILE__ == $0
