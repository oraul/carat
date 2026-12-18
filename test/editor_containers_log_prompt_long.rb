require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A text of the & prompt of a container's log tab that is over the limit
# (containers, requirement "The & prompt filters the log live"): the live
# prompt cannot ask the page for it, and the failure is said in the message
# row, as an error, when the prompt ends with enter; a text within the limit
# and an escape say nothing.
module EditorContainersLogPromptLongTest
  ID = "0123456789ab"
  LIMIT = 256
  SAID = "The filter is at most 256 bytes"

  # An editor of 36 by 120 with the containers plugin and one container,
  # its logs open in a tab holding three lines, the cursor on the first.
  #: () -> Carat::Doubles::EditorHarness
  def self.opened
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 36, cols: 120, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    h.containers.push_line(ID, "INFO boot ok")
    h.containers.push_line(ID, "ERROR boom")
    h.containers.push_line(ID, "INFO again")
    h.wait
    h.type("gg")
    h
  end

  # The page of the log the tab shows.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::ContainerListener::LogPage
  def self.page(h)
    h.assembly.logs.page_of(h.buffer.id)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_prompt_long")

    # Scenario "A text over the limit says so when the prompt ends": enter
    # says why the text is no filter.
    h = opened
    h.type("&#{"b" * (LIMIT + 1)}")
    h.type("<CR>")
    h.wait
    t.assert_equal([Carat::Domain::Mode::NORMAL, true], [h.mode, h.message_row.include?(SAID)], "enter on a text over the limit says the limit in the message row")

    # A text at the limit is a filter and says nothing.
    h = opened
    h.type("&#{"b" * LIMIT}")
    h.type("<CR>")
    h.wait
    t.assert_equal([Carat::Domain::Mode::NORMAL, false, "b" * LIMIT], [h.mode, h.message_row.include?(SAID), page(h).filter], "a text at the limit is the filter and says nothing")

    # Escape on a text over the limit puts the filter back and says nothing.
    h = opened
    h.type("&#{"b" * (LIMIT + 1)}")
    h.type("<Esc>")
    h.wait
    t.assert_equal([Carat::Domain::Mode::NORMAL, false, ""], [h.mode, h.message_row.include?(SAID), page(h).filter], "escape on a text over the limit says nothing")

    t.finish
  end
end

EditorContainersLogPromptLongTest.main if __FILE__ == $0
