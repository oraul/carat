require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The containers plugin's panel over FakeContainers: <leader>cc and
# :Containers ask the host for the list as a task of the async port and
# list the containers in the bottom slot, one row each, its name, image,
# and state in columns, every field shown as safe text.
module EditorContainersPanelTest
  ID = "0123456789ab"
  OTHER = "ba9876543210"
  THIRD = "001122334455"
  TITLE = "containers"

  # An editor over a.txt with the containers plugin alone and a double
  # holding two containers.
  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Carat::Plugins::Containers::Plugin.new])
    h.open("a.txt")
    h.containers.add(ID, "web", "nginx:1", "running")
    h.containers.add(OTHER, "db", "postgres:16", "exited")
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

  # The screen row whose text starts with the cell text, -1 for none.
  #: (Carat::Doubles::EditorHarness, String) -> Integer
  def self.screen_row(h, text)
    r = 0
    while r < 24
      return r if h.row(r).include?(text)
      r += 1
    end
    -1
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_panel")

    # Scenario "The panel lists the containers": the key asks the port for
    # the list as a task and returns, the tick answers it, and the rows hold
    # each container's name, image, and state, the bottom slot showing them.
    h = editor
    h.type(" cc")
    t.assert_equal([[], ["list"]], [panel_lines(h).select { |line| line.include?("nginx") }, h.containers.calls], "the key asks the port for the list and lists nothing before the tick")
    h.wait
    t.assert_equal(["web  nginx:1      running", "db   postgres:16  exited"], panel_lines(h), "the panel lists a row a container: its name, image, and state in columns")
    t.assert_equal(true, screen_row(h, "web  nginx:1      running") >= 13, "the panel is in the bottom slot")
    t.assert_equal(true, screen_row(h, "one") >= 0, "the file's window is still drawn above it")

    # :Containers opens the same panel.
    h = editor
    h.type(":Containers<CR>")
    h.wait
    t.assert_equal(["web  nginx:1      running", "db   postgres:16  exited"], panel_lines(h), ":Containers opens the same panel")

    # Scenario "A name, image, and state are shown as safe text": an escape,
    # U+202E, and a byte that is not UTF-8 never reach the screen or the
    # panel's buffer, whose rows are what it draws.
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Carat::Plugins::Containers::Plugin.new])
    h.open("a.txt")
    h.containers.add(THIRD, "bad\e[31mx", "im‮g", "up\xFF")
    h.type(" cc")
    h.wait
    t.assert_equal(["bad [31mx  im g  up?"], panel_lines(h), "the name, image, and state are safe text in the panel's rows")
    drawn = +""
    r = 0
    while r < 24
      drawn << h.row(r)
      r += 1
    end
    t.assert_equal([false, false, false], [drawn.include?("\e"), drawn.include?("‮"), drawn.include?("\xFF")], "no escape, U+202E, or bad byte is drawn")

    t.finish
  end
end

EditorContainersPanelTest.main if __FILE__ == $0
