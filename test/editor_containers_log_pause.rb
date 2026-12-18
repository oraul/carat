require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The pause of a container's log view (containers, requirement "The log view
# follows the tail and pauses on motion"): any motion that leaves the last
# row pauses the follow, the head row reading `paused`, the view and the
# cursor staying while lines arrive and the head counting them, `paused · N
# new`, dim with the faint separator; G resumes it, the cursor on the last
# row, the view anchored, `following`, the count reset.
module EditorContainersLogPauseTest
  ID = "0123456789ab"

  # An editor of 80x24 over plugin.rb with the containers plugin and one
  # container, its logs open in a tab holding the lines l1 to l<count>.
  #: (Integer) -> Carat::Doubles::EditorHarness
  def self.opened(count)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 24, cols: 80, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    push(h, 1, count)
    h
  end

  # Pushes the lines l<from> to l<to> and lets the editor take them.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> void
  def self.push(h, from, to)
    i = from
    while i <= to
      h.containers.push_line(ID, "l#{i}")
      i += 1
    end
    h.wait
  end

  # The follow state of the head row: its text after the state, read up to
  # the two blanks that part it from the keys at the right.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.follow_text(h)
    h.row(1)[22, 20].split("  ")[0].to_s.strip
  end

  # The highlight of a cell of the head row, less the Sidebar layer.
  #: (Carat::Doubles::EditorHarness, Integer) -> Integer
  def self.tone(h, col)
    h.frame.cell(1, col).hl - Carat::Domain::Highlight::SIDEBAR_LAYER
  end

  # The head's follow state and whether the cursor is on the last row after
  # the keys on a log of 40 lines.
  #: (String) -> String
  def self.after(keys)
    h = opened(40)
    h.type(keys)
    follow_text(h) + "|" + (h.cursor[0] == h.lines.length - 1).to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_pause")
    hl = Carat::Domain::Highlight

    # Scenario "A motion up pauses the follow": each motion that leaves the
    # last row pauses, and one that does not leave it does not.
    t.table([
      ["k pauses", "k", "paused|false"],
      ["<C-u> pauses", "<C-u>", "paused|false"],
      ["gg pauses", "gg", "paused|false"],
      ["a search landing above pauses", "/l5<CR>", "paused|false"],
      ["N landing above pauses", "/l5<CR>GN", "paused|false"],
      ["n landing above pauses", "/l5<CR>Gn", "paused|false"],
      ["j on the last row does not", "j", "following|true"],
      ["G resumes", "ggG", "following|true"]
    ]) do |keys|
      after(keys.to_s)
    end

    # The council's rows: l41 arrives, k pauses, three lines arrive and the
    # head counts them, the view staying; G resumes.
    h = opened(40)
    push(h, 41, 41)
    h.type("k")
    t.assert_equal(["paused", 39, "  l22", "  l41"], [follow_text(h), h.cursor[0], h.row(2).rstrip, h.row(21).rstrip], "k pauses on l40 with the view on l22 to l41")
    push(h, 42, 44)
    t.assert_equal(["paused · 3 new", 39, "  l22", "  l41"], [follow_text(h), h.cursor[0], h.row(2).rstrip, h.row(21).rstrip], "three lines arriving leave the view and the cursor and the head counts them")
    t.assert_equal([hl::SIDEBAR_BRANCH, hl::SIDEBAR_BRANCH, hl::SIDEBAR_DOT, hl::SIDEBAR_BRANCH, hl::SIDEBAR_BRANCH], [tone(h, 22), tone(h, 27), tone(h, 29), tone(h, 31), tone(h, 35)], "the count is dim and the separator faint")
    h.type("G")
    t.assert_equal(["following", 43, "  l25", "  l44"], [follow_text(h), h.cursor[0], h.row(2).rstrip, h.row(21).rstrip], "G follows again, the view anchored on l25 to l44")
    h.type("k")
    t.assert_equal("paused", follow_text(h), "a second pause starts at no new line")
    push(h, 45, 45)
    t.assert_equal(["paused · 1 new", 42], [follow_text(h), h.cursor[0]], "a line after the second pause is counted from it")

    # The count is of lines: the end of the job counts as one and the head
    # then reads ended.
    h = opened(40)
    h.type("k")
    h.containers.finish_logs(ID, 0)
    h.wait
    t.assert_equal("ended", follow_text(h), "the head reads ended after the job ended")

    t.finish
  end
end

EditorContainersLogPauseTest.main if __FILE__ == $0
