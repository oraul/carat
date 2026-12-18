require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The & prompt of a container's log tab (containers, requirement "The & prompt
# filters the log live"): & opens a live prompt on the command line, & dim at
# col 1, a bar cursor, and the token under the cursor as a dim placeholder;
# enter alone accepts the placeholder and typing replaces it; each change of
# the text asks the page's filter, the newer text cancelling the older task, and
# Esc leaves the filter as it was.
module EditorContainersLogPromptTest
  ID = "0123456789ab"
  REQUEST_ID = "0b7e4d19-3a2c"

  # An editor of 36 by 120 with the containers plugin and one container,
  # its logs open in a tab holding five lines, the cursor on the first.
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

  # The text the command line row holds from its prompt on.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.line(h)
    h.row(35)[1, 40].to_s.rstrip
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
    t = Carat::Testing.new("editor_containers_log_prompt")
    hl = Carat::Domain::Highlight

    # Scenario "The & prompt opens with the token as its placeholder": the
    # prompt text is dim at col 1, the placeholder dim after it, the cursor
    # a bar on the cell after &, and no filter is asked yet.
    h = opened
    h.type("j11l&")
    t.assert_equal([Carat::Domain::Mode::CMDLINE, :bar, 2], [h.mode, h.frame.cursor_shape, h.frame.cursor_col], "& opens the prompt with a bar cursor on the cell after the prompt")
    t.assert_equal("&#{REQUEST_ID}", line(h), "the token under the cursor is the placeholder")
    t.assert_equal(["&#{REQUEST_ID}", hl::MESSAGE_DIM, hl::MESSAGE_DIM, hl::MESSAGE_DIM], [line(h), h.frame.hl_at(35, 1), h.frame.hl_at(35, 2), h.frame.hl_at(35, 14)], "the prompt and the placeholder are dim")
    t.assert_equal(["", ""], [page(h).wanted, page(h).filter], "no filter is asked until the text changes")

    # Scenario "Enter alone accepts the placeholder": the placeholder is the
    # filter, and a typed text replaces it.
    h.type("<CR>")
    h.wait
    t.assert_equal([Carat::Domain::Mode::NORMAL, REQUEST_ID, 3], [h.mode, page(h).filter, h.buffer.line_count], "enter alone filters by the placeholder, the two records that hold it")

    # Typing replaces the placeholder: each change asks the page at once, the
    # typed text is in the text colour, and the older task is cancelled.
    h = opened
    h.type("j11l&b")
    t.assert_equal(["b", "&b", hl::NORMAL, 3], [page(h).wanted, line(h), h.frame.hl_at(35, 2), h.frame.cursor_col], "a typed character replaces the placeholder and is asked at once")
    t.assert_equal(1, filters(h), "the change starts one paced task")
    h.type("oom")
    t.assert_equal(["boom", "&boom", 1], [page(h).wanted, line(h), filters(h)], "a newer text cancels the older task")
    h.type("<CR>")
    h.wait
    t.assert_equal([Carat::Domain::Mode::NORMAL, "boom", 2, "boom"], [h.mode, page(h).filter, h.buffer.line_count, h.assembly.last_search.pattern], "enter keeps the text, which is the last search")

    # Deleting the typed text shows the placeholder again, and the page is
    # asked for no filter.
    h = opened
    h.type("j11l&b")
    h.type("<BS>")
    t.assert_equal(["&#{REQUEST_ID}", "", hl::MESSAGE_DIM], [line(h), page(h).wanted, h.frame.hl_at(35, 2)], "an empty text shows the dim placeholder again")

    # Scenario "Escape leaves the filter as it was": none before, and the
    # filter that stood when the prompt opened.
    h = opened
    h.type("j11l&boom")
    h.type("<Esc>")
    h.wait
    t.assert_equal([Carat::Domain::Mode::NORMAL, "", "", 5, 0], [h.mode, page(h).wanted, page(h).filter, h.buffer.line_count, filters(h)], "escape drops the typed text and leaves the page whole")
    h.type("ggj11l&<CR>")
    h.wait
    t.assert_equal(REQUEST_ID, page(h).filter, "a filter stands")
    h.type("&x<Esc>")
    h.wait
    t.assert_equal([REQUEST_ID, REQUEST_ID, 3], [page(h).wanted, page(h).filter, h.buffer.line_count], "escape puts the filter that stood back")

    # With no token under the cursor there is no placeholder.
    h = opened
    h.type("jj&")
    t.assert_equal(["&", Carat::Domain::Mode::CMDLINE], [line(h), h.mode], "a blank cell has no token and no placeholder")
    h.type("<Esc>")

    # Outside the log tab & keeps its meaning, no prompt opens.
    h = opened
    h.type("gT")
    h.type("&")
    t.assert_equal(Carat::Domain::Mode::NORMAL, h.mode, "& outside the log tab opens no prompt")

    t.finish
  end
end

EditorContainersLogPromptTest.main if __FILE__ == $0
