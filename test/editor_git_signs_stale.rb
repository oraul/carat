require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# An answer of git is applied to the buffer it was asked for only while
# that buffer is as it was asked: one edited or closed since is not drawn
# on, and the stalled-HEAD rule (no git after a run past the deadline until
# HEAD moves) holds for the tasks.
module EditorGitSignsStaleTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  BRANCH = "#{SAFE} symbolic-ref --short -q HEAD"
  COUNTS = "#{SAFE} rev-list --left-right --count HEAD...@{upstream}"
  TEXT_A = "#{SAFE} cat-file blob HEAD:./a.txt"

  # An editor in a trusted repository on branch main whose a.txt holds the
  # text, git installed and answering the branch and a.txt's text at HEAD,
  # started: the first idle ran and git answered.
  #: (String, String) -> Carat::Doubles::EditorHarness
  def self.repository(text, head_text)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", text)
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    files.put(".git/refs/heads/main", "1111111\n")
    files.put(".git/logs/HEAD", "one entry\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::GitSigns::Plugin.new])
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    h.processes.script(TEXT_A, head_text)
    h.open("a.txt")
    h.wait
    h
  end

  # The glyphs of the current buffer's signs on its first rows.
  #: (Carat::Doubles::EditorHarness, Integer) -> Array[String]
  def self.signs(h, rows)
    glyphs = [""]
    glyphs.clear
    rows.times { |row| glyphs << h.buffer.sign_at(row) }
    glyphs
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_signs_stale")

    # Scenario: The buffer changed since the ask
    # Scenario "A buffer edited since the ask": the save asks git, the first
    # line is edited before git answers, and the answer is dropped: the
    # signs keep what they were, not recomputed on text git never saw.
    h = repository("one\nTWO\nthree\n", "one\ntwo\nthree\n")
    t.assert_equal(["", "╏", ""], signs(h, 3), "before the save the changed line has its sign")
    h.type(":w<CR>")
    t.assert_equal(1, h.tasks.pending, "the save asks git and returns")
    h.buffer.set_lines(0, 1, ["ONE"])
    h.wait
    t.assert_equal(["", "╏", ""], signs(h, 3), "an answer for a buffer edited since it was asked is dropped")
    h.type(":w<CR>")
    h.wait
    t.assert_equal(["╏", "╏", ""], signs(h, 3), "the next ask, for the buffer as it is, is drawn")

    # Scenario "A buffer closed since the ask": the answer reaches no buffer
    # and the plugin stays enabled.
    h = repository("one\nTWO\n", "one\ntwo\n")
    h.type(":w<CR>")
    h.assembly.runner.call(h.state, "bd")
    h.wait
    t.assert_equal([true, false], [h.plugins.enabled?("git_signs"), h.buffer.signs?], "an answer for a buffer closed since it was asked is dropped and nothing is drawn")

    # Scenario "A timed-out run stalls HEAD": no git asks follow it until
    # HEAD moves.
    h = repository("one\n", "one\n")
    h.processes.time_out(BRANCH)
    h.type(":w<CR>")
    h.wait
    t.assert_equal([BRANCH, COUNTS, TEXT_A, BRANCH], h.processes.captured, "a run past the deadline is the last git asked")
    h.type(":w<CR>")
    h.wait
    h.type("<C-w>s")
    h.wait
    t.assert_equal(4, h.processes.captured.length, "no git is asked while HEAD stays where the stall was recorded")
    h.files.put(".git/logs/HEAD", "one entry\ntwo entries\n")
    h.processes.script(BRANCH, "main\n")
    h.type(":w<CR>")
    h.wait
    t.assert_equal(true, h.processes.captured.length > 4, "git is asked again after HEAD moves")

    t.finish
  end
end

EditorGitSignsStaleTest.main if __FILE__ == $0
