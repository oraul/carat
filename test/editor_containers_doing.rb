require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The containers panel while a task runs (containers, requirement "The
# panel's head names the count and the keys"): after `r`, `s`, or `x` the
# row's state reads `restarting…`, `starting…`, or `stopping…` with a dim `…`
# until the task ends, the other rows and the count as they were; when the
# task ends the list is read again and the row shows the state the list
# gives; a refused request shows nothing.
module EditorContainersDoingTest
  ID = "0123456789ab"
  OTHER = "ba9876543210"

  # An editor over a.txt with the containers plugin alone, a double holding
  # two containers, and the panel open with the cursor on its first row.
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
      return b.lines if b.title == "containers"
      i += 1
    end
    [""].drop(1)
  end

  # The screen row that shows the text, -1 when none does.
  #: (Carat::Doubles::EditorHarness, String) -> Integer
  def self.row_of(h, text)
    r = 0
    while r < 24
      return r if h.row(r).include?(text)
      r += 1
    end
    -1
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
    t = Carat::Testing.new("editor_containers_doing")
    hl = Carat::Domain::Highlight

    # Scenario "A state shows its work until the task ends": the key's verb
    # puts its word on the cursor's row while the port holds the request, and
    # the list read when the task ends takes it away.
    t.table([
      ["r on a running row", "r", [" web  restarting…  nginx:1", " db   exited       postgres:16"]],
      ["s on a running row", "s", [" web  starting…  nginx:1", " db   exited     postgres:16"]],
      ["x on a running row", "x", [" web  stopping…  nginx:1", " db   exited     postgres:16"]]
    ]) do |key|
      h = editor
      h.containers.hold
      h.type(key.to_s)
      h.wait
      panel_lines(h)
    end

    h = editor
    h.containers.hold
    h.type("r")
    h.wait
    t.assert_equal(["list", "restart #{ID}"], h.containers.calls, "r asks the port to restart the container of the cursor's row")
    h.containers.release
    settle(h)
    t.assert_equal([" web  running  nginx:1", " db   exited   postgres:16"], panel_lines(h), "the rows show the list read when the task ended")

    # The word is in the state's tone and the `…` dim, on a row the cursor
    # has left.
    h = editor
    h.containers.hold
    h.type("rj")
    h.wait
    r = row_of(h, "restarting…")
    t.assert_equal([hl::MESSAGE_WARNING, hl::MESSAGE_WARNING, hl::MESSAGE_DIM, 0], [h.frame.cell(r, 6).hl, h.frame.cell(r, 15).hl, h.frame.cell(r, 16).hl, h.frame.cell(r, 17).hl], "restarting is yellow, its ellipsis dim, the gap after it plain")
    t.assert_equal(true, row_of(h, "exited") == r + 1, "the row below keeps its own state")

    # A failed task ends the work too, and its message is kept.
    h = editor
    h.containers.fail_with("the tool failed")
    h.containers.hold
    h.type("s")
    h.wait
    t.assert_equal([" web  starting…  nginx:1", " db   exited     postgres:16"], panel_lines(h), "a held start shows its word")
    h.containers.release
    settle(h)
    t.assert_equal(true, !panel_lines(h)[0].to_s.include?("…"), "the word is gone when the task failed")
    t.assert_equal("containers: start web: the tool failed", h.message, "the failure is the message")

    # A request the port refuses shows no word.
    h = editor
    h.containers.refuse_with("no container tool was found")
    h.type("r")
    h.wait
    t.assert_equal([" web  running  nginx:1", " db   exited   postgres:16"], panel_lines(h), "a refused request leaves the row as it was")

    t.finish
  end
end

EditorContainersDoingTest.main if __FILE__ == $0
