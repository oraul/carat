require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A grep row's path column gives way before its code column gets fewer than
# 16 cells (docs/design.md section 9): the list is 36 wide beside a preview
# until a path is wider, so at 120 columns its 34 cells after the mark hold
# the path, the number, two gaps of two cells, and the code, and a wider
# number narrows the path column, never the code under 16 cells. Checked on
# the drawn cells of the first row, columns 0-based, the list's text from
# col 3 (mark 3-4, path from 5).
# Scenario: The path column gives way to a three-digit number.
# Scenario: The path column keeps eleven cells with two-digit numbers.
# Scenario: The path column gives way to a four-digit number.
# Scenario: The path column gives way to a five-digit number.
# Scenario: A list as wide as its paths keeps a third for the path.
module EditorFinderGrepRoomTest
  ROOT = "/p"
  SPACE = 32
  LONG = "lib/long_path_name_here.rb"
  GRID = "src/gridlib.rb"
  WIDE = "lib/a_path_name_long_enough_to_widen_the_list.rb"

  # /p with path holding the needle line on line number, after number - 1
  # empty lines, and a guide file that holds none.
  #: (String, Integer) -> Carat::Doubles::MemoryFiles
  def self.disk(path, number)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put(path, "\n" * (number - 1) + "needle" + "x" * 60 + "\n")
    files.put("docs/guide.md", "guide\n")
    files
  end

  #: (Integer, Integer, String, Integer) -> Carat::Doubles::EditorHarness
  def self.picker(rows, cols, path, number)
    h = Carat::Doubles::EditorHarness.with_plugins(disk(path, number), rows, cols, [Carat::Plugins::Finder::Plugin.new])
    h.open("docs/guide.md")
    h.type("<Space>fgneedle")
    h
  end

  # The characters of the cells from col from to col to, wide characters
  # once.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> String
  def self.span(h, row, from, to)
    out = +""
    c = from
    while c <= to
      out << h.frame.code_at(row, c) if h.frame.width_at(row, c) > 0
      c += 1
    end
    out
  end

  # The first row's path column from col p for n cells (the path's last n
  # - 1 characters after a cut mark), its number from col q for d digits,
  # and its code from the column after the gap to col last, cut with the
  # mark on the last cell; the cells between the columns blank.
  #: (Carat::Doubles::EditorHarness, String, Integer, Integer, Integer, Integer, Integer, Integer) -> Array[untyped] # the rows read are mixed
  def self.row_of(h, path, p, n, q, digits, number, last)
    row = 4
    tail = path.length > n ? "…" + path[path.length - n + 1, n - 1] : path
    code = q + digits + 2
    kept = last - code
    want = [tail, number.to_s, "needle" + "x" * (kept - 6) + "…"]
    got = [span(h, row, p, p + n - 1), span(h, row, q, q + digits - 1), span(h, row, code, last)]
    [want, got, span(h, row, p + n, q - 1).strip, span(h, row, q + digits, code - 1).strip]
  end

  #: (Carat::Testing, Carat::Doubles::EditorHarness, String, Integer, Integer, Integer, Integer, Integer, Integer, String) -> void
  def self.check(t, h, path, p, n, q, digits, number, last, label)
    r = row_of(h, path, p, n, q, digits, number, last)
    t.assert_equal(r[0].join("|"), r[1].join("|"), label)
    t.assert_equal(["", ""], [r[2], r[3]], label + ": the gaps are blank")
    t.assert_equal(SPACE, h.frame.code_at(4, last + 1), label + ": the cell after the code is padding")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_finder_grep_room")

    # Scenario: The path column gives way before the code gets fewer than 16 cells.
    # Scenario: The path column gives way to a three-digit number: at 120
    # the path takes 5-15 (11 cells), the number 18-20, the code 23-38
    # (16 cells) with its mark on 38.
    h = picker(36, 120, LONG, 100)
    check(t, h, LONG, 5, 11, 18, 3, 100, 38, "at 120 a three-digit number leaves the path 5-15, the number 18-20, the code 23-38")

    # Scenario: The path column keeps eleven cells with two-digit numbers:
    # path 5-15, numbers 18-19, code 22-38 (17 cells).
    h = picker(36, 120, GRID, 12)
    check(t, h, GRID, 5, 11, 18, 2, 12, 38, "at 120 a two-digit number leaves the path 5-15, the number 18-19, the code 22-38")

    # Scenario: The path column gives way to a four-digit number: path
    # 5-14, numbers 17-20, code 23-38.
    h = picker(36, 120, LONG, 1000)
    check(t, h, LONG, 5, 10, 17, 4, 1000, 38, "at 120 a four-digit number leaves the path 5-14, the number 17-20, the code 23-38")

    # Scenario: The path column gives way to a five-digit number: path
    # 5-13, numbers 16-20, code 23-38.
    h = picker(36, 120, LONG, 10000)
    check(t, h, LONG, 5, 9, 16, 5, 10000, 38, "at 120 a five-digit number leaves the path 5-13, the number 16-20, the code 23-38")

    # Scenario: A list as wide as its paths keeps a third for the path: at
    # 160 with a 48-cell path the list is 50 wide, the path 5-20 (16 cells),
    # the number 23-25, the code 28-52 (25 cells).
    h = picker(48, 160, WIDE, 100)
    check(t, h, WIDE, 5, 16, 23, 3, 100, 52, "at 160 a three-digit number leaves the path 5-20, the number 23-25, the code 28-52")

    t.finish
  end
end

EditorFinderGrepRoomTest.main if __FILE__ == $0
