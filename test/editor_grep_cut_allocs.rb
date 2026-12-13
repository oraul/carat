require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The list beside a preview is as wide as the widest path of its listing,
# never under 36 cells (docs/design.md section 9), so a path column of 11
# cells cuts the paths of a deep tree from the left, and a code column of
# 18 cuts an indented line, row after row of every screen of hits. A row is
# built in place into the one string it is: the path, the number's digits,
# and the code are appended whole and what the cut hides, the code's
# leading blanks included, is taken out of it, so no string is made for the
# tail of a path, for the number, or for the part of a line that stays. The
# bench's grep scenario counts the objects of every key (make
# bench-budget), which a copy of each of the three raised by 70 once the
# list got narrower.
#
# Scenario: A cut path shows its tail after a dim ellipsis.
# Scenario: A cut line shows its characters after its path and number.
# Scenario: A row costs one string however it is cut.
module EditorGrepCutAllocsTest
  PLAIN = "  "
  WIDTH = 36

  LINE = "    needle with an indented line of code"

  # A grep over a file per number n below count, named prefix and n, each
  # holding the line with the needle.
  #: (String, Integer) -> Carat::Plugins::Finder::Grep
  def self.index(prefix, count)
    grep = Carat::Plugins::Finder::Grep.new
    n = 0
    while n < count
      grep.add_file("#{prefix}#{n}.rb", [LINE])
      n += 1
    end
    grep.search("needle")
    grep
  end

  # The bytes building every row of the grep at WIDTH takes, -1 when a
  # collection ran meanwhile, which makes the figure meaningless.
  #: (Carat::Plugins::Finder::Grep) -> Integer
  def self.cost(grep)
    cycle = GC.stat("cycle")
    before = GC.stat("bytes")
    row = 0
    while row < grep.count
      grep.row_text(row, PLAIN, WIDTH)
      row += 1
    end
    after = GC.stat("bytes")
    cycle == GC.stat("cycle") ? after - before : -1
  end

  # The bytes of building 40 rows with a cut path, a cut indented line,
  # and a number: the least of a few tries that no collection spoiled,
  # 1 million when all were.
  #: () -> Integer
  def self.least
    least = 1_000_000
    try = 0
    while try < 5
      cost = cost(index("lib/deep/dir/f", 40))
      least = cost if cost >= 0 && cost < least
      try += 1
    end
    least
  end

  #: (String) -> Array[String]
  def self.shown(prefix)
    grep = index(prefix, 3)
    out = []
    row = 0
    while row < grep.count
      out << grep.row_text(row, PLAIN, WIDTH)
      row += 1
    end
    out.sort!
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_grep_cut_allocs")

    # Scenario: A cut path shows its tail after a dim ellipsis.
    # Scenario: A cut line shows its characters after its path and number.
    t.assert_equal(["  …/dir/f0.rb  1  needle with an in…", "  …/dir/f1.rb  1  needle with an in…", "  …/dir/f2.rb  1  needle with an in…"], shown("lib/deep/dir/f"), "the path column is 11 cells, a longer path ends in its tail after the cut mark, the code is 18")

    # Scenario: A row costs one string however it is cut.
    t.assert_equal(true, least < 18000, "40 cut rows hold under 18000 bytes")

    t.finish
  end
end

EditorGrepCutAllocsTest.main if __FILE__ == $0
