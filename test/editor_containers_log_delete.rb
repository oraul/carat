require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# :bd N of a container's logs in a right edge slot, run from the code
# window, closes the slot's window whatever option.gt says, as :bd from the
# log's own window does: the slot is never left showing a file buffer.
module EditorContainersLogDeleteTest
  ID = "0123456789ab"

  # An editor at 120x36 over plugin.rb with the containers plugin set to
  # split, one container whose logs are open in the slot, the panel open,
  # and the code window current.
  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    config = Carat::Doubles::FixedConfig.with_user("plugin.containers.logs split\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 36, cols: 120, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    h
  end

  # The paths, or the titles of those with none, of the buffers the windows of the current tab page show, in
  # layout order, joined.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.shown(h)
    layout = h.state.tab.layout
    ids = layout.leaves
    out = []
    i = 0
    while i < ids.length
      shown = layout.window_at(ids[i]).buffer
      out << (shown.path.nil? ? shown.title : shown.path)
      i += 1
    end
    out.join("|")
  end

  # How many listed buffers have the title.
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
    t = Carat::Testing.new("editor_containers_log_delete")

    # Scenario "Deleting the logs from the code window closes their slot":
    # the file, the panel, and the logs are three windows; :bd with the
    # logs' number from the code window leaves two, the logs gone.
    h = editor
    number = h.buffer.id
    t.assert_equal("plugin.rb|containers|shop-api-1", shown(h), "the file, the panel, and the logs show in the three windows")
    h.type("<C-w>h")
    h.type(":bd #{number}<CR>")
    h.wait
    t.assert_equal(["plugin.rb|containers", 2, 0], [shown(h), h.window_count, titled(h, "shop-api-1")], "the logs' window closes and no file buffer takes its slot")

    # The same from the logs' own window, which closes it too.
    h = editor
    h.type(":bd<CR>")
    h.wait
    t.assert_equal(["plugin.rb|containers", 2, 0], [shown(h), h.window_count, titled(h, "shop-api-1")], ":bd of the logs from their own window closes the slot")

    t.finish
  end
end

EditorContainersLogDeleteTest.main if __FILE__ == $0
