require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The containers panel's rows (containers, requirement "The panel's head
# names the count and the keys"): the rows start at col 1, the cursor row
# the clay `▎` at col 0 with the selection fill from col 0 to cols - 1 and
# the name bold; the columns are the name at col 1, the state two cells after
# the widest name of the whole set, and the image two cells after the widest
# state, dim; the states are toned, `running` dim, `restarting` yellow, and
# `exited` faint. The same columns at 80x24, 120x36, and 160x48.
module EditorContainersColumnsTest
  # The rows of the fixture as the panel draws them: the name padded to 15
  # cells, the state to 10, and the image; the first is the cursor row, which
  # holds the bar at col 0.
  ROWS = [
    "▎shop-api-1       running     registry.local/shop/api:2026.12.3",
    " shop-worker-1    running     registry.local/shop/worker:2026.12.3",
    " shop-postgres-1  running     postgres:16",
    " shop-redis-1     running     redis:7-alpine",
    " shop-nginx-1     running     nginx:1.27-alpine",
    " shop-kafka-1     restarting  bitnami/kafka:3.7",
    " shop-migrate-1   exited      registry.local/shop/api:2026.12.3",
    " mailpit          running     axllent/mailpit:v1.21"
  ]

  # An editor of rows by cols over plugin.rb with the containers plugin and
  # eight containers, the panel open with the cursor on its first row.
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

  # The screen row of the panel's first container row.
  #: (Integer) -> Integer
  def self.first(rows)
    rows - 10
  end

  # The eight rows of the panel as drawn, joined.
  #: (Carat::Doubles::EditorHarness, Integer) -> String
  def self.drawn(h, rows)
    out = ""
    i = 0
    while i < 8
      out += "|" if i > 0
      out += h.row(first(rows) + i)
      i += 1
    end
    out
  end

  # The highlight of the cell of the row at the column.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Integer
  def self.tone(h, row, col)
    h.frame.cell(row, col).hl
  end

  # The cursor row's cells at the size: the bar and its tone, the fill at
  # col 1, in the gap before the state, and in the last column.
  #: (Integer, Integer) -> String
  def self.cursor_row(rows, cols)
    h = opened(rows, cols)
    r = first(rows)
    h.frame.cell(r, 0).char + "|" + tone(h, r, 0).to_s + "|" + tone(h, r, 1).to_s + "|" + tone(h, r, 17).to_s + "|" + tone(h, r, cols - 1).to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_columns")
    hl = Carat::Domain::Highlight

    # Scenario "The panel columns": name, state, image, from col 1, the same
    # at every size; col 0 of the cursor row, the first, holds the bar.
    want = ROWS.join("|")
    t.table([
      ["80x24 rows", [24, 80], want],
      ["120x36 rows", [36, 120], want],
      ["160x48 rows", [48, 160], want]
    ]) do |size|
      drawn(opened(size[0].to_i, size[1].to_i), size[0].to_i)
    end

    # The cursor row: the clay bar at col 0, the selection fill from col 1 to
    # the last column, whatever the size.
    bar = "▎|" + hl::POPUP_MENU_MARK_SELECTED.to_s + "|" + hl::POPUP_MENU_LABEL_SELECTED.to_s + "|" + hl::POPUP_MENU_LABEL_SELECTED.to_s + "|" + hl::POPUP_MENU_LABEL_SELECTED.to_s
    t.table([
      ["80x24 cursor row", [24, 80], bar],
      ["120x36 cursor row", [36, 120], bar],
      ["160x48 cursor row", [48, 160], bar]
    ]) do |size|
      cursor_row(size[0].to_i, size[1].to_i)
    end

    # The states are toned, the image dim, the name plain, on the rows below
    # the cursor row at 120x36: running on row 27, restarting on row 31,
    # exited on row 32.
    h = opened(36, 120)
    t.assert_equal([hl::MESSAGE_DIM, hl::MESSAGE_DIM, 0, hl::MESSAGE_DIM, hl::MESSAGE_DIM], [tone(h, 27, 18), tone(h, 27, 24), tone(h, 27, 25), tone(h, 27, 30), tone(h, 27, 60)], "running is dim from col 18 to 24 and its image dim from col 30")
    t.assert_equal([hl::MESSAGE_WARNING, hl::MESSAGE_WARNING, 0, hl::MESSAGE_DIM], [tone(h, 31, 18), tone(h, 31, 27), tone(h, 31, 28), tone(h, 31, 30)], "restarting is yellow from col 18 to 27")
    t.assert_equal([hl::NON_TEXT, hl::NON_TEXT, 0, hl::MESSAGE_DIM], [tone(h, 32, 18), tone(h, 32, 23), tone(h, 32, 24), tone(h, 32, 30)], "exited is faint from col 18 to 23")
    t.assert_equal([0, 0, 0, " "], [tone(h, 27, 0), tone(h, 27, 1), tone(h, 27, 17), h.frame.cell(27, 0).char], "a row below the cursor holds no bar and its name no tone")

    # The cursor moves: the bar and the fill go to the next row, the name of
    # the row left plain.
    h.type("j")
    t.assert_equal(["▎", hl::POPUP_MENU_LABEL_SELECTED, " ", hl::MESSAGE_DIM], [h.frame.cell(27, 0).char, tone(h, 27, 18), h.frame.cell(26, 0).char, tone(h, 26, 18)], "the bar and the fill follow the cursor and the row left shows its state tone")

    t.finish
  end
end

EditorContainersColumnsTest.main if __FILE__ == $0
