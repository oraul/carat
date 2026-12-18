require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git panel's cut has one shape (docs/design.md section 9, truncation):
# a path too long for its row is cut from the left, a dim mark and then the
# last characters of the path, with no blank between them, and the letter
# column keeps its cell. Checked at 80 by 24, 120 by 36, and 160 by 48, the
# panel at the sidebar width 24, 33, and 36: a path whose cut leaves a
# blank at the start of its tail, and one that is cut inside a word.
#
# Scenario: A long path is cut from the left.
# Scenario: A path cut at a blank keeps no blank after the mark.
module EditorCutGitTest
  H = Carat::Domain::Highlight
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"

  # A trusted editor of the size over a.txt in a repository at /project with
  # the git plugin alone, the panel opened over the status.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, status)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\noption.icons unicode\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(CONFIG, "")
    h.processes.script(STATUS, status)
    h.open("a.txt")
    h.type(" gs")
    h.wait
    h
  end

  # The lines of the panel's buffer, [] when it is not listed.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.panel_lines(h)
    s = h.assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      return b.lines if b.title == "git"
      i += 1
    end
    [""].drop(1)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_cut_git")
    sizes = [[24, 80, 24], [36, 120, 33], [48, 160, 36]]

    sizes.each do |size|
      w = size[2]
      cols = size[1].to_i
      # The room of a path: the row less the blank and the letter; a cut
      # path is the mark and the last room - 1 characters.
      room = w - 3
      cut = "d" * 12 + " " + "e" * (room - 2)
      word = "f" * (w + 10)
      h = session(size[0], cols, " M a.txt\0 D #{cut}\0 D #{word}\0")
      lines = panel_lines(h)
      at = cols - w

      # Scenario: A path cut at a blank keeps no blank after the mark. The
      # tail of the room - 1 characters starts with the blank.
      t.assert_equal("…" + "e" * (room - 2) + "  D ", lines[2], "a path cut at a blank is the mark and the letters after it at #{cols}")
      t.assert_equal(H::COMMENT, H.base(h.frame.hl_at(3, at)), "the mark of a cut path is dim at #{cols}")

      # Scenario: A long path is cut from the left.
      t.assert_equal("…" + "f" * (room - 1) + " D ", lines[3], "a path cut inside a word is the mark and its last characters at #{cols}")
      t.assert_equal([H::COMMENT, 68], [H.base(h.frame.hl_at(4, at)), h.frame.code_at(4, cols - 2)], "the mark is dim and the letter keeps its cell at #{cols}")
      t.assert_equal(true, H.base(h.frame.hl_at(4, at + 1)) != H::COMMENT, "the path's letters are not dim at #{cols}")
    end
    t.finish
  end
end

EditorCutGitTest.main if __FILE__ == $0
