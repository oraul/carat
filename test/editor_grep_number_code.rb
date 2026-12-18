require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The grep rows' number and code columns (docs/design.md section 9): the
# line numbers right-aligned to the widest number of the result set, the
# code with its leading blanks stripped so it starts at one column on every
# row, no colon anywhere. With paths of up to 14 cells and two-digit
# numbers the code starts at col 25 of an 80-column screen (the list window
# starts at col 3, its mark takes 2, then 14, 2, 2, and 2 cells); at 120
# and 160 columns the list is 36 wide, the floor, the widest path being 14
# cells, and the path column gives way to 11 cells, the code at col 22.
# Checked at 80 by 24, 120 by 36, and 160 by 48.
#
# Scenario: The line numbers are right-aligned to the widest.
# Scenario: The code starts at one column with its blanks stripped.
# Scenario: The matched words are marked at their column in the code.
module EditorGrepNumberCodeTest
  H = Carat::Domain::Highlight
  ROOT = "/p"

  # /p with needle on line 3 of lib/a.rb after four spaces, on line `deep`
  # of docs/ide.md after a tab, and on line 5 of src/gridlib.rb after three
  # spaces. A line with a tab shows its marks nowhere, since the row is no
  # longer the line's text, so the marked row is the last.
  #: (Integer) -> Carat::Doubles::MemoryFiles
  def self.disk(deep)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/a.rb", "x\ny\n    needle one\n")
    files.put("docs/ide.md", "line\n" * (deep - 1) + "\tneedle two\n")
    files.put("src/gridlib.rb", "a\nb\nc\nd\n   needle three\n")
    files
  end

  # A grep over the disk for needle at the size.
  #: (Integer, Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, deep)
    h = Carat::Doubles::EditorHarness.new(files: disk(deep), config: Carat::Doubles::FixedConfig.with(""), rows: rows.to_i, cols: cols.to_i, plugins: [Carat::Plugins::Finder::Plugin.new])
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

  # The group, without its layer, of the cell of the list's row r (0 is the
  # query row) at the text column col.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Integer
  def self.group(h, r, col)
    window = h.state.tab.floats.at(0).window
    H.base(h.frame.hl_at(window.row + r, window.col + col))
  end

  # The code's column in the list's text: after the mark, the path column
  # (14 cells, 11 at 120 and 160 where the list is 36 wide), two cells,
  # the numbers, two cells.
  #: (Integer, Integer) -> Integer
  def self.code_col(cols, digits)
    path = cols >= 120 ? 11 : 14
    2 + path + 2 + digits + 2
  end

  # The three rows for needle, the two-digit and three-digit numbers: the
  # path column is 14 cells, at 120 and 160 the third path cut from the left
  # to 11.
  #: (Integer, Integer) -> Array[String]
  def self.rows_of(cols, deep)
    wide = deep == 100
    if cols >= 120
      return ["▎ lib/a.rb       3  needle one", "  docs/ide.md  100  needle two", "  …gridlib.rb    5  needle three"] if wide
      return ["▎ lib/a.rb      3  needle one", "  docs/ide.md  12  needle two", "  …gridlib.rb   5  needle three"]
    end
    return ["▎ lib/a.rb          3  needle one", "  docs/ide.md     100  needle two", "  src/gridlib.rb    5  needle three"] if wide
    ["▎ lib/a.rb         3  needle one", "  docs/ide.md     12  needle two", "  src/gridlib.rb   5  needle three"]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_grep_number_code")
    sizes = [[24, 80], [36, 120], [48, 160]]

    # Scenario: The line numbers are right-aligned to the widest. Lines 3,
    # 12, and 5 share two digits; with line 100 they share three.
    sizes.each do |size|
      h = session(size[0], size[1], 12)
      t.assert_equal(rows_of(size[1], 12), lines(h), "the numbers are right-aligned to two digits at #{size[1]}")
    end
    sizes.each do |size|
      h = session(size[0], size[1], 100)
      t.assert_equal(rows_of(size[1], 100), lines(h), "the numbers are right-aligned to three digits at #{size[1]}")
    end

    # Scenario: The code starts at one column with its blanks stripped. The
    # indented lines lose their blanks, and no row holds a colon.
    sizes.each do |size|
      h = session(size[0], size[1], 12)
      starts = []
      colons = false
      lines(h).each do |line|
        starts << line.to_s.index("needle").to_i
        colons = true if line.to_s.include?(":")
      end
      at = code_col(size[1], 2)
      t.assert_equal([[at, at, at], false], [starts, colons], "the code starts at one column and no row holds a colon at #{size[1]}")
    end

    # Scenario: The matched words are marked at their column in the code.
    # The third row's code had three spaces before it.
    sizes.each do |size|
      h = session(size[0], size[1], 12)
      match = H::POPUP_MENU_MATCH
      at = code_col(size[1], 2)
      t.assert_equal([match, match, match, match, match, match], [group(h, 3, at), group(h, 3, at + 1), group(h, 3, at + 2), group(h, 3, at + 3), group(h, 3, at + 4), group(h, 3, at + 5)], "the matched word is marked in the code column at #{size[1]}")
    end
    t.finish
  end
end

EditorGrepNumberCodeTest.main if __FILE__ == $0
