require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A log closed with q or :bd lets go of its head and its page when the
# plugin cancels its job as the buffer closes, not at the next container it
# follows: the LogViews store holds no closed log's page.
module EditorContainersLogForgetTest
  ID = "0123456789ab"

  # An editor at 120x36 over plugin.rb with the containers plugin set to
  # split, one container whose logs are open in the slot, a line in them,
  # and the logs' window current.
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
    h.containers.push_line(ID, "listening on 8080")
    h.wait
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_forget")

    # Scenario "Closing a log forgets its page": q in the log, then nothing
    # else follows, and the store holds no log.
    h = editor
    held = h.assembly.logs.log_ids.length
    t.assert_equal([1, 1], [held, h.assembly.logs.page_of(h.buffer.id).source_count], "an open log is held with its one source line")
    h.type("q")
    h.wait
    t.assert_equal(0, h.assembly.logs.log_ids.length, "the log closed with q is let go before any other log is followed")

    # The same for :bd.
    h = editor
    h.type(":bd<CR>")
    h.wait
    t.assert_equal(0, h.assembly.logs.log_ids.length, "the log closed with :bd is let go as well")

    t.finish
  end
end

EditorContainersLogForgetTest.main if __FILE__ == $0
