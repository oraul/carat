require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The keys of the containers panel over FakeContainers: s, x, and r start,
# stop, and restart the container of the cursor's row through the host's
# container requests, which take its id alone, and the list is read again
# when the task ends; a failure is shown as a message, R reads the list
# again, and q closes the panel.
module EditorContainersActionsTest
  ID = "0123456789ab"
  OTHER = "ba9876543210"
  THIRD = "001122334455"
  TITLE = "containers"

  # An editor over a.txt with the containers plugin alone, a double holding
  # two containers, and the panel open.
  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Carat::Plugins::Containers::Plugin.new])
    h.open("a.txt")
    h.containers.add(ID, "web", "nginx:1", "running")
    h.containers.add(OTHER, "db", "postgres:16", "exited")
    h.type(" cc")
    h.wait
    h
  end

  # The lines of the panel's buffer, [] when it is not open.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.panel_lines(h)
    s = h.assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      return b.lines if b.title == TITLE
      i += 1
    end
    [""].drop(1)
  end

  # Lets every task end and the answers they cause arrive.
  #: (Carat::Doubles::EditorHarness) -> void
  def self.settle(h)
    h.wait
    h.wait
    h.wait
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_actions")

    # Scenario "A key starts, stops, or restarts the row's container": the
    # key asks the port for the id of the cursor's row and the list is read
    # again when the task ends, which shows a container started elsewhere.
    h = editor
    h.type("j")
    h.type("s")
    t.assert_equal(["list", "start #{OTHER}"], h.containers.calls, "s starts the container of the cursor's row, by its id alone")
    h.containers.add(THIRD, "cache", "redis:7", "running")
    settle(h)
    t.assert_equal(["list", "start #{OTHER}", "list"], h.containers.calls, "the list is read again when the task ends")
    t.assert_equal(["web    nginx:1      running", "db     postgres:16  exited", "cache  redis:7      running"], panel_lines(h), "the panel shows the container the second list holds")

    h = editor
    h.type("x")
    settle(h)
    t.assert_equal(["list", "stop #{ID}", "list"], h.containers.calls, "x stops the container of the first row and reads the list again")

    h = editor
    h.type("jr")
    settle(h)
    t.assert_equal(["list", "restart #{OTHER}", "list"], h.containers.calls, "r restarts the container of the second row and reads the list again")

    # A failure is shown as a message, naming the container as safe text.
    h = editor
    h.containers.fail_with("the tool failed")
    h.type("s")
    settle(h)
    t.assert_equal("containers: start web: the tool failed", h.message, "a failed start is shown as a message with its reason")

    # R reads the list again and q closes the panel.
    h = editor
    h.type("R")
    settle(h)
    t.assert_equal(["list", "list"], h.containers.calls, "R reads the list again")
    h.type("q")
    t.assert_equal(false, panel_shown(h), "q closes the panel")

    t.finish
  end

  # Whether a screen row shows a container row.
  #: (Carat::Doubles::EditorHarness) -> bool
  def self.panel_shown(h)
    r = 0
    while r < 24
      return true if h.row(r).include?("nginx:1")
      r += 1
    end
    false
  end
end

EditorContainersActionsTest.main if __FILE__ == $0
