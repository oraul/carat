require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The placeholder of the & prompt of a container's log tab (containers,
# requirement "The & prompt filters the log live"): the token under the
# cursor is read from its source line, as the token search reads it, so a
# request id that a wrap split over two rows is the whole placeholder, from
# either row, and enter accepts it whole.
module EditorContainersLogPromptWrappedTest
  ID = "0123456789ab"
  REQUEST_ID = "0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38"

  # An editor of 36 by 40 with the containers plugin and one container, its
  # logs open in a tab holding a line whose request id the wrap splits, and
  # a short line holding the id, the cursor on the first row.
  #: () -> Carat::Doubles::EditorHarness
  def self.opened
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 36, cols: 40, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    h.containers.push_line(ID, "INFO boot ok")
    h.containers.push_line(ID, "ERROR boom #{REQUEST_ID} end")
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

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_prompt_wrapped")

    # The request id of source 1 is split by the wrap: it starts on the
    # first row of the line and goes on in the second.
    h = opened
    first = page(h).row_of(1)
    t.assert_equal(true, page(h).continued?(first + 1), "the line of the id wraps")
    t.assert_equal(true, !h.buffer.line(first).include?(REQUEST_ID) && h.buffer.line(first).include?("0b7e4d19"), "the wrap splits the request id")

    # Scenario "A placeholder split by a wrap is whole": from the row the id
    # goes on in, the placeholder is the whole id.
    h.type("#{first + 1}j")
    h.type("&")
    t.assert_equal("&#{REQUEST_ID}", line(h), "the placeholder read from the second row is the whole request id")
    h.type("<CR>")
    h.wait
    t.assert_equal([Carat::Domain::Mode::NORMAL, REQUEST_ID, 2], [h.mode, page(h).filter, page(h).shown_count], "enter accepts the whole id, the two records that hold it")

    # From the row the id starts in, the placeholder is the whole id too.
    h = opened
    h.type("#{first}j")
    h.type("20l&")
    t.assert_equal("&#{REQUEST_ID}", line(h), "the placeholder read from the first row is the whole request id")
    h.type("<Esc>")

    t.finish
  end
end

EditorContainersLogPromptWrappedTest.main if __FILE__ == $0
