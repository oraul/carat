require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The left cut of a finder path counts the path's cells, not its
# characters (docs/design.md section 9): a path of wide characters that is
# wider than the list's P path cells is cut from the left though it has
# fewer than P characters, its tail takes at most P - 1 cells after the
# mark, so the painter never cuts the row on the right and the file name
# stays. Checked on the drawn cells at 120 by 36 (P 34, path text 5-38),
# columns 0-based.
# Scenario: A path of wide characters is cut by its cells.
# Scenario: A wide folder is cut at a slash that fits.
# Scenario: A path that fits by its cells shows whole.
module EditorFinderLeftCutWideTest
  ROOT = "/p"
  SPACE = 32
  TEN = "一二三四五六七八九十"
  TWENTY = TEN + "甲乙丙丁戊己庚辛壬癸"
  FOLDER = TEN + "甲乙丙丁戊"
  ACCENTED = "résumé_naïve_café.md"

  #: (String, String) -> Carat::Doubles::EditorHarness
  def self.picker(path, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put(path, "a\n")
    files.put("Makefile", "b\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 36, 120, [Carat::Plugins::Finder::Plugin.new])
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

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_finder_left_cut_wide")

    # Scenario: A path of wide characters is cut by its cells: 20 wide
    # characters and .md take 43 cells, 20 and 3 characters, so the row
    # reads the mark and the last 33 cells, 15 wide characters and .md,
    # on 5-38, and no mark stands at its end.
    h = picker(TWENTY + ".md", "<Space>ff.md")
    t.assert_equal(["…" + "六七八九十甲乙丙丁戊己庚辛壬癸.md", SPACE], [span(h, 4, 5, 38), h.frame.code_at(4, 39)], "a 43-cell path of 23 characters is cut from the left on 5-38")

    # Scenario: A wide folder is cut at a slash that fits: the folder takes
    # 30 cells, the path 36 cells and 21 characters, and the tail from its
    # slash fits.
    h = picker(FOLDER + "/ab.md", "<Space>ff.md")
    t.assert_equal(["…/ab.md", SPACE], [span(h, 4, 5, 11), h.frame.code_at(4, 12)], "a 36-cell path of 21 characters reads …/ab.md on 5-11")

    # Scenario: A path that fits by its cells shows whole: 23 cells on
    # 5-27, and a path of narrow accented letters of 20 cells on 5-24.
    h = picker(TEN + ".md", "<Space>ff.md")
    t.assert_equal([TEN + ".md", SPACE], [span(h, 4, 5, 27), h.frame.code_at(4, 28)], "a path of 23 cells shows whole on 5-27")
    h = picker(ACCENTED, "<Space>ff.md")
    t.assert_equal([ACCENTED, SPACE], [span(h, 4, 5, 24), h.frame.code_at(4, 25)], "an accented path of 20 cells shows whole on 5-24")

    t.finish
  end
end

EditorFinderLeftCutWideTest.main if __FILE__ == $0
