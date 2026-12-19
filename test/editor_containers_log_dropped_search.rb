require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A filter task dropped before it ends (containers, requirement "The & prompt
# filters the log live"): when the text the page wants returns to the filter
# it shows, the task that was running for the other text is cancelled, and
# the last search is the shown filter again (its pattern and tally), so the
# tint, n and N, and the count never follow a text whose records are not on
# screen.
module EditorContainersLogDroppedSearchTest
  ID = "0123456789ab"
  REQUEST_ID = "0b7e4d19-3a2c"

  # An editor of 36 by 120 with the containers plugin and one container, its
  # logs open in a tab holding five lines, the cursor on the first.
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
    h.containers.push_line(ID, "ERROR boom #{REQUEST_ID}")
    h.containers.push_line(ID, "  at app/a.rb:1")
    h.containers.push_line(ID, "WARN slow #{REQUEST_ID}")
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

  # How many tasks the port holds that filter a log view.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.filters(h)
    list = h.tasks.running
    held = 0
    i = 0
    while i < list.length
      held += 1 if list[i].task_label == "filter log view"
      i += 1
    end
    held
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_dropped_search")

    # Scenario "A dropped filter task leaves the last search at the shown filter":
    # the filter stands, a text asked over it gets its task in a
    # frame, and the next frame finds the page wanting the shown filter again
    # before the task ended (the double ends a task at the next key, so the
    # frames are drawn with no key between).
    h = opened
    h.type("j11l&<CR>")
    h.wait
    last = h.assembly.last_search
    t.assert_equal([REQUEST_ID, REQUEST_ID, true], [page(h).filter, last.pattern, last.shown], "a filter taken is the last search")
    page(h).want(REQUEST_ID + "x")
    h.redraw
    t.assert_equal([REQUEST_ID + "x", 1, REQUEST_ID + "x"], [page(h).wanted, filters(h), last.pattern], "a text asked over the filter has its task running")
    page(h).want(REQUEST_ID)
    h.redraw
    t.assert_equal([REQUEST_ID, 0, REQUEST_ID, true], [page(h).wanted, filters(h), last.pattern, last.shown], "the shown filter is the last search once the task is dropped")
    h.wait
    t.assert_equal([REQUEST_ID, REQUEST_ID, 3, REQUEST_ID], [page(h).wanted, page(h).filter, h.buffer.line_count, last.pattern], "the page keeps the filter and the last search stays with it")

    # With no filter shown, the dropped text leaves no search shown.
    h = opened
    last = h.assembly.last_search
    page(h).want("x")
    h.redraw
    t.assert_equal(["x", 1, true], [page(h).wanted, filters(h), last.shown], "a text asked is the last search")
    page(h).want("")
    h.redraw
    t.assert_equal(["", 0, false], [page(h).wanted, filters(h), last.shown], "no filter shown, no search shown once the task is dropped")

    t.finish
  end
end

EditorContainersLogDroppedSearchTest.main if __FILE__ == $0
