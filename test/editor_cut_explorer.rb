require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The explorer's cut has one shape (docs/design.md section 9, truncation):
# a name too long for its row, with a git mark after it or none, ends in the
# dim mark right after its last kept character, the blanks the cut leaves
# at the end trimmed first, and a mark stands in the last cell of its row
# after a blank. Checked at 80 by 24, 120 by 36, and 160 by 48, the tree at
# the sidebar width 24, 33, and 36, with the ascii icons: a row is a blank,
# the icon, a blank, and the name.
#
# Scenario: A name cut on a blank keeps no blank before the mark.
# Scenario: A name cut at a blank keeps no blank before the mark.
# Scenario: A long name with no git mark is cut.
# Scenario: A name cut inside a word keeps its shape.
module EditorCutExplorerTest
  H = Carat::Domain::Highlight
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} -C /project --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"

  # An editor of the size on a.md in a repository at /project with the
  # explorer alone, the tree opened; the file names of the two entries
  # after a.md are given, the second one modified.
  #: (Integer, Integer, String, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, plain, marked)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.md", "alpha\n")
    files.put(plain, "p\n")
    files.put(marked, "q\n")
    files.put(".git/HEAD", "ref\n")
    config = Carat::Doubles::FixedConfig.with_user("option.icons ascii\nlanguage.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [Carat::Plugins::Explorer::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(CONFIG, "")
    h.processes.script(STATUS, " M #{marked}\0")
    h.open("a.md")
    h.type(" ek")
    h.wait
    h
  end

  # The line of the tree's buffer that has the letter at its fourth
  # character, the first of a name.
  #: (Carat::Doubles::EditorHarness, String) -> String
  def self.line_of(h, letter)
    s = h.assembly.buffers
    found = ""
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      if b.title == "explorer"
        b.lines.each do |line|
          found = line.to_s if line.to_s[3, 1] == letter
        end
      end
      i += 1
    end
    found
  end

  # The tree row, on the screen, of the line that has the letter first in
  # its name: the lines start on the screen's row 1 in the order a.md, the
  # plain name, and the marked name.
  #: (String) -> Integer
  def self.row_of(letter)
    letter == "p" ? 2 : 3
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_cut_explorer")
    sizes = [[24, 80, 24], [36, 120, 33], [48, 160, 36]]

    sizes.each do |size|
      w = size[2]
      cols = size[1].to_i

      # The kept cells of a row with no mark are w - 1, a blank, the icon,
      # and a blank among them; with a mark w - 3. Each name has a blank as
      # the last kept character.
      h = session(size[0], cols, "p" * (w - 5) + " " + "z" * 10, "q" * (w - 7) + " " + "z" * 10)

      # Scenario: A long name with no git mark is cut, on a blank.
      t.assert_equal(" . " + "p" * (w - 5) + "…", line_of(h, "p"), "a name with no mark cut on a blank ends in the mark right after its last letter at #{cols}")
      t.assert_equal(H.token_id("Comment"), H.base(h.frame.hl_at(row_of("p"), w - 2)), "the mark of a name with no git mark is dim at #{cols}")

      # Scenario: A name cut on a blank keeps no blank before the mark. The
      # mark is the last cell's, a blank before it.
      t.assert_equal(" . " + "q" * (w - 7) + "…" + "  M", line_of(h, "q"), "a name with a git mark cut on a blank ends in the mark and no blank before it at #{cols}")
      t.assert_equal(H.token_id("Comment"), H.base(h.frame.hl_at(row_of("q"), w - 4)), "the mark of a name with a git mark is dim at #{cols}")

      # Scenario: A name cut inside a word keeps its shape.
      h = session(size[0], cols, "p" * (w + 10), "q" * (w + 10))
      t.assert_equal(" . " + "p" * (w - 4) + "…", line_of(h, "p"), "a name with no mark cut inside a word ends in the mark on the last cell at #{cols}")
      t.assert_equal(" . " + "q" * (w - 6) + "…" + " M", line_of(h, "q"), "a name with a git mark cut inside a word keeps one blank before the mark at #{cols}")
    end
    t.finish
  end
end

EditorCutExplorerTest.main if __FILE__ == $0
