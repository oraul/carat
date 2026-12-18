require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The match count of a container's log view (search, requirement "The
# match count shows in the log view"): after / n or N finds a match in the
# log view the command line shows the match's place among the matches as a
# dim [n/N] at its right, the last cell standing one cell before the edge,
# as the reading view's count does; the mark column and its space are no
# text, so no search finds a mark, and the count goes when the cursor
# leaves the match.
module EditorContainersLogCountTest
  ID = "0123456789ab"

  # An editor of 36 by 120 over plugin.rb with the containers plugin and one
  # container, its logs open and holding eleven lines with a match of foo
  # at col 5, a line that wraps, and an ERROR line.
  #: (Carat::Domain::Config) -> Carat::Doubles::EditorHarness
  def self.opened(config)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 36, cols: 120, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    i = 0
    while i < 11
      h.containers.push_line(ID, "line foo #{i}")
      i += 1
    end
    h.containers.push_line(ID, "x" * 300)
    h.containers.push_line(ID, "E, [2026-12-09T08:14:12.704916 #1] ERROR -- : boom")
    h.wait
    h
  end

  # The message row after keys typed in a log view.
  #: (Carat::Doubles::EditorHarness, String) -> String
  def self.said(h, keys)
    h.type(keys)
    h.message_row
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_count")
    hl = Carat::Domain::Highlight
    defaults = Carat::Doubles::FixedConfig.defaults

    # Scenario "The log view counts its matches": / and n step through the
    # matches and the count stands dim at the right of the command line,
    # ending one cell before the edge, wrapping as everywhere.
    h = opened(defaults)
    t.assert_equal(true, said(h, "gg/foo<CR>").end_with?("[1/11]"), "the first match shows [1/11]")
    t.assert_equal(119, h.row(35).length, "the count ends one cell before the right edge")
    t.assert_equal(true, said(h, "2n").end_with?("[3/11]"), "n goes on and shows its count")
    t.assert_equal(["[3/11]", hl::MESSAGE_DIM, hl::MESSAGE_DIM], [h.row(35)[113, 6].to_s, h.frame.hl_at(35, 113), h.frame.hl_at(35, 118)], "the count of 120x36 is on cols 113 to 118, dim")
    t.assert_equal(true, said(h, "N").end_with?("[2/11]"), "N goes back and shows its count")
    t.assert_equal(true, said(h, "N").end_with?("[1/11]"), "N goes back to the first match")
    t.assert_equal([true, true], [said(h, "N").end_with?("[11/11]"), h.message_row.start_with?("search hit TOP")], "N from the first match wraps to the last with the wrap message")
    t.assert_equal(false, said(h, "j").include?("["), "the count goes when the cursor leaves the match")
    h.type("G")
    # ? opens the key hints dock in the log tab (task 7.2), so the backward
    # search is N after /.
    t.assert_equal(true, said(h, "N").end_with?("[11/11]"), "N from the last row searches backward and shows its count")
    t.assert_equal(true, said(h, "N").end_with?("[10/11]"), "N after N goes on backward")

    # The split counts too, at the same cells.
    h = opened(Carat::Doubles::FixedConfig.with_user("plugin.containers.logs split\n"))
    t.assert_equal(true, said(h, "gg/foo<CR>").end_with?("[1/11]"), "the split shows [1/11]")

    # The mark column and the space after it are no text: a mark, a space at
    # the start of a row, or the wrap mark is never found, and the count
    # does not take them in.
    h = opened(defaults)
    t.assert_equal(true, said(h, "gg/↪<CR>").include?("E486"), "the wrap mark is not found")
    t.assert_equal(true, said(h, "gg/✖<CR>").include?("E486"), "the error mark is not found")
    t.assert_equal(true, said(h, "gg/^ <CR>").include?("E486"), "the space after the mark is not found")
    t.assert_equal(true, said(h, "gg/ERROR<CR>").end_with?("[1/1]"), "a word of the text is found and counted")
    h.type("gg")
    t.assert_equal(true, said(h, "/x<CR>").end_with?("[1/300]"), "the wrapped line's characters are counted by row, as drawn")

    t.finish
  end
end

EditorContainersLogCountTest.main if __FILE__ == $0
