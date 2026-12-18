require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The grep rows' path column (docs/design.md section 9): the path padded to
# the widest path of the whole result set, never of the shown rows, and at
# most a third of the list's text, cut from the left with a dim `…` when it
# is longer. Checked at 80 by 24, 120 by 36, and 160 by 48; a row is its
# 2-cell mark, the path column, 2 cells, the number, 2 cells, the code.
#
# Scenario: Paths, numbers, and code stand in columns.
# Scenario: The path column is as wide as the widest path.
# Scenario: The path column does not move while the list scrolls.
# Scenario: A long path is cut from the left with a dim ellipsis.
# Scenario: The path column is cut from the left.
module EditorGrepPathColumnTest
  H = Carat::Domain::Highlight
  ROOT = "/p"
  LONG = "alpha/beta/gamma/delta/epsilon/zeta.rb"

  # The shown tail of LONG for a path column of 23, 11, and 12 cells (the
  # third of the text at 80 columns, of 36 at 120, and of 40 at 160, where
  # the list is as wide as LONG, 38 cells, and its mark).
  CUT = { "80" => "…/delta/epsilon/zeta.rb", "120" => "…on/zeta.rb", "160" => "…lon/zeta.rb" }

  # The three rows of the widest-path scenario: at 120 and 160 the list is
  # 36 wide, the floor, so the 14-cell path is cut to 11 cells.
  #: (Integer) -> Array[String]
  def self.widest_rows(cols)
    return ["▎ lib/a.rb     1  needle one", "  docs/ide.md  1  needle two", "  …gridlib.rb  1  needle three"] if cols >= 120
    ["▎ lib/a.rb        1  needle one", "  docs/ide.md     1  needle two", "  src/gridlib.rb  1  needle three"]
  end

  # The two rows of the scrolling scenario: the path column is the widest
  # path's, 14 cells, at 120 and 160 the third of the list, 11.
  #: (Integer) -> Array[String]
  def self.scrolled_rows(cols)
    return ["▎ a/01.rb      1  needle", "  a/02.rb      1  needle"] if cols >= 120
    ["▎ a/01.rb         1  needle", "  a/02.rb         1  needle"]
  end

  # /p with needle in lib/a.rb, docs/ide.md, and src/gridlib.rb (14 cells),
  # and in LONG when with_long, and in eighteen short files named a/01.rb
  # to a/18.rb when many.
  #: (bool, bool) -> Carat::Doubles::MemoryFiles
  def self.disk(with_long, many)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/a.rb", "needle one\n")
    files.put("docs/ide.md", "needle two\n")
    files.put("src/gridlib.rb", "needle three\n")
    files.put(LONG, "needle four\n") if with_long
    if many
      n = 1
      while n <= 18
        files.put("a/#{n < 10 ? "0" : ""}#{n}.rb", "needle\n")
        n += 1
      end
    end
    files
  end

  # A grep over the disk for needle at the size.
  #: (Integer, Integer, bool, bool) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, with_long, many)
    h = Carat::Doubles::EditorHarness.new(files: disk(with_long, many), config: Carat::Doubles::FixedConfig.with(""), rows: rows.to_i, cols: cols.to_i, plugins: [Carat::Plugins::Finder::Plugin.new])
    h.open("lib/a.rb")
    h.type("<Space>fgneedle")
    h
  end

  # The list rows, under the query row.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.lines(h)
    all = h.state.tab.floats.at(0).window.buffer.lines
    all[1, all.length - 1].to_a
  end

  # The row that holds the text, "".
  #: (Carat::Doubles::EditorHarness, String) -> String
  def self.row_with(h, text)
    found = ""
    lines(h).each { |line| found = line.to_s if line.to_s.include?(text) }
    found
  end

  # The group, without its layer, of the cell of the list's row r (0 is the
  # query row) at the text column col.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Integer
  def self.group(h, r, col)
    window = h.state.tab.floats.at(0).window
    H.base(h.frame.hl_at(window.row + r, window.col + col))
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_grep_path_column")
    sizes = [[24, 80], [36, 120], [48, 160]]

    # Scenario: The path column is as wide as the widest path. The widest
    # is 14 cells, so a short path is padded to it and the number follows.
    sizes.each do |size|
      h = session(size[0], size[1], false, false)
      t.assert_equal(widest_rows(size[1]), lines(h), "the paths stand in a column of the widest path's width at #{size[1]}")
    end

    # Scenario: The path column does not move while the list scrolls. The
    # widest path ranks after more rows than the list shows, and the first
    # row is padded to it.
    sizes.each do |size|
      h = session(size[0], size[1], false, true)
      t.assert_equal(scrolled_rows(size[1]), [lines(h)[0], lines(h)[1]], "a path past the shown rows still sets the column at #{size[1]}")
    end

    # Scenario: A long path is cut from the left with a dim ellipsis. The
    # column is a third of the text wide and the file name shows whole.
    sizes.each do |size|
      h = session(size[0], size[1], true, false)
      cut = CUT[size[1].to_s]
      row = row_with(h, "four")
      t.assert_equal("  #{cut}  1  needle four", row, "a long path is cut from the left at #{size[1]}")
      extra = H::POPUP_MENU_EXTRA
      menu = H::POPUP_MENU
      r = lines(h).index(row).to_i + 1
      t.assert_equal([extra, menu], [group(h, r, 2), group(h, r, 2 + cut.length - 1)], "the cut mark is dim and the file name is not at #{size[1]}")
    end
    t.finish
  end
end

EditorGrepPathColumnTest.main if __FILE__ == $0
