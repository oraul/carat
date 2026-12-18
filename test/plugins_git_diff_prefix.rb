require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/plugins/git/plugin"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The plus or minus of an added or removed line of the git diff buffer
# stays in the column the diff text starts in, the same column as the
# `diff --git` line and the space of a context line, at 24 bits, at 16
# colors, and under NO_COLOR: the prefix is the one cue of a diff row that
# is not a color. The guard of an invariant that already held when the
# diff drew its lines in Added and Removed (task 6.1), so it passes at once.
module PluginsGitDiffPrefixTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  ROOT = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  HEAD = "#{SAFE} -C /project --no-optional-locks rev-parse --verify --quiet HEAD"
  TEXT = "diff --git a/a.txt b/a.txt\nindex 1111111..2222222 100644\n--- a/a.txt\n+++ b/a.txt\n@@ -1,3 +1,3 @@\n one\n-two\n+three\n--dash\n++plus\n four\n"

  # The tracked check of the path.
  #: (String) -> String
  def self.tracked(path)
    "#{SAFE} --literal-pathspecs -C /project --no-optional-locks ls-files --error-unmatch -z -- #{path}"
  end

  # The diff of the path against HEAD.
  #: (String) -> String
  def self.diff(path)
    "#{SAFE} --literal-pathspecs -C /project --no-optional-locks diff HEAD --no-color --no-ext-diff --no-textconv -- #{path}"
  end

  # A trusted editor over a.txt whose terminal has the colors and the
  # NO_COLOR answer given, git answering the scripted diff, the diff open.
  #: (Integer, bool) -> Carat::Doubles::EditorHarness
  def self.editor(colors, no_color)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 120, plugins: [Carat::Plugins::Git::Plugin.new])
    h.terminal.colors = colors
    h.terminal.no_color = no_color
    h.processes.install("git")
    h.processes.script(ROOT, "/project\n")
    h.processes.script(tracked("a.txt"), "a.txt\0")
    h.processes.script(CONFIG, "")
    h.processes.script(HEAD, "0123456789abcdef\n")
    h.processes.script(diff("a.txt"), TEXT)
    h.open("a.txt")
    h.type(" gd")
    h.wait
    h
  end

  # The first character of the diff text on the screen row that holds the
  # text, "" when no row holds it, the text starting at the column of the
  # row that holds `diff --git`.
  #: (Array[String], Integer, String) -> String
  def self.first(rows, column, text)
    r = 0
    while r < rows.length
      return rows[r][column, 1].to_s if rows[r][column, text.length] == text
      r += 1
    end
    ""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_git_diff_prefix")
    modes = [["24 bits", 16_777_216, false], ["16 colors", 16, false], ["NO_COLOR", 256, true]]
    modes.each do |mode|
      h = editor(mode[1].to_i, mode[2])
      rows = h.screen
      column = 0
      r = 0
      while r < rows.length
        c = rows[r].index("diff --git")
        column = c.to_i unless c.nil?
        break unless c.nil?
        r += 1
      end
      t.assert_equal(["+", "-", "-", "+", " ", " "], [first(rows, column, "+three"), first(rows, column, "-two"), first(rows, column, "--dash"), first(rows, column, "++plus"), first(rows, column, " one"), first(rows, column, " four")], "an added and a removed line, a removed -- line, an added ++ line, and the context lines keep their prefix in the text's first column: #{mode[0]}")
    end
    t.finish
  end
end

PluginsGitDiffPrefixTest.main if __FILE__ == $0
