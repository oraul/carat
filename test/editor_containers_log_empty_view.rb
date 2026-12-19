require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A filter that matches no record leaves the log view empty (containers,
# requirement "The record filter keeps whole records of the log"): the
# sources are all hidden, so no key reads one as the line under the cursor.
# y copies nothing, enter and gF find no file:line, & opens with no
# placeholder, * and # find no token, and the cursor of the view keeps the
# place it had in the log, which Esc shows again.
module EditorContainersLogEmptyViewTest
  ID = "0123456789ab"
  REQUEST_ID = "0b7e4d19-3a2c"

  # The page: a line holding a place and a token (source 0), an error line,
  # a warning, and an info line.
  #: () -> Array[String]
  def self.lines
    [
      "INFO boot lib/a.rb:3 #{REQUEST_ID}",
      "ERROR boom #{REQUEST_ID}",
      "WARN slow",
      "INFO again"
    ]
  end

  # An editor of 36 by 120 with the containers plugin and one container, its
  # logs open in a tab holding the page, the cursor on its third row, and a
  # project that holds lib/a.rb, filtered by a text no record holds.
  #: () -> Carat::Doubles::EditorHarness
  def self.emptied
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    files.put("lib/a.rb", "  one\n  two\n  three\n  four\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 36, cols: 120, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    page = lines
    i = 0
    while i < page.length
      h.containers.push_line(ID, page[i])
      i += 1
    end
    h.wait
    h.type("ggjj")
    h.type("&zzz<CR>")
    h.wait
    h
  end

  # The page of the log the tab shows.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::ContainerListener::LogPage
  def self.page(h)
    h.assembly.logs.page_of(h.buffer.id)
  end

  # What the editor shows: the tab count, the tab index, the buffer's path,
  # and whether it is a log.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.shown(h)
    [h.tab_count, h.tab_index, h.buffer.path_text, h.buffer.logged].join("|")
  end

  # The text the command line row holds from its prompt on.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.line(h)
    h.row(35)[1, 40].to_s.rstrip
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_empty_view")

    # Scenario "A filter no record holds leaves no key a hidden line":
    # the view is empty, the filter holds no record.
    h = emptied
    t.assert_equal(["zzz", 0, 4, 1], [page(h).filter, page(h).shown_count, page(h).source_count, h.buffer.line_count], "a filter that matches nothing leaves the view empty")
    before = shown(h)

    # Scenario "y copies nothing from an empty view": the register stays as
    # it was and no count is said.
    h.type("y")
    entry = h.assembly.registers.unnamed
    t.assert_equal([true, false], [entry.nil?, h.message_row.include?("copied")], "y on an empty view copies no hidden record")

    # Scenario "enter and gF find no place in an empty view": no tab, no
    # buffer, the message of a line that names none.
    ["<CR>", "gF"].each do |key|
      h = emptied
      h.type(key)
      t.assert_equal([before, true], [shown(h), h.message_row.include?("no file:line on this line")], "#{key} on an empty view opens no hidden place")
    end

    # Scenario "& opens with no placeholder in an empty view": the prompt
    # holds the filter, and the text emptied shows the placeholder, which a
    # hidden record does not give.
    h = emptied
    h.type("&")
    t.assert_equal([Carat::Domain::Mode::CMDLINE, "&zzz"], [h.mode, line(h)], "& on an empty view opens with the filter")
    h.type("<BS><BS><BS>")
    t.assert_equal("&", line(h), "& on an empty view takes no placeholder token from a hidden record")
    h.type("<Esc>")

    # Scenario "* and # find no token in an empty view": the last search stays.
    ["*", "#"].each do |key|
      h = emptied
      shown_before = h.assembly.last_search.pattern
      h.type(key)
      t.assert_equal([shown_before, true], [h.assembly.last_search.pattern, h.message_row.include?("no token under the cursor")], "#{key} on an empty view searches no hidden token")
    end

    # The jumps find no record in an empty view.
    ["]e", "[e", "]w", "[w"].each do |key|
      h = emptied
      h.type(key)
      t.assert_equal(true, h.message_row.include?("no more"), "#{key} on an empty view finds no record")
    end

    # Scenario "Esc from an empty view keeps the place": the cursor comes
    # back to the row it stood on when the filter emptied the view.
    h = emptied
    h.type("<Esc>")
    h.wait
    t.assert_equal(["", 4, 2, 2], [page(h).filter, h.buffer.line_count, h.cursor[0], page(h).source_at(h.cursor[0])], "esc from an empty view puts the cursor back on its record")

    t.finish
  end
end

EditorContainersLogEmptyViewTest.main if __FILE__ == $0
