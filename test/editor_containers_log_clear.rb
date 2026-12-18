require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Clearing the filter of a container's log tab (containers, requirement
# "Escape clears the filter and & reopens it"): Esc in normal mode clears the
# filter and the highlight and leaves the cursor on the same source line, now
# in full context; & while a filter is on reopens the prompt with its text,
# and an empty & enter with no token under the cursor clears it.
module EditorContainersLogClearTest
  ID = "0123456789ab"
  REQUEST_ID = "0b7e4d19-3a2c"

  # An editor of 36 by 120 over the containers plugin with the logs of one
  # container open in a tab and 35 lines, 11 of them (the multiples of 3
  # below 33) holding the request id.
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
    i = 0
    while i < 35
      h.containers.push_line(ID, i % 3 == 0 && i < 33 ? "INFO #{REQUEST_ID} request #{i}" : "INFO request #{i}")
      i += 1
    end
    h.wait
    h.type("gg")
    h
  end

  # The same filtered by the request id with the cursor on the third record.
  #: () -> Carat::Doubles::EditorHarness
  def self.filtered
    h = opened
    h.type("&0b7e4d19<CR>")
    h.wait
    h.type("2j")
    h
  end

  # The page of the log the tab shows.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::ContainerListener::LogPage
  def self.page(h)
    h.assembly.logs.page_of(h.buffer.id)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_clear")
    hl = Carat::Domain::Highlight

    # Scenario "Escape clears the filter and keeps the line": the whole log
    # again, the cursor on the same source line, the highlight and the
    # readout gone.
    h = filtered
    t.assert_equal([11, 2, "INFO #{REQUEST_ID} request 6"], [h.buffer.line_count, h.cursor[0], h.lines[h.cursor[0]]], "the filter shows the 11 lines with the cursor on the third")
    h.type("<Esc>")
    h.wait
    t.assert_equal(["", 35, 6, "INFO #{REQUEST_ID} request 6"], [page(h).filter, h.buffer.line_count, h.cursor[0], h.lines[h.cursor[0]]], "escape shows the whole log with the cursor on the same line")
    t.assert_equal([false, false], [h.assembly.last_search.shown, h.row(1).include?("& 0b7e4d19")], "the highlight and the readout are gone")
    t.assert_equal(true, h.row(1).include?("& filter"), "the keys name the filter again")

    # Escape clears the highlight of a search too, and does nothing more.
    h = opened
    h.type("/request<CR>")
    t.assert_equal(true, h.assembly.last_search.shown, "a search shows its matches")
    h.type("<Esc>")
    t.assert_equal([false, 35], [h.assembly.last_search.shown, h.buffer.line_count], "escape hides the matches of a search")

    # Escape closes a float first: the dock goes, the filter stays.
    h = filtered
    h.type("?")
    t.assert_equal(1, h.state.tab.floats.count, "? opens the dock")
    h.type("<Esc>")
    h.wait
    t.assert_equal([0, "0b7e4d19", 11], [h.state.tab.floats.count, page(h).filter, h.buffer.line_count], "the first escape closes the dock and keeps the filter")
    h.type("<Esc>")
    h.wait
    t.assert_equal("", page(h).filter, "the next escape clears the filter")

    # Scenario "Escape clears the filter and keeps the line": & while a filter is
    # on reopens the prompt with its text, not the placeholder.
    h = filtered
    h.type("&")
    t.assert_equal([Carat::Domain::Mode::CMDLINE, "&0b7e4d19", hl::NORMAL, 10], [h.mode, h.row(35)[1, 9].to_s, h.frame.hl_at(35, 2), h.frame.cursor_col], "& reopens the prompt with the text of the filter")
    h.type("<Esc>")
    h.wait
    t.assert_equal(["0b7e4d19", 11], [page(h).filter, h.buffer.line_count], "escape in the prompt keeps the filter")

    # An empty & enter with no token under the cursor clears the filter; with
    # a token the placeholder is the filter.
    h = filtered
    h.type("4l&<BS><BS><BS><BS><BS><BS><BS><BS><CR>")
    h.wait
    t.assert_equal(["", 35], [page(h).filter, h.buffer.line_count], "an empty text with no token clears the filter")
    h = filtered
    h.type("&<BS><BS><BS><BS><BS><BS><BS><BS><CR>")
    h.wait
    t.assert_equal("INFO", page(h).filter, "an empty text takes the token under the cursor as the filter")

    # Outside the log tab escape does what it did.
    h = opened
    h.type("gT")
    h.type("<Esc>")
    t.assert_equal(Carat::Domain::Mode::NORMAL, h.mode, "escape in a file leaves the mode")

    t.finish
  end
end

EditorContainersLogClearTest.main if __FILE__ == $0
