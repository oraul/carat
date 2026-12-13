require_relative "../carat/test_support"
require_relative "../carat/testing"
require_relative "../carat/plugins/hello/plugin"
require_relative "../carat/plugins/explorer/plugin"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The key hint dock of docs/design.md sections 8 and 9: n = 4 columns, 3
# under 100 columns, of floor((cols - 4) / n) cells from col 3, the key
# right-aligned in the widest key of its column, 2 cells, then a label of
# at most colw - key - 4 cells, so two cells stay free before the next
# column; the dock's bottom border on rows - 3. Checked on the drawn cells
# at 80 by 24, 120 by 36, and 160 by 48, rows and columns 0-based.
# Scenario: The columns of the leader.
# Scenario: A key is right-aligned in its column.
module EditorHintColumnsTest
  # An editor of the size on a.txt with the project lines, the explorer
  # and hello plugins, the keys typed, then one wait with no key.
  #: (Integer, Integer, String, String) -> Carat::Doubles::EditorHarness
  def self.dock(rows, cols, project, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    plugins = [Carat::Plugins::Explorer::Plugin.new, Carat::Plugins::Hello::Plugin.new]
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.with(project.to_s), rows: rows.to_i, cols: cols.to_i, plugins: plugins)
    h.open("a.txt")
    h.type(keys.to_s)
    h.wait
    h
  end

  # The row of the dock's bottom border, -1 when none draws.
  #: (Carat::Doubles::EditorHarness, Integer) -> Integer
  def self.bottom(h, rows)
    r = rows - 1
    while r > 0
      return r if h.row(r).include?("╰ ")
      r -= 1
    end
    -1
  end

  # The row of the dock's top border, -1 when none draws.
  #: (Carat::Doubles::EditorHarness, Integer) -> Integer
  def self.top(h, rows)
    r = bottom(h, rows) - 1
    while r > 0
      return r if h.row(r).include?("╭ ")
      r -= 1
    end
    -1
  end

  # The key cell of each of the first count columns of width colw from
  # col 3 on row r, one text for the lot.
  #: (Carat::Doubles::EditorHarness, Integer, untyped, untyped) -> String # a table value is mixed
  def self.keys_on(h, r, colw, count)
    out = +""
    c = 0
    while c < count
      out << h.row(r)[3 + c * colw, 1].to_s
      c += 1
    end
    out
  end

  # Whether the two cells before the next column are blank on every text
  # row, for each of the first count columns (the last column ends at the
  # text room's edge, where the padding and the border are the gap).
  #: (Carat::Doubles::EditorHarness, Integer, untyped, untyped, untyped) -> bool # a table value is mixed
  def self.gaps_blank(h, from, to, colw, count)
    r = from
    while r <= to
      c = 0
      while c < count
        return false unless h.row(r)[3 + c * colw + colw - 2, 2] == "  "
        c += 1
      end
      r += 1
    end
    true
  end

  # Twelve entries under <leader>x, a to l.
  #: () -> String
  def self.twelve
    out = +""
    keys = "abcdefghijkl"
    i = 0
    while i < keys.length
      out << "keymap.normal <leader>x" << keys[i].to_s << " cursor.up\n"
      i += 1
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_hint_columns")

    # Scenario "The leader's nine entries stand in columns": the default
    # leader holds eight entries and the two plugins add two, so nine
    # entries make 3 rows; the dock is 5 rows, its bottom border on
    # rows - 3, its columns at 3, 28, 53 at 80, 3, 32, 61 at 120 (a fourth
    # at 90), and 3, 42, 81 at 160 (a fourth at 120). The first row holds
    # a key at each, a space, a space, and the label.
    [[24, 80, 25], [36, 120, 29], [48, 160, 39]].each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      colw = size[2]
      h = dock(rows, cols, "", "<Space>")
      t.assert_equal([rows - 7, rows - 3], [top(h, rows), bottom(h, rows)], "the dock is five rows above the status bar at #{cols}")
      first = top(h, rows) + 1
      last = bottom(h, rows) - 1
      t.assert_equal(true, h.row(first)[3, 1].to_s != " " && h.row(first)[3 + colw, 1].to_s != " " && h.row(first)[3 + 2 * colw, 1].to_s != " ", "a key starts each of three columns at col 3 + #{colw} * n at #{cols}")
      t.assert_equal(["  ", "  ", "  "], [h.row(first)[4, 2], h.row(first)[4 + colw, 2], h.row(first)[4 + 2 * colw, 2]], "two cells stand between a key and its label at #{cols}")
      t.assert_equal(true, gaps_blank(h, first, last, colw, 2), "no label passes colw - 2 cells of its column but the last at #{cols}")
      shown = +""
      r = first
      while r <= last
        shown << h.row(r)
        r += 1
      end
      t.assert_equal(false, shown.include?("focus it, or close it"), "the explorer's 60-cell label is shortened at #{cols}")
      t.assert_equal(true, shown.include?("Toggle the file tree"), "the explorer's entry reads Toggle the file tree at #{cols}")
    end

    # Scenario "Four columns, three under 100 columns": twelve entries make
    # 3 rows of four at 100 columns and more, 4 rows of three under them.
    [[24, 99, 3, 31, 4, "aei"], [24, 100, 4, 24, 3, "adgj"], [36, 120, 4, 29, 3, "adgj"], [48, 160, 4, 39, 3, "adgj"]].each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      count = size[2]
      colw = size[3]
      height = size[4]
      starts = size[5]
      h = dock(rows, cols, twelve, "<Space>x")
      t.assert_equal([rows - 4 - height, rows - 3], [top(h, rows), bottom(h, rows)], "twelve entries make #{height} rows at #{cols}")
      first = top(h, rows) + 1
      t.assert_equal(starts.to_s, keys_on(h, first, colw, count), "the #{count} columns of #{colw} cells start at col 3 and show their first key at #{cols}")
      t.assert_equal(true, gaps_blank(h, first, first + height - 1, colw, count - 1), "two cells stay free before each next column at #{cols}")
    end

    # Scenario "The key is right-aligned in the widest key of its column":
    # a (one cell) and ^S (two) in one column put the keys' last cells
    # together and the labels on one column, 2 cells after.
    h = dock(24, 80, "keymap.normal <leader>xa cursor.up\nkeymap.normal <leader>x<C-s> cursor.down\nkeymap.normal <leader>xb cursor.up\nkeymap.normal <leader>xc cursor.up\nkeymap.normal <leader>xd cursor.up\nkeymap.normal <leader>xe cursor.up\n", "<Space>x")
    first = top(h, 24) + 1
    keys = [h.row(first)[3, 2].to_s, h.row(first + 1)[3, 2].to_s]
    t.assert_equal([" a", "^S"], keys.sort, "a one-cell key is right-aligned in a column whose widest key is two cells")
    t.assert_equal([true, true, "  ", "  "], [h.row(first)[7, 1].to_s != " ", h.row(first + 1)[7, 1].to_s != " ", h.row(first)[5, 2], h.row(first + 1)[5, 2]], "the labels of one column start at the same cell, 2 cells after the key")

    t.finish
  end
end

EditorHintColumnsTest.main if __FILE__ == $0
