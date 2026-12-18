require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git plugin tokenizes the panel's buffer and the diff's, both of the
# filetype git, and the first line decides which one a buffer is. A file
# name is the repository's to choose, so a panel row, whatever its name,
# must never take a diff color: the diff buffer opens with a marker row
# that starts with a control character, which the panel's safe text can
# never hold, and only that marker makes a buffer a diff.
module EditorGitDiffMarkerTest
  H = Carat::Domain::Highlight
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  FILTERS = "config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  CONFIG = "#{SAFE} -C /project --no-optional-locks #{FILTERS}"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  HEAD = "#{SAFE} -C /project --no-optional-locks rev-parse --verify --quiet HEAD"
  TRACKED = "#{SAFE} --literal-pathspecs -C /project --no-optional-locks ls-files --error-unmatch -z -- a.txt"
  DIFF = "#{SAFE} --literal-pathspecs -C /project --no-optional-locks diff HEAD --no-color --no-ext-diff --no-textconv -- a.txt"
  TEXT = "diff --git a/a.txt b/a.txt\n--- a/a.txt\n+++ b/a.txt\n@@ -1,2 +1,2 @@\n one\n-two\n+three\n"
  NAMES = ["diff --git x", "-x", "+x", "@@x"]
  DIFF_COLORS = [H::COMMENT, H::FUNCTION, H::STRING, H::EXCEPTION]

  # A trusted editor over a.txt in a repository at /project.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.editor(status)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 120, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, status)
    h.processes.script(CONFIG, "")
    h.processes.script(HEAD, "0123456789abcdef\n")
    h.processes.script(TRACKED, "a.txt\0")
    h.processes.script(DIFF, TEXT)
    h.open("a.txt")
    h
  end

  # The group of the first cell of the screen row that holds the text, -1
  # when no row holds it.
  #: (Carat::Doubles::EditorHarness, String) -> Integer
  def self.group(h, text)
    rows = h.screen
    r = 0
    while r < rows.length
      c = rows[r].index(text)
      return H.base(h.frame.hl_at(r, c.to_i)) unless c.nil?
      r += 1
    end
    -1
  end

  # The first line of the buffer with that title, "" when none is listed.
  #: (Carat::Doubles::EditorHarness, String) -> String
  def self.first_row(h, title)
    s = h.assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      return b.lines[0].to_s if b.title == title
      i += 1
    end
    ""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_diff_marker")

    # Scenario "A file name cannot make the panel take diff colors".
    h = editor(" M diff --git x\0 M -x\0 M +x\0 M @@x\0")
    h.type(" gs")
    h.wait
    colors = []
    NAMES.each { |name| colors << group(h, name) }
    t.assert_equal([true, [false, false, false, false]], [colors.all? { |g| g >= 0 }, colors.map { |g| DIFF_COLORS.include?(g) }], "no panel row is drawn in a diff color, whatever its file is named")

    # The diff still opens with its marker row and is colored.
    h = editor("")
    h.type(" gd")
    h.wait
    first = first_row(h, "git diff")
    t.assert_equal([true, true], [first.start_with?("\x01"), first.length > 1], "the diff's first row is a marker row that starts with a control character")
    t.assert_equal([H::COMMENT, H::FOLDED, H::REMOVED, H::ADDED], [group(h, "diff --git"), group(h, "@@ -1,2"), group(h, "-two"), group(h, "+three")], "the header, the hunk, a removed and an added line keep their colors under the marker")

    t.finish
  end
end

EditorGitDiffMarkerTest.main if __FILE__ == $0
