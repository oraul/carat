require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The log tab's head row is row 1, on the Sidebar tone: the container's name
# bold at col 1, two cells, its state in its tone, two cells, the follow
# state dim, and the keys right-aligned to cols - 2, the key in the text
# colour and the label dim, one cell between a key and its label and two
# between hints. It is the same at 80x24, 120x36, and 160x48, and the id is
# never shown.
module EditorContainersLogHeadTest
  ID = "0123456789ab"

  # An editor of rows by cols over plugin.rb with the containers plugin, one
  # container in the state, and its logs open in a tab with a line.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.opened(rows, cols, state)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", state)
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    h.containers.push_line(ID, "first")
    h.wait
    h
  end

  # The text row 1 holds at the size: the head with its keys right-aligned
  # to cols - 2, the free last column trimmed.
  #: (Integer) -> String
  def self.head_text(cols)
    left = " shop-api-1  running  following"
    keys = "& filter  / search  ]e error  ⏎ open  ? keys"
    left + " " * (cols - 1 - left.length - keys.length) + keys
  end

  # The highlight of the cell of row 1 at the column, less the Sidebar
  # layer the head lifts every cell by.
  #: (Carat::Doubles::EditorHarness, Integer) -> Integer
  def self.tone(h, col)
    h.frame.cell(1, col).hl - Carat::Domain::Highlight::SIDEBAR_LAYER
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_head")
    hl = Carat::Domain::Highlight

    # Scenario "The log tab's head row and rows": row 1 is the head row, its
    # text the same at every size but for the keys at the right.
    t.table([
      ["80x24 keys end on col 78", [24, 80], "true|79|false"],
      ["120x36 keys end on col 118", [36, 120], "true|119|false"],
      ["160x48 keys end on col 158", [48, 160], "true|159|false"]
    ]) do |size|
      h = opened(size[0].to_i, size[1].to_i, "running")
      row = h.row(1)
      (row == head_text(size[1].to_i)).to_s + "|" + row.length.to_s + "|" + row.include?(ID).to_s
    end

    # The tones at 120x36: the name bold, the state in its tone, the follow
    # state dim, the key in the text colour and its label dim, the blanks and
    # the first column on the Sidebar tone.
    h = opened(36, 120, "running")
    t.assert_equal([hl::MARKUP_STRONG, hl::MARKUP_STRONG, hl::SIDEBAR_BRANCH, hl::SIDEBAR_BRANCH], [tone(h, 1), tone(h, 10), tone(h, 13), tone(h, 22)], "the name is bold and the state and the follow state are dim")
    t.assert_equal([hl::SIDEBAR_PROJECT, hl::SIDEBAR_BRANCH, hl::SIDEBAR_PROJECT, hl::SIDEBAR_BRANCH], [tone(h, 85), tone(h, 87), tone(h, 113), tone(h, 115)], "a key is in the text colour and its label dim")
    t.assert_equal([0, 0, 0], [tone(h, 0), tone(h, 11), tone(h, 119)], "the other cells hold the Sidebar tone alone")
    t.assert_equal(["s", "r", "f", "/"], [h.frame.cell(1, 1).char, h.frame.cell(1, 13).char, h.frame.cell(1, 22).char, h.frame.cell(1, 85).char], "the name starts at col 1, the state at 13, the follow state at 22, and the keys at 85")

    # The state shows in its tone: restarting yellow, exited faint.
    t.table([
      ["running is dim", "running", hl::SIDEBAR_BRANCH],
      ["restarting is yellow", "restarting", hl::MESSAGE_WARNING],
      ["exited is faint", "exited", hl::SIDEBAR_DOT]
    ]) do |state|
      tone(opened(36, 120, state.to_s), 13)
    end

    # The follow state reads ended once the job ended.
    h.containers.finish_logs(ID, 0)
    h.wait
    t.assert_equal(true, h.row(1).start_with?(" shop-api-1  running  ended"), "the head reads ended after the job ended")

    t.finish
  end
end

EditorContainersLogHeadTest.main if __FILE__ == $0
