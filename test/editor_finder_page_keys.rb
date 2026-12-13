require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The paging keys are bound in the finder's prompt only: `:` keeps Ctrl-U as
# delete line, with the finder closed and, after the finder closed, again.
# `^d ^u page` joins the keys in the bottom border: with a preview in the
# preview's bottom border at the joint plus 2, dim as the list's keys, the
# list's keys on 3 to 37 and the tee on the joint; with no preview after the
# list's keys, 2 cells apart (47 cells from column 3, fitting from 64
# columns; narrower, the page keys drop first and the list's keys stay).
# Checked on the drawn cells at 80 by 24, 120 by 36, 160 by 48, and 200 by
# 50 over a project whose widest path is 92 cells, rows and columns 0-based.
# Scenario: The command line keeps Ctrl-U as delete line.
# Scenario: The page keys sit in the preview's bottom border.
# Scenario: The page keys follow the list's keys with no preview.
# Scenario: Narrow screens drop the page keys first.
# Scenario: Every picker shows the page keys, and a resize moves them.
module EditorFinderPageKeysTest
  ROOT = "/p"
  H = Carat::Domain::Highlight
  DIM = H::MESSAGE_DIM + H::FLOAT_LAYER
  KEYS = "⏎ open  ^s split  ^v vsplit  ^t tab"
  PAGE = "^d ^u page"
  TEE = 0x2534
  DASH = 0x2500

  #: (Integer) -> String
  def self.long_path(cells)
    "lib/zlong/" + ("d" * (cells - 13)) + ".rb"
  end

  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/alpha.rb", "a = 1\nneedle here\n")
    files.put("lib/beta.rb", "b = 2\nneedle there\n")
    files.put("docs/guide.md", "guide\n")
    files.put(long_path(92), "needle long\n")
    files
  end

  # A finder session at rows by cols with the keys typed.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.picker(rows, cols, keys)
    h = Carat::Doubles::EditorHarness.with_plugins(disk, rows, cols, [Carat::Plugins::Finder::Plugin.new])
    h.open("docs/guide.md")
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

  # The groups of the cells of a row from col from to col to, as the
  # distinct dim flag of each: true when every cell is dim.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> bool
  def self.dim?(h, row, from, to)
    c = from
    while c <= to
      return false if h.frame.hl_at(row, c) != DIM
      c += 1
    end
    true
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_finder_page_keys")

    # Scenario: The command line keeps Ctrl-U as delete line: with the
    # finder never opened, and after it opened and closed.
    h = picker(24, 80, ":abc<C-u>")
    t.assert_equal(":", h.row(23).strip, "On the command line Ctrl-U leaves the command line empty")
    h.type("<Esc>")
    h.type("<Space>ff<Esc>:abc<C-u>")
    t.assert_equal(":", h.row(23).strip, "After the finder closed Ctrl-U deletes the line again")

    # Scenario: The page keys sit in the preview's bottom border: the list's
    # keys on 3 to 37, the tee on the joint, the page keys from the joint
    # plus 2, dim, at 120, 160, and 200.
    sizes = [[36, 120, 40, 31], [48, 160, 72, 43], [50, 200, 98, 45]]
    k = 0
    while k < sizes.length
      rows = sizes[k][0]
      cols = sizes[k][1]
      joint = sizes[k][2]
      row = sizes[k][3]
      k += 1
      h = picker(rows, cols, "<Space>ff")
      t.assert_equal([KEYS, TEE, PAGE], [span(h, row, 3, 37), h.frame.code_at(row, joint), span(h, row, joint + 2, joint + 11)], "At #{cols} the list's keys, the tee on #{joint}, and the page keys from #{joint + 2}")
      t.assert_equal([DASH, true, true], [h.frame.code_at(row, joint - 1), dim?(h, row, joint + 2, joint + 11), dim?(h, row, 3, 37)], "At #{cols} the page keys are dim as the list's, a dash before the tee")
    end

    # Scenario: The page keys follow the list's keys with no preview: 47
    # cells from column 3 at 80 by 24, 2 cells after the list's keys.
    h = picker(24, 80, "<Space>ff")
    t.assert_equal([KEYS + "  " + PAGE, true], [span(h, 19, 3, 49), dim?(h, 19, 3, 49)], "At 80 the page keys follow the list's keys on 3 to 49")
    h = picker(30, 99, "<Space>ff")
    t.assert_equal(KEYS + "  " + PAGE, span(h, 25, 3, 49), "At 99, with no preview yet, the page keys follow the list's keys")

    # Scenario: Narrow screens drop the page keys first: fitting from 64
    # columns, under it the list's keys alone.
    h = picker(24, 64, "<Space>ff")
    t.assert_equal(KEYS + "  " + PAGE, span(h, 19, 3, 49), "At 64 the page keys still fit")
    h = picker(24, 63, "<Space>ff")
    t.assert_equal([KEYS, true], [span(h, 19, 3, 37), span(h, 19, 38, 62).include?("page") == false], "At 63 the page keys are dropped and the list's keys stay")

    # Scenario: Every picker shows the page keys, and a resize moves them:
    # the grep picker and the buffer picker at 120, the finder from 120 to
    # 80 and back.
    h = picker(36, 120, "<Space>fgneedle")
    t.assert_equal([KEYS, PAGE], [span(h, 31, 3, 37), span(h, 31, 42, 51)], "The grep picker has the list's keys and the page keys")
    h = picker(36, 120, "<Space>fb")
    t.assert_equal([KEYS, PAGE], [span(h, 31, 3, 37), span(h, 31, 42, 51)], "The buffer picker has the list's keys and the page keys")
    h = picker(36, 120, "<Space>fr")
    t.assert_equal([KEYS, PAGE], [span(h, 31, 3, 37), span(h, 31, 42, 51)], "The recent picker has the list's keys and the page keys")
    h = picker(36, 120, "<Space>ff")
    h.resize(24, 80)
    t.assert_equal(KEYS + "  " + PAGE, span(h, 19, 3, 49), "A resize to 80 moves the page keys into the list's border")
    h.resize(36, 120)
    t.assert_equal([KEYS, PAGE], [span(h, 31, 3, 37), span(h, 31, 42, 51)], "A resize back to 120 moves them into the preview's border")

    t.finish
  end
end

EditorFinderPageKeysTest.main if __FILE__ == $0
