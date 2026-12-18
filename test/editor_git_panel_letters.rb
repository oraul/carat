require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git panel's letters stand in one column at cols - 2 (docs/design.md
# section 1, Alignment: right-aligned in the last cells, one cell of
# padding), the last column, cols - 1, free: one letter a row, in the
# group the themes color it, A green, M cyan, D red, and ? dim, as the
# explorer's marks, the rows under their Staged and Changes headings. Checked at 80 by 24, 120 by 36, and 160 by 48, the
# panel at the sidebar width 24, 33, and 36. The cursor row's letter takes
# the row's bold label over the selection fill, so the colours are read on
# the other rows.
module EditorGitPanelLettersTest
  H = Carat::Domain::Highlight
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  CHANGES = "A  b.txt\0 M a.txt\0A  f.txt\0 D c.txt\0?? d.txt\0"

  # A trusted editor of the size over a.txt in a repository at /project with
  # the git plugin alone, the panel opened.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(CONFIG, "")
    h.processes.script(STATUS, CHANGES)
    h.open("a.txt")
    h.type(" gs")
    h.wait
    h
  end

  # The group ids, layers off, of the cells of row r at col c.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Integer
  def self.group(h, r, c)
    H.base(h.frame.hl_at(r, c))
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_panel_letters")

    # Scenario: One letter column at cols - 2, the last column free.
    sizes = [[24, 80], [36, 120], [48, 160]]
    sizes.each do |size|
      h = session(size[0], size[1])
      cols = size[1].to_i
      letters = [h.frame.code_at(3, cols - 2), h.frame.code_at(5, cols - 2), h.frame.code_at(6, cols - 2), h.frame.code_at(7, cols - 2)]
      t.assert_equal([65, 77, 68, 63], letters, "the letters A, M, D, and ? stand at col #{cols - 2} at #{cols}")
      free = [h.frame.code_at(3, cols - 1), h.frame.code_at(5, cols - 1), h.frame.code_at(6, cols - 1), h.frame.code_at(7, cols - 1)]
      t.assert_equal([32, 32, 32, 32], free, "the last column, #{cols - 1}, is free at #{cols}")
      t.assert_equal(32, h.frame.code_at(3, cols - 3), "a space stands before the letter column at #{cols}")
    end

    # Scenario: The letters are coloured.
    sizes.each do |size|
      h = session(size[0], size[1])
      cols = size[1].to_i
      want = [H.token_id("DevIconSh"), H.token_id("DevIconSymlink"), H.token_id("DevIconRb"), H.token_id("DevIconDefault")]
      got = [group(h, 3, cols - 2), group(h, 5, cols - 2), group(h, 6, cols - 2), group(h, 7, cols - 2)]
      t.assert_equal(want, got, "A is green, M cyan, D red, and ? dim at #{cols}, the cursor row's letter left to its bold label")
      t.assert_equal(true, group(h, 3, cols - 1) < H::SYNTAX_FIRST, "the free column takes no token at #{cols}")
    end

    t.finish
  end
end

EditorGitPanelLettersTest.main if __FILE__ == $0
