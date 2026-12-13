require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A finder path wider than the list's P path cells is cut from the left
# (docs/design.md section 9): a dim `…` on the first path cell, then the
# longest tail that starts at a "/" and fits in the P - 1 cells after it,
# else the last P - 1 cells of the path; a path that fits shows whole. The
# folder part stays dim, the name bright, and the matched letters shift with
# the cut, one in the hidden part showing no span. Checked on the drawn
# cells at 80 by 24 (P 71), 120 by 36 (P 34, path text 5-38), and 160 by 48
# (the list as wide as the widest path, 54 cells, so path text 5-58 and no
# cut), columns 0-based.
# Scenario: A path that fits shows whole.
# Scenario: A path is cut from the left at a slash when the tail fits.
# Scenario: A path with no slash tail that fits is cut at its last cells.
# Scenario: A wider list keeps a longer tail.
# Scenario: The matched letters shift with the cut.
# Scenario: The highlighted row and the other pickers take the cut.
# Scenario: A resize rebuilds the cut.
# Scenario: A list without a preview shows every path whole.
module EditorFinderLeftCutTest
  H = Carat::Domain::Highlight
  ROOT = "/p"
  SPACE = 32
  SHORT = "carat/plugins/finder/matcher.rb"
  DEEP = "carat/plugins/deeply_nested_fixtures/finder/matcher.rb"
  LONG = "docs/a_file_name_that_runs_well_past_the_list_end.md"

  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put(SHORT, "a\n")
    files.put(DEEP, "b\n")
    files.put(LONG, "c\n")
    files.put("Makefile", "d\n")
    files
  end

  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.picker(rows, cols, keys)
    h = Carat::Doubles::EditorHarness.with_plugins(disk, rows, cols, [Carat::Plugins::Finder::Plugin.new])
    h.open("Makefile")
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

  # The group, without its layer, of the cell.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Integer
  def self.group(h, row, col)
    H.base(h.frame.hl_at(row, col))
  end

  # The letter of a group: d dim, n bright, m matched, l the highlighted
  # row's label, s its matched letters, o any other.
  #: (Integer) -> String
  def self.letter(g)
    return "d" if g == H::POPUP_MENU_EXTRA
    return "n" if g == H::POPUP_MENU
    return "m" if g == H::POPUP_MENU_MATCH
    return "l" if g == H::POPUP_MENU_LABEL_SELECTED
    return "s" if g == H::POPUP_MENU_MATCH_SELECTED
    "o"
  end

  # The groups of the cells from col from to col to, one string of letters.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> String
  def self.groups(h, row, from, to)
    out = +""
    c = from
    while c <= to
      g = group(h, row, c)
      out << letter(g)
      c += 1
    end
    out
  end

  # The tail of path after its first cut characters, behind the mark.
  #: (String, Integer) -> String
  def self.tail(path, from)
    "…" + path[from, path.length - from].to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_finder_left_cut")

    # Scenario: A path that fits shows whole: 31 cells on 5-35 at 120 with
    # no mark, and Makefile on 5-12.
    h = picker(36, 120, "<Space>ffmatcher")
    t.assert_equal([SHORT, SPACE], [span(h, 4, 5, 35), h.frame.code_at(4, 36)], "a path of 31 cells shows whole on 5-35 at 120")
    h = picker(36, 120, "<Space>ffMakefile")
    t.assert_equal("Makefile", span(h, 4, 5, 12), "Makefile shows whole on 5-12 at 120")

    # Scenario: A path is cut from the left at a slash when the tail fits:
    # the 54-cell path reads …/finder/matcher.rb on 5-23, the mark and the
    # folder dim, the name bright.
    h = picker(36, 120, "<Space>ffmatcher")
    t.assert_equal([tail(DEEP, 36), SPACE], [span(h, 5, 5, 23), h.frame.code_at(5, 24)], "the 54-cell path reads …/finder/matcher.rb on 5-23 at 120")
    t.assert_equal("ddddddddd" + "mmmmmmm" + "nnn", groups(h, 5, 5, 23), "the mark and the folder are dim, the match marked and the rest of the name bright")

    # Scenario: A path with no slash tail that fits is cut at its last
    # cells: the 52-cell path reads … and its last 33 cells on 5-38, the
    # name ending on 38.
    h = picker(36, 120, "<Space>ffa_file")
    t.assert_equal([tail(LONG, 52 - 33), SPACE], [span(h, 4, 5, 38), h.frame.code_at(4, 39)], "the 52-cell path reads … and its last 33 cells on 5-38 at 120")

    # Scenario: A wider list keeps a longer tail: at 160 the list is as
    # wide as the widest path, 54 cells, so the 54-cell path shows whole
    # on 5-58 with matcher on 49-55, and the 52-cell path whole on 5-56.
    h = picker(48, 160, "<Space>ffmatcher")
    t.assert_equal([DEEP, SPACE], [span(h, 5, 5, 58), h.frame.code_at(5, 59)], "the 54-cell path shows whole on 5-58 at 160")
    t.assert_equal("mmmmmmm", groups(h, 5, 49, 55), "matcher is marked on 49-55 at 160")
    h = picker(48, 160, "<Space>ffa_file")
    t.assert_equal(LONG, span(h, 4, 5, 56), "the 52-cell path shows whole on 5-56 at 160")

    # Scenario: The matched letters shift with the cut: matcher is marked
    # on 14-20 at 120, and a term in the hidden part shows no span.
    # Scenario: A match in the hidden part shows no span: deeply matcher
    # at 120 marks no cell of the hidden part and matcher on 14-20.
    h = picker(36, 120, "<Space>ffmatcher")
    t.assert_equal("mmmmmmm", groups(h, 5, 14, 20), "matcher is marked on 14-20 at 120")
    h = picker(36, 120, "<Space>ffdeeply matcher")
    t.assert_equal([tail(DEEP, 36), "lllllllll", "sssssss"], [span(h, 4, 5, 23), groups(h, 4, 5, 13), groups(h, 4, 14, 20)], "a term in the hidden part shows no span and the rest shifts with the cut")

    # Scenario: The highlighted row and the other pickers take the cut:
    # the highlighted row has the bar on 3 and the same cut; the buffer
    # picker shows the deep path cut as well.
    h = picker(36, 120, "<Space>ffdeeply")
    t.assert_equal([0x258E, tail(DEEP, 36)], [h.frame.code_at(4, 3), span(h, 4, 5, 23)], "the highlighted row takes the same cut")
    files = disk
    h = Carat::Doubles::EditorHarness.with_plugins(files, 36, 120, [Carat::Plugins::Finder::Plugin.new])
    h.open(DEEP)
    h.type("<Space>fb")
    t.assert_equal(tail(DEEP, 36), span(h, 4, 5, 23), "the buffer picker takes the cut")

    # Scenario: A resize rebuilds the cut: 120 to 160 shows the path whole.
    h = picker(36, 120, "<Space>ffmatcher")
    h.resize(48, 160)
    t.assert_equal(DEEP, span(h, 5, 5, 58), "a resize rebuilds the cut rows for the new width")

    # Scenario: A list without a preview shows every path whole: at 80 by
    # 24 the 54-cell path is on 5-58.
    h = picker(24, 80, "<Space>ffmatcher")
    t.assert_equal(DEEP, span(h, 5, 5, 58), "at 80 by 24 the 54-cell path shows whole on 5-58")

    t.finish
  end
end

EditorFinderLeftCutTest.main if __FILE__ == $0
