require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# In the finder's prompt Ctrl-D moves the highlight down by half a page,
# floor(list rows / 2), and Ctrl-U up by as many, in the files, grep,
# buffer, and recent lists: 7 at 80 by 24 with 15 list rows, 13 at 120 by 36
# with 27, 19 at 160 by 48 with 39, and 20 at 200 by 50 with 41. The highlight
# stops at the first and the last match; the list keeps its own top, which
# scrolls by the same amount so the highlight keeps its screen row as in
# Vim, clamped to 0 and to matches - rows, and reset to 0 when the query
# changes; Ctrl-N, Ctrl-P, and the arrows scroll only when the highlight
# leaves the rows. The preview follows with one read per key, none for a key
# that changes nothing, and a grep preview recentres on its hit's line.
# Rows and columns are 0-based; the list rows of 120 by 36 are 4 to 30.
# Scenario: A page is half the list rows at 80, 120, 160, and 200.
# Scenario: The highlight keeps its screen row and stops at the ends.
# Scenario: The arrows scroll only when the highlight leaves the rows.
# Scenario: A short list pages from its first match to its last.
# Scenario: The preview reads the highlighted file once for each key.
# Scenario: Typing resets the list's top.
# Scenario: Grep pages its hits and the preview recentres.
# Scenario: The buffer and recent pickers page.
module EditorFinderPageTest
  ROOT = "/p"
  BAR = 0x258E
  MARK_COL = 3

  # A file store that counts the reads of the files under lib/f and notes
  # the last path read.
  class CountingFiles < Carat::Doubles::MemoryFiles
    attr_reader :reads #: Integer
    attr_reader :last #: String

    #: () -> void
    def initialize
      super()
      @reads = 0
      @last = ""
    end

    # @rbs path: String
    # @rbs limit: Integer
    def read(path, limit)
      if path.include?("/lib/f")
        @reads += 1
        @last = path
      end
      super(path, limit)
    end
  end

  #: (Integer, Integer) -> String
  def self.pad(n, width)
    text = n.to_s
    text = "0" + text while text.length < width
    text
  end

  # The name of file n: lib/f000.rb to lib/f099.rb.
  #: (Integer) -> String
  def self.name(n)
    "lib/f" + pad(n, 3) + ".rb"
  end

  # A project of count files, each holding its number, and with grep lib/g.rb
  # holding 60 lines "needle NN".
  #: (Integer, bool) -> EditorFinderPageTest::CountingFiles
  def self.disk(count, grep)
    files = CountingFiles.new
    files.move_to(ROOT)
    n = 0
    while n < count
      files.put(name(n), "file #{n}\n")
      n += 1
    end
    return files unless grep
    text = +""
    n = 1
    while n <= 60
      text << "needle #{pad(n, 2)}\n"
      n += 1
    end
    files.put("lib/g.rb", text)
    files
  end

  # A finder session at rows by cols over files, the keys typed.
  #: (EditorFinderPageTest::CountingFiles, Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.picker(files, rows, cols, keys)
    h = Carat::Doubles::EditorHarness.with_plugins(files, rows, cols, [Carat::Plugins::Finder::Plugin.new])
    h.open(name(0))
    h.type(keys.to_s)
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

  # The list rows of the picker at rows by cols: the rows less the border,
  # the query, and the step on both ends.
  #: (Integer) -> Integer
  def self.list_rows(rows)
    rows - 9
  end

  # The screen row of the highlight, the row of the list whose mark is the
  # bar, -1 for none.
  #: (Carat::Doubles::EditorHarness, Integer) -> Integer
  def self.bar_row(h, rows)
    r = 4
    while r < 4 + list_rows(rows)
      return r if h.frame.code_at(r, MARK_COL) == BAR
      r += 1
    end
    -1
  end

  # The path text of the list rows, from the first row down.
  #: (Carat::Doubles::EditorHarness, Integer) -> Array[String]
  def self.shown(h, rows)
    out = []
    r = 4
    while r < 4 + list_rows(rows)
      out << span(h, r, 5, 38).strip
      r += 1
    end
    out
  end

  # The highlighted row's path text and its screen row.
  #: (Carat::Doubles::EditorHarness, Integer) -> Array[untyped] # the rows read are mixed
  def self.lit(h, rows)
    r = bar_row(h, rows)
    [span(h, r, 5, 38).strip, r]
  end

  # The reads of the files the keys took, then the last path.
  #: (Carat::Doubles::EditorHarness, EditorFinderPageTest::CountingFiles, String) -> Integer
  def self.read_after(h, files, keys)
    before = files.reads
    h.type(keys.to_s)
    files.reads - before
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_finder_page")

    # Scenario: A page is half the list rows at 80, 120, 160, and 200: the
    # highlight moves 7, 13, 19, and 20 matches and Ctrl-U brings it back.
    sizes = [[24, 80, 7], [36, 120, 13], [48, 160, 19], [50, 200, 20]]
    k = 0
    while k < sizes.length
      rows = sizes[k][0]
      cols = sizes[k][1]
      half = sizes[k][2]
      k += 1
      h = picker(disk(100, false), rows, cols, "<Space>ff")
      t.assert_equal([name(0), 4], lit(h, rows), "At #{cols} by #{rows} the highlight starts on the first match")
      h.type("<C-d>")
      t.assert_equal([name(half), 4], lit(h, rows), "At #{cols} by #{rows} Ctrl-D moves #{half} and the list's top follows, the highlight keeping row 4")
      h.type("<C-u>")
      t.assert_equal([name(0), 4], lit(h, rows), "At #{cols} by #{rows} Ctrl-U moves back #{half}")
    end

    # Scenario: The highlight keeps its screen row and stops at the ends: the
    # rows of the page's table at 120 by 36 with 100 matches, each [keys,
    # match, row, reads].
    files = disk(100, false)
    h = picker(files, 36, 120, "<Space>ff")
    steps = [
      ["<C-d>", 13, 4, 1], ["<C-d>", 26, 4, 1], ["<C-d>", 39, 4, 1], ["<C-d>", 52, 4, 1], ["<C-d>", 65, 4, 1],
      ["<C-d>", 78, 9, 1], ["<C-d>", 91, 22, 1], ["<C-d>", 99, 30, 1], ["<C-d>", 99, 30, 0],
      ["<C-u>", 86, 30, 1], ["<C-u>", 73, 30, 1], ["<C-u>", 60, 30, 1], ["<C-u>", 47, 30, 1], ["<C-u>", 34, 30, 1],
      ["<C-u>", 21, 25, 1], ["<C-u>", 8, 12, 1], ["<C-u>", 0, 4, 1], ["<C-u>", 0, 4, 0]
    ]
    k = 0
    while k < steps.length
      keys = steps[k][0].to_s
      reads = read_after(h, files, keys)
      t.assert_equal([name(steps[k][1].to_i), steps[k][2]], lit(h, 36), "Step #{k + 1}: #{keys} puts match #{steps[k][1]} on row #{steps[k][2]}")
      t.assert_equal(steps[k][3], reads, "Step #{k + 1}: #{keys} reads #{steps[k][3]} file")
      k += 1
    end

    # Scenario: The preview reads the highlighted file once for each key:
    # the one read of a key is the highlighted file and none of those it
    # skipped.
    files = disk(100, false)
    h = picker(files, 36, 120, "<Space>ff")
    h.type("<C-d>")
    t.assert_equal(ROOT + "/" + name(13), files.last, "The one read of Ctrl-D is the file it lands on, not the 12 it skipped")
    h.type("<C-u>")
    t.assert_equal(ROOT + "/" + name(0), files.last, "Ctrl-U reads the file it lands on")

    # Scenario: The arrows scroll only when the highlight leaves the rows:
    # from match 34 on row 30 (top 8) Up leaves the top where it is, and
    # Down at the last row scrolls by one.
    files = disk(100, false)
    h = picker(files, 36, 120, "<Space>ff<C-d><C-d><C-d><C-d><C-d><C-d><C-d><C-d><C-u><C-u><C-u><C-u><C-u>")
    t.assert_equal([name(34), 30], lit(h, 36), "Five pages back from the end leave match 34 on row 30")
    h.type("<Up>")
    t.assert_equal([name(33), 29], lit(h, 36), "Up moves the highlight to row 29 and leaves the top at 8")
    h.type("<C-p>")
    t.assert_equal([name(32), 28], lit(h, 36), "Ctrl-P moves the highlight to row 28")
    h.type("<C-n><C-n><C-n><C-n>")
    t.assert_equal([name(36), 30], lit(h, 36), "Ctrl-N down to row 30 scrolls nothing")
    h.type("<C-n>")
    t.assert_equal([name(37), 30], lit(h, 36), "Ctrl-N past the last row scrolls by one")
    h.type("<Down>")
    t.assert_equal([name(38), 30], lit(h, 36), "Down past the last row scrolls by one")

    # Scenario: A short list pages from its first match to its last: ten
    # matches, 27 rows.
    h = picker(disk(10, false), 36, 120, "<Space>ff<C-d>")
    t.assert_equal([name(9), 13], lit(h, 36), "With 10 matches Ctrl-D goes from 0 to 9, the last, on row 13")
    h.type("<C-u>")
    t.assert_equal([name(0), 4], lit(h, 36), "Ctrl-U goes back to the first")

    # Scenario: Typing resets the list's top: after a page the query
    # filters again and the highlight stands on the first match on row 4.
    h = picker(disk(100, false), 36, 120, "<Space>ff<C-d><C-d><C-d><C-d><C-d><C-d>")
    t.assert_equal([name(78), 9], lit(h, 36), "Six pages down stand on match 78 on row 9")
    h.type("f0")
    t.assert_equal(4, bar_row(h, 36), "Typing puts the highlight on the first row of the new matches")
    h.type("<C-d>")
    t.assert_equal(4, bar_row(h, 36), "A page of the new matches keeps the highlight on row 4 (top 13)")

    # Scenario: Grep pages its hits and the preview recentres: 60 hits, the
    # highlight 13 hits down on the same row after a key, the preview's bar
    # on the hit's line.
    files = disk(5, true)
    h = picker(files, 36, 120, "<Space>fgneedle")
    first = shown(h, 36)
    row = bar_row(h, 36)
    t.assert_equal(4, row, "Grep starts on its first hit on row 4")
    h.type("<C-d>")
    row = bar_row(h, 36)
    t.assert_equal([first[13], 4], [span(h, row, 5, 38).strip, row], "Ctrl-D in grep puts hit 13 on row 4")
    layer = h.state.tab.floats
    preview = layer.at(layer.count - 1)
    r = preview.window.row
    marked = ""
    while r < preview.window.row + preview.window.height
      marked = span(h, r, 44, 52) if h.frame.code_at(r, 42) == BAR
      r += 1
    end
    t.assert_equal(true, first[13].include?(marked), "The grep preview's bar stands on the hit's line")
    h.type("<C-u>")
    row = bar_row(h, 36)
    t.assert_equal([first[0], 4], [span(h, row, 5, 38).strip, row], "Ctrl-U in grep goes back to hit 0")

    # Scenario: The buffer and recent pickers page: 40 files opened, 27
    # list rows, the highlight 13 down for each Ctrl-D and the last on row
    # 30.
    pickers = ["<Space>fb", "<Space>fr"]
    p = 0
    while p < pickers.length
      keys = pickers[p].to_s
      p += 1
      files = disk(40, false)
      h = Carat::Doubles::EditorHarness.with_plugins(files, 36, 120, [Carat::Plugins::Finder::Plugin.new])
      n = 0
      while n < 40
        h.open(name(n))
        n += 1
      end
      h.type(keys)
      order = shown(h, 36)
      t.assert_equal(4, bar_row(h, 36), "#{keys} starts on row 4")
      h.type("<C-d>")
      t.assert_equal([order[13], 4], lit(h, 36), "#{keys} Ctrl-D moves 13, the highlight on row 4")
      h.type("<C-d>")
      t.assert_equal([order[26], 17], lit(h, 36), "#{keys} the second Ctrl-D stands on 26, row 17 at the last top")
      h.type("<C-d>")
      t.assert_equal(30, bar_row(h, 36), "#{keys} the third Ctrl-D stops on the last match, row 30")
      h.type("<C-u>")
      t.assert_equal([order[26], 30], lit(h, 36), "#{keys} Ctrl-U goes back to match 26 on row 30")
    end

    t.finish
  end
end

EditorFinderPageTest.main if __FILE__ == $0
