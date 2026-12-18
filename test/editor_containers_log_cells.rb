require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The cells of a log tab at 80x24, 120x36, and 160x48: the log rows run from
# row 2 to rows - 3 (20, 32, and 44 rows), the window shows no number
# column, col 0 is the mark column, col 1 padding, the text runs from col 2
# to cols - 2 (77, 117, and 157 cells) and col cols - 1 stays free, and the
# status bar names the buffer and its type, logs. The split place keeps the
# same rule from the window's x: marks at x, text from x + 2 to cols - 2.
module EditorContainersLogCellsTest
  ID = "0123456789ab"

  # An editor of rows by cols over plugin.rb with the containers plugin, one
  # container, and its logs open with a short line, another, and a line
  # longer than any window.
  #: (Carat::Domain::Config, Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.opened(config, rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    h.containers.push_line(ID, "alpha")
    h.containers.push_line(ID, "beta")
    h.containers.push_line(ID, "x" * 300)
    h.wait
    h
  end

  # The character of a cell.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> String
  def self.char(h, row, col)
    h.frame.cell(row, col).char.to_s
  end

  # What the tab shows at the size: the window's row, col, height, and
  # width, the first row's text, the cells at the long line's two ends and
  # its free last column, the mark column's group and its padding's, and
  # the cursor, which follows the tail onto the long line's last row.
  #: (Integer, Integer) -> String
  def self.tab(rows, cols)
    h = opened(Carat::Doubles::FixedConfig.defaults, rows, cols)
    w = h.windows[0]
    [w[0], w[1], w[2], w[3]].join(",") + "|" + h.row(2) + "|" + char(h, 4, 2) + char(h, 4, cols - 2) + char(h, 4, cols - 1) + "|" + h.frame.cell(3, 0).hl.to_s + "," + h.frame.cell(3, 1).hl.to_s + "|" + h.frame.cursor_row.to_s + "," + h.frame.cursor_col.to_s
  end

  # What the split shows at the size: the head's first cell, the first
  # row's first text cell, the cells at the long line's two ends and its
  # free last column, and the cursor.
  #: (Integer, Integer, Integer) -> String
  def self.split(rows, cols, x)
    h = opened(Carat::Doubles::FixedConfig.with_user("plugin.containers.logs split\n"), rows, cols)
    char(h, 0, x + 1) + char(h, 1, x) + char(h, 1, x + 2) + "|" + char(h, 3, x + 2) + char(h, 3, cols - 2) + char(h, 3, cols - 1) + "|" + h.frame.cursor_row.to_s + "," + h.frame.cursor_col.to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_cells")
    hl = Carat::Domain::Highlight

    # Scenario "The log tab's head row and rows": the window starts on row 2
    # and holds rows - 4 rows, its text from col 2 to cols - 2.
    t.table([
      ["80x24 holds 20 rows and 77 cells", [24, 80], "2,0,20,80|  alpha|xx |#{hl::SIGN_COLUMN},0|7,2"],
      ["120x36 holds 32 rows and 117 cells", [36, 120], "2,0,32,120|  alpha|xx |#{hl::SIGN_COLUMN},0|6,2"],
      ["160x48 holds 44 rows and 157 cells", [48, 160], "2,0,44,160|  alpha|xx |#{hl::SIGN_COLUMN},0|5,2"]
    ]) do |size|
      tab(size[0].to_i, size[1].to_i)
    end

    # The status bar names the buffer and its type, dim: the name at 11-20
    # and logs at 23-26 at every size.
    h = opened(Carat::Doubles::FixedConfig.defaults, 36, 120)
    t.assert_equal(true, h.status_row.start_with?(" NORMAL    shop-api-1  logs"), "the status bar names the buffer and the type logs")
    t.assert_equal([hl::STATUS, hl::STATUS_DIM], [h.frame.cell(34, 20).hl, h.frame.cell(34, 23).hl], "the name is in the status tone and the type dim")

    # The split keeps the rule from the window's x.
    t.table([
      ["80x24 split from col 47", [24, 80, 47], "s a|xx |12,49"],
      ["120x36 split from col 61", [36, 120, 61], "s a|xx |8,63"]
    ]) do |size|
      split(size[0].to_i, size[1].to_i, size[2].to_i)
    end

    t.finish
  end
end

EditorContainersLogCellsTest.main if __FILE__ == $0
