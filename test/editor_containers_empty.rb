require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The containers panel with nothing to list: an empty list, a list that
# failed, and no container tool each answered with a row saying so, and a
# key on such a row acts on no container.
module EditorContainersEmptyTest
  TITLE = "containers"

  # An editor over a.txt with the containers plugin alone and a double
  # holding no container.
  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Carat::Plugins::Containers::Plugin.new])
    h.open("a.txt")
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

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_empty")

    # Scenario "An empty list and no tool are rows": an empty list.
    h = editor
    h.type(" cc")
    h.wait
    t.assert_equal([" No containers"], panel_lines(h), "an empty list is a row saying so")
    h.type("sxr")
    h.wait
    t.assert_equal(["list"], h.containers.calls, "a key on that row asks the port for no container")

    # The tool answered a failure: its reason, as safe text, is the row.
    h = editor
    h.containers.fail_with("docker ended with status 1: the \e[31mdaemon is down")
    h.type(" cc")
    h.wait
    t.assert_equal([" docker ended with status 1: the  [31mdaemon is down"], panel_lines(h), "a failed list is a row with its reason as safe text")

    # No container tool: the port refuses the list at once, and the row says so.
    h = editor
    h.containers.refuse_with("no container tool was found")
    h.type(" cc")
    t.assert_equal([[" no container tool was found"], []], [panel_lines(h), h.containers.calls], "no container tool is a row saying so, with no request made")
    h.type("s")
    h.wait
    t.assert_equal([], h.containers.calls, "a key on the row runs nothing")

    # The list read again once the tool is found shows the containers.
    h.containers.refuse_with("")
    h.containers.add("0123456789ab", "web", "nginx:1", "running")
    h.type("R")
    h.wait
    t.assert_equal([" web  running  nginx:1"], panel_lines(h), "a list read again after the tool is found shows the containers")

    t.finish
  end
end

EditorContainersEmptyTest.main if __FILE__ == $0
