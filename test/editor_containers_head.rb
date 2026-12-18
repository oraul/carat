require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The containers panel's head row (containers, requirement "The panel's head
# names the count and the keys"): the slot's header row under the separator
# holds `containers` at col 1, the count dim two cells after it, and the keys
# `⏎ logs  s start  x stop  r restart  ? keys` right-aligned to cols - 2, a
# key in the text colour and its label dim, one cell between them and two
# between hints; narrower, whole hints drop from the right and `? keys`
# stays, never a hint cut; the head costs no row, so the eight container
# rows stay.
module EditorContainersHeadTest
  KEYS = "⏎ logs  s start  x stop  r restart  ? keys"

  # An editor of rows by cols over plugin.rb with the containers plugin and
  # eight containers, the panel open.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.opened(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add("000000000001", "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.add("000000000002", "shop-worker-1", "registry.local/shop/worker:2026.12.3", "running")
    h.containers.add("000000000003", "shop-postgres-1", "postgres:16", "running")
    h.containers.add("000000000004", "shop-redis-1", "redis:7-alpine", "running")
    h.containers.add("000000000005", "shop-nginx-1", "nginx:1.27-alpine", "running")
    h.containers.add("000000000006", "shop-kafka-1", "bitnami/kafka:3.7", "restarting")
    h.containers.add("000000000007", "shop-migrate-1", "registry.local/shop/api:2026.12.3", "exited")
    h.containers.add("000000000008", "mailpit", "axllent/mailpit:v1.21", "running")
    h.type(" cc")
    h.wait
    h
  end

  # The head row of the panel: the separator is on row rows - 12.
  #: (Integer) -> Integer
  def self.head(rows)
    rows - 11
  end

  # The text the head row holds at cols with the keys: the title and the
  # count, blanks, and the keys ending on col cols - 2, the free last column
  # trimmed.
  #: (Integer, String) -> String
  def self.head_text(cols, keys)
    left = " containers  8"
    left + " " * (cols - 1 - left.length - keys.length) + keys
  end

  # The head row of an editor of rows by cols.
  #: (Integer, Integer) -> String
  def self.head_row(rows, cols)
    opened(rows, cols).row(head(rows))
  end

  # The highlight of the cell of the head row at the column.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Integer
  def self.tone(h, rows, col)
    h.frame.cell(head(rows), col).hl
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_head")
    hl = Carat::Domain::Highlight

    # Scenario "The panel head names the count and the keys".
    # Scenario "A head names the count and the hints": the same head at every
    # size but for the keys at the right, ending on col cols - 2.
    t.table([
      ["80x24 keys end on col 78", [24, 80], head_text(80, KEYS) + "|79"],
      ["120x36 keys end on col 118", [36, 120], head_text(120, KEYS) + "|119"],
      ["160x48 keys end on col 158", [48, 160], head_text(160, KEYS) + "|159"]
    ]) do |size|
      row = head_row(size[0].to_i, size[1].to_i)
      row + "|" + row.length.to_s
    end

    # The tones at 120x36: the title in the bright group, the count dim, a
    # key in the text colour and its label dim, every other cell plain.
    h = opened(36, 120)
    t.assert_equal([hl::SIDEBAR_PROJECT, hl::SIDEBAR_PROJECT, hl::SIDEBAR_BRANCH], [tone(h, 36, 1), tone(h, 36, 10), tone(h, 36, 13)], "the title is bright and the count dim")
    t.assert_equal(["containers", "8"], [h.row(25)[1, 10], h.row(25)[13, 1]], "the title stands on cols 1 to 10 and the count on col 13")
    t.assert_equal([hl::SIDEBAR_PROJECT, hl::SIDEBAR_BRANCH, hl::SIDEBAR_PROJECT, hl::SIDEBAR_BRANCH, hl::SIDEBAR_PROJECT, hl::SIDEBAR_BRANCH, hl::SIDEBAR_PROJECT, hl::SIDEBAR_BRANCH, hl::SIDEBAR_PROJECT, hl::SIDEBAR_BRANCH], [tone(h, 36, 77), tone(h, 36, 79), tone(h, 36, 85), tone(h, 36, 87), tone(h, 36, 94), tone(h, 36, 96), tone(h, 36, 102), tone(h, 36, 104), tone(h, 36, 113), tone(h, 36, 115)], "each key is in the text colour and its label dim")
    t.assert_equal([0, 0, 0, 0], [tone(h, 36, 0), tone(h, 36, 11), tone(h, 36, 76), tone(h, 36, 119)], "the other cells of the head hold no tone")

    # Narrower, whole hints drop from the right and `? keys` stays.
    t.table([
      ["50 cols drop r restart", [24, 50], head_text(50, "⏎ logs  s start  x stop  ? keys")],
      ["36 cols keep two hints", [24, 36], head_text(36, "⏎ logs  ? keys")],
      ["28 cols keep ? keys alone", [24, 28], head_text(28, "? keys")]
    ]) do |size|
      head_row(size[0].to_i, size[1].to_i)
    end

    # The head costs no row: the eight container rows stay on rows 26 to 33
    # at 120x36, and the head is the row under the separator on row 24.
    h = opened(36, 120)
    names = ["shop-api-1", "shop-worker-1", "shop-postgres-1", "shop-redis-1", "shop-nginx-1", "shop-kafka-1", "shop-migrate-1", "mailpit"]
    got = ""
    i = 0
    while i < names.length
      got += h.row(26 + i).include?(names[i].to_s) ? "y" : "n"
      i += 1
    end
    t.assert_equal(["yyyyyyyy", true, "─", false], [got, h.row(25).start_with?(" containers"), h.row(24)[5, 1], h.row(34).include?("shop")], "the eight rows stay on rows 26 to 33 under the head on row 25")

    # Scenario "A refused head changes nothing": nine hints, a hint holding an
    # escape, a count of 13 bytes, and an unknown title each fail with the
    # reason, and the head row stays as it was.
    h = opened(36, 120)
    before = h.row(25)
    requests = h.assembly.window_requests
    nine = ["a 1", "b 2", "c 3", "d 4", "e 5", "f 6", "g 7", "h 8", "i 9"]
    refusals = [
      requests.set_scratch_head("containers", "containers", "8", nine),
      requests.set_scratch_head("containers", "containers", "8", ["\e[31m red"]),
      requests.set_scratch_head("containers", "containers", "1234567890123", ["a 1"]),
      requests.set_scratch_head("containers", "nope", "8", ["a 1"])
    ]
    t.assert_equal([false, false, false, false], refusals.map { |r| r.ok }, "every refused head fails")
    t.assert_equal(["Too many hints: at most 8", "A hint is plain text of at most 40 bytes", "The count is plain text of at most 12 bytes", "No scratch buffer nope"], refusals.map { |r| r.message }, "each refusal names its reason")
    t.assert_equal(before, h.row(25), "the head row stays as it was")

    t.finish
  end
end

EditorContainersHeadTest.main if __FILE__ == $0
