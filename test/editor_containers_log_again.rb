require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A second open of a container's logs while its tab is out of sight, the
# file's tab shown, focuses that tab: one buffer, the lines kept, no second
# job; after the job ended a new job fills the same buffer, emptied, in the
# same tab. Under option.gt tabpages the tab page that holds the logs
# becomes the current one.
module EditorContainersLogAgainTest
  ID = "0123456789ab"
  OTHER = "ba9876543210"

  # An editor at 120x36 over plugin.rb with the containers plugin and two
  # containers whose logs stay open.
  #: (Carat::Domain::Config) -> Carat::Doubles::EditorHarness
  def self.editor(config)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 36, cols: 120, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.add(OTHER, "shop-worker-1", "registry.local/shop/worker:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.containers.stream_logs(OTHER)
    h.type(" cc")
    h.wait
    h
  end

  # How many buffers hold the container's logs.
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

  # Where the editor stands: the buffer's title and lines, the calls to the
  # port, and how many buffers hold the title.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.state(h)
    h.buffer.title + "|" + h.buffer.lines.join("/") + "|" + h.containers.calls.join(",") + "|" + titled(h, "shop-api-1").to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_again")
    defaults = Carat::Doubles::FixedConfig.defaults

    # Scenario "A second open focuses the tab of the logs": the logs tab
    # left for the file's, the panel opened again, L and enter on the same
    # container show the tab with its lines, start no second job, and leave
    # one buffer.
    t.table([
      ["L focuses the tab", "L", "shop-api-1|kept|list,logs #{ID},list|1"],
      ["enter focuses the tab", "<CR>", "shop-api-1|kept|list,logs #{ID},list|1"]
    ]) do |keys|
      h = editor(defaults)
      h.type("L")
      h.wait
      h.containers.push_line(ID, "kept")
      h.wait
      h.type("gT")
      h.type(" cc")
      h.wait
      h.type(keys.to_s)
      h.wait
      state(h)
    end

    # The lines that came while the tab was out of sight are there.
    h = editor(defaults)
    h.type("L")
    h.wait
    h.type("gT")
    h.containers.push_line(ID, "late")
    h.wait
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    t.assert_equal(["shop-api-1", ["late"], 1], [h.buffer.title, h.buffer.lines, titled(h, "shop-api-1")], "a line that came while the tab was away is in the tab shown again")

    # After the job ended a new job fills the same buffer in the same tab.
    h.containers.finish_logs(ID, 0)
    h.wait
    h.type("gT")
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    h.containers.push_line(ID, "again")
    h.wait
    t.assert_equal(["shop-api-1", ["again"], 1], [h.buffer.title, h.buffer.lines, titled(h, "shop-api-1")], "after the job ended a new job fills the emptied buffer of the same tab")

    # Under option.gt tabpages the tab page of the logs becomes current; the
    # panel stays on its own tab page, which a close from the logs' cannot reach.
    h = editor(Carat::Doubles::FixedConfig.with_user("option.gt tabpages\n"))
    h.type("L")
    h.wait
    h.type("1gt")
    t.assert_equal([2, 1, "containers"], [h.tab_count, h.tab_index, h.buffer.title], "the first tab page, still holding the panel, is current after 1gt")
    h.type("L")
    h.wait
    t.assert_equal([2, 2, "shop-api-1", 1], [h.tab_count, h.tab_index, h.buffer.title, titled(h, "shop-api-1")], "the tab page of the logs is current again, with no second tab page")

    t.finish
  end
end

EditorContainersLogAgainTest.main if __FILE__ == $0
