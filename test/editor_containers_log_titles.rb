require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The title of a log tab is unique to its container: two containers whose
# names are the same once cut to 30 cells, and a container named like the
# panel, each keep a buffer of their own, so the lines of one job never
# reach the page of another and the panel is not reused as a log.
module EditorContainersLogTitlesTest
  ID = "0123456789ab"
  OTHER = "ba9876543210"
  CUT = "n" * 30

  # An editor at 120x36 over plugin.rb with the containers plugin, two
  # containers named as given whose logs stay open, and the panel open.
  #: (String, String) -> Carat::Doubles::EditorHarness
  def self.editor(name, other)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 36, cols: 120, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, name, "registry.local/shop/api:2026.12.3", "running")
    h.containers.add(OTHER, other, "registry.local/shop/worker:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.containers.stream_logs(OTHER)
    h.type(" cc")
    h.wait
    h
  end

  # The lines of the buffer the containers plugin owns with the title,
  # joined, "none" when there is no such buffer.
  #: (Carat::Doubles::EditorHarness, String) -> String
  def self.lines_of(h, title)
    found = h.assembly.buffers.scratch_for("containers", title)
    found.nil? ? "none" : found.lines.join("/")
  end

  # How many buffers hold the title.
  #: (Carat::Doubles::EditorHarness, String) -> Integer
  def self.titled(h, title)
    list = h.assembly.buffers
    found = 0
    i = 0
    while i < list.count
      found += 1 if list.buffer_at(i).title == title
      i += 1
    end
    found
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_titles")

    # Scenario "Two logs never share a buffer": two containers whose names
    # share a 30-cell prefix follow in a tab each; the second's title takes
    # the first digits of its id, the first's lines stay its own.
    h = editor("n" * 40, "n" * 35)
    h.type("L")
    h.wait
    h.containers.push_line(ID, "alpha")
    h.wait
    h.type(" cc")
    h.wait
    h.type("jL")
    h.wait
    h.containers.push_line(OTHER, "beta")
    h.containers.push_line(ID, "gamma")
    h.wait
    second = "#{CUT} #{OTHER}"
    t.assert_equal([second, 1, 1], [h.buffer.title, titled(h, CUT), titled(h, second)], "the second container's log is a tab of its own, titled with its id's digits")
    t.assert_equal(["alpha/gamma", "beta"], [lines_of(h, CUT), lines_of(h, second)], "each log keeps the lines of its own job")

    # Following the first container again shows its buffer and starts no
    # new one.
    h.type("gT")
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    t.assert_equal([CUT, 1, 1], [h.buffer.title, titled(h, CUT), titled(h, second)], "a second follow of the first container shows its own tab")

    # Scenario "A log never takes the panel's buffer": a container named
    # containers is titled with its id's digits; the panel stays open, then
    # closed by the plugin, and the log tab stays.
    h = editor("containers", "other")
    h.type("L")
    h.wait
    h.containers.push_line(ID, "kept")
    h.wait
    own = "containers #{ID}"
    t.assert_equal([own, "kept", 1, 0], [h.buffer.title, lines_of(h, own), titled(h, own), titled(h, "containers")], "a container named containers has a log tab of its own and the panel is not reused")
    h.type(" cc")
    h.wait
    t.assert_equal(["containers", "kept"], [h.buffer.title, lines_of(h, own)], "the panel opens again beside the log tab, which keeps its lines")

    t.finish
  end
end

EditorContainersLogTitlesTest.main if __FILE__ == $0
