require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The containers panel while the port is slow: the double holds each
# request unanswered, as a slow tool does, and keys are handled and frames
# drawn, the panel saying meanwhile that the list is being read, until the
# answer arrives.
module EditorContainersSlowTest
  ID = "0123456789ab"
  TITLE = "containers"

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

  # Whether a screen row shows the text.
  #: (Carat::Doubles::EditorHarness, String) -> bool
  def self.drawn?(h, text)
    r = 0
    while r < 24
      return true if h.row(r).include?(text)
      r += 1
    end
    false
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_slow")

    # Scenario "A slow tool leaves keys handled and frames drawn".
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Carat::Plugins::Containers::Plugin.new])
    h.open("a.txt")
    h.containers.add(ID, "web", "nginx:1", "running")
    h.containers.hold
    h.type(" cc")
    h.wait
    t.assert_equal([" Reading containers"], panel_lines(h), "the panel opens at once with a row saying the list is being read")
    h.type("sxr")
    h.wait
    t.assert_equal(["list"], h.containers.calls, "a key on that row asks the port for no container")
    h.type("<C-w>wjj")
    t.assert_equal([2, 0], h.cursor, "keys are handled while the port holds the list")
    t.assert_equal(true, drawn?(h, "three"), "a frame is drawn with the file's text")
    t.assert_equal([" Reading containers"], panel_lines(h), "the panel still says so while the list is held")
    h.containers.release
    h.wait
    t.assert_equal([" web  running  nginx:1"], panel_lines(h), "the answer replaces the row with the list")

    t.finish
  end
end

EditorContainersSlowTest.main if __FILE__ == $0
