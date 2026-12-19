require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The match count of the & prompt (containers, requirement "The & prompt shows
# the count of the matches"): while the prompt is open and the page is
# filtered by the text typed, the command line shows the place of the cursor's
# match among the matches as a dim [n/N] at its right, the last cell standing
# one cell before the edge, as the count of a search does, and it goes with
# the matches and when the text would run into it.
module EditorContainersLogPromptCountTest
  ID = "0123456789ab"
  REQUEST_ID = "0b7e4d19-3a2c"

  # An editor of the size over the containers plugin with the logs of one
  # container open in a tab, 38 lines of which the 11 numbered by a multiple
  # of 3 below 33 begin with the request id, and a line of 72 letters last;
  # the cursor on the first line.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.opened(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    i = 0
    while i < 37
      h.containers.push_line(ID, i % 3 == 0 && i < 33 ? "#{REQUEST_ID} INFO request #{i}" : "INFO request #{i}")
      i += 1
    end
    h.containers.push_line(ID, "INFO " + "k" * 72)
    h.wait
    h.type("gg")
    h
  end

  # The command line row of the editor.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.line(h)
    h.row(h.frame.rows - 1)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_prompt_count")
    hl = Carat::Domain::Highlight

    # Scenario "The prompt shows the count of the matches": the cursor on the
    # third line with the id, the count at the right of the command line.
    [[24, 80], [36, 120], [48, 160]].each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      h = opened(rows, cols)
      h.type("6j&0b7e4d19")
      h.wait
      label = line(h)[cols - 7, 6].to_s
      t.assert_equal(["[3/11]", hl::MESSAGE_DIM, hl::MESSAGE_DIM, cols - 1], [label, h.frame.hl_at(rows - 1, cols - 7), h.frame.hl_at(rows - 1, cols - 2), line(h).length], "the count of #{cols} columns is on cols #{cols - 7} to #{cols - 2}, dim, one cell before the edge")
      t.assert_equal("&0b7e4d19", line(h)[1, 9].to_s, "the typed text stays on the left of it")
    end

    # The count follows the text: a longer text keeps it, a text no line holds
    # takes it away, and the text deleted shows none.
    h = opened(36, 120)
    h.type("6j&0b7e4d1")
    h.wait
    t.assert_equal(true, line(h).end_with?("[3/11]"), "a shorter text counts the same matches")
    h.type("9z")
    h.wait
    t.assert_equal(false, line(h).include?("["), "a text no line holds shows no count")
    h.type("<BS><BS><BS><BS><BS><BS><BS><BS><BS>")
    h.wait
    t.assert_equal(false, line(h).include?("["), "an empty text shows no count")

    # The count stays after enter while the cursor is on its match, and n
    # goes on from it.
    h = opened(36, 120)
    h.type("6j&0b7e4d19<CR>")
    h.wait
    t.assert_equal([Carat::Domain::Mode::NORMAL, true], [h.mode, line(h).end_with?("[3/11]")], "enter leaves the count at the cursor's match")
    h.type("n")
    t.assert_equal(true, line(h).end_with?("[4/11]"), "n goes to the next match and counts it")

    # A text that would run into the count leaves it out: 72 letters at 80
    # columns end on col 73, the count would begin on col 73.
    h = opened(24, 80)
    h.type("G&" + "k" * 72)
    h.wait
    t.assert_equal([false, true], [line(h).include?("["), line(h).end_with?("k")], "a long text leaves the count out")

    t.finish
  end
end

EditorContainersLogPromptCountTest.main if __FILE__ == $0
