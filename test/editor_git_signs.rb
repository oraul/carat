require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git_signs plugin over FakeProcesses: git is installed and its
# answers scripted per command, made to time out, or left out so it
# cannot start. The working directory, /project, is a trusted root unless
# a test says not; a repository is a .git directory in it with HEAD on
# refs/heads/main, which the plugin reads to skip git on a focus.
module EditorGitSignsTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  # Every command's environment: lazy fetching off and, an empty list,
  # no transport allowed whatever the git version.
  SAFE_ENV = "GIT_NO_LAZY_FETCH=1 GIT_ALLOW_PROTOCOL="
  BRANCH = "#{SAFE} symbolic-ref --short -q HEAD"
  COUNTS = "#{SAFE} rev-list --left-right --count HEAD...@{upstream}"
  TEXT_A = "#{SAFE} cat-file blob HEAD:./a.txt"
  TEXT_B = "#{SAFE} cat-file blob HEAD:./b.txt"
  TEXT_C = "#{SAFE} cat-file blob HEAD:./c.txt"

  # The plugin's segment, "" for none.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.segment(h)
    segments = h.assembly.plugin_ui.segments
    segments.key?("git_signs") ? segments["git_signs"].to_s : ""
  end

  # The defaults with the working directory trusted.
  #: () -> Carat::Domain::Config
  def self.trusted
    Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
  end

  # An editor over a.txt with the plugin registered, under a trusted root.
  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    editor_with(trusted)
  end

  # An editor over a.txt with the plugin registered and the configuration.
  #: (Carat::Domain::Config) -> Carat::Doubles::EditorHarness
  def self.editor_with(config)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    files.put("b.txt", "two\n")
    Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::GitSigns::Plugin.new])
  end

  # An editor in a repository on branch main whose a.txt holds the text,
  # git installed and answering the branch and a.txt's text at HEAD.
  #: (String, String) -> Carat::Doubles::EditorHarness
  def self.repository(text, head_text)
    h = editor
    h.files.put("a.txt", text)
    h.files.put(".git/HEAD", "ref: refs/heads/main\n")
    h.files.put(".git/refs/heads/main", "1111111\n")
    h.files.put(".git/logs/HEAD", "one entry\n")
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    h.processes.script(TEXT_A, head_text)
    h
  end

  # Opens the file as bin/carat does, which draws the first frame, then
  # lets the editor go idle once: git_signs declares no action, ex
  # command, or filetype, so the first idle after the first frame is
  # what activates it.
  #: (Carat::Doubles::EditorHarness, String) -> void
  def self.start(h, path)
    h.open(path)
    h.wait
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
    t = Carat::Testing.new("editor_git_signs")

    # Scenario "The branch and both counts show".
    # Scenario "Under a trusted root the branch and counts show".
    h = editor
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    h.processes.script(COUNTS, "1\t2\n")
    start(h, "a.txt")
    t.assert_equal("± main ↑1 ↓2", segment(h), "the branch and both counts show as the plugin's segment")
    t.assert_equal(true, h.status_row.include?(" ± main ↑1 ↓2 "), "and the status bar shows it")
    t.assert_equal([BRANCH, COUNTS, TEXT_A], h.processes.captured, "git is asked for the branch, then the counts, then the file's text at HEAD")

    # Scenario "The segment under ascii icons".
    h.assembly.state.options.icons = "ascii"
    h.type(":w<CR>")
    h.wait
    t.assert_equal("g main ^1 v2", segment(h), "the segment under ascii icons is all ASCII")
    t.assert_equal(true, segment(h).bytes.all? { |byte| byte < 128 }, "every character of it")

    # Scenario "The segment follows a branch change on save".
    h.processes.script(BRANCH, "topic\n")
    h.processes.script(COUNTS, "0\t0\n")
    h.type(":w<CR>")
    h.wait
    t.assert_equal("g topic", segment(h), "the segment follows a branch change on save, no zero count shown")

    # Scenario "The segment follows a branch change on focus".
    h = editor
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    start(h, "a.txt")
    h.type("<C-w>s")
    h.wait
    t.assert_equal("± main", segment(h), "a split keeps the branch")
    h.processes.script(BRANCH, "topic\n")
    h.type("<C-w>w")
    h.wait
    t.assert_equal("± topic", segment(h), "the segment follows a branch change on focus")

    # Scenario "Git runs only after the first frame" (it replaces "The
    # segment shows on activation", which ran before any buffer opened).
    h = editor
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    h.open("a.txt")
    t.assert_equal([false, "", []], [h.plugins.active?("git_signs"), segment(h), h.processes.captured], "git runs only after the first frame: the first frame is drawn with no git run and git_signs not active")
    h.wait
    t.assert_equal([true, "± main", [BRANCH, COUNTS, TEXT_A]], [h.plugins.active?("git_signs"), segment(h), h.processes.captured], "the first idle after it activates git_signs, which reads the current buffer and shows the segment")
    h.wait
    t.assert_equal([BRANCH, COUNTS, TEXT_A], h.processes.captured, "a later idle activates nothing again")

    # Scenario "A branch without an upstream shows alone".
    h = editor
    h.processes.install("git")
    h.processes.script(BRANCH, "topic\n")
    start(h, "a.txt")
    t.assert_equal("± topic", segment(h), "a branch without an upstream shows alone")

    # Scenario "Control characters in the branch are dropped".
    h = editor
    h.processes.install("git")
    h.processes.script(BRANCH, "ma\e[31min\tx\nsecond\n")
    start(h, "a.txt")
    t.assert_equal("± ma[31minx", segment(h), "control characters in the branch are dropped, the first line only")
    h.processes.script(BRANCH, "#{"b" * 80}\n")
    start(h, "b.txt")
    t.assert_equal(62, segment(h).length, "the name is cut to 60 characters")

    # Scenario "A count that is not digits reads as zero".
    h = editor
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    h.processes.script(COUNTS, "x\t2\n")
    start(h, "a.txt")
    t.assert_equal("± main ↓2", segment(h), "a count that is not digits reads as zero")

    # Scenario "Outside a repository nothing shows".
    h = editor
    h.processes.install("git")
    start(h, "a.txt")
    t.assert_equal(["", [BRANCH]], [segment(h), h.processes.captured], "outside a repository nothing shows and the counts are not asked")
    t.assert_equal(false, h.message.include?("git"), "and no message names git")

    # Scenario "Without git nothing shows".
    h = editor
    start(h, "a.txt")
    t.assert_equal(["", [], true], [segment(h), h.processes.captured, h.assembly.plugins.enabled?("git_signs")], "without git nothing shows and the plugin stays enabled")
    t.assert_equal(false, h.message.include?("git"), "and no error reaches the message row")

    # Scenario "Outside a trusted root no git runs".
    h = editor_with(Carat::Doubles::FixedConfig.defaults)
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    h.processes.script(COUNTS, "1\t2\n")
    start(h, "a.txt")
    h.type(":w<CR>")
    h.wait
    t.assert_equal(["", []], [segment(h), h.processes.captured], "outside a trusted root no git runs and no segment shows, with no trusted_roots line")
    t.assert_equal(false, h.message.include?("git") || h.message.include?("trusted"), "and no message names git or the trust")
    h = editor_with(Carat::Doubles::FixedConfig.with_user("language.trusted_roots /elsewhere ~/src\n"))
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    start(h, "a.txt")
    t.assert_equal(["", []], [segment(h), h.processes.captured], "outside a trusted root no git runs, with roots that do not cover the directory")

    # Scenario "A promisor remote with a command runs nothing".
    # The canned partial clone: its promisor remote is an ext:: command
    # and the upstream commit is missing, so git answers no counts unless
    # it fetched, and it fetches, running the command, only when lazy
    # fetching is on and ext:: allowed. The double answers the branch and,
    # for the counts as the plugin sends them, nothing; were the command
    # sent without the refusals the canned "fetched" counts would show.
    # An empty GIT_ALLOW_PROTOCOL allows no transport, so a git older
    # than 2.44, which ignores GIT_NO_LAZY_FETCH, still fetches nothing.
    h = editor
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    h.processes.script("git rev-list --left-right --count HEAD...@{upstream}", "7\t7\n")
    start(h, "a.txt")
    t.assert_equal("± main", segment(h), "a promisor remote with a command runs nothing: the segment shows the branch alone")
    t.assert_equal([BRANCH, COUNTS, TEXT_A], h.processes.captured, "each command refuses the ext:: transport and the fsmonitor hook on its command line")
    t.assert_equal([SAFE_ENV, SAFE_ENV, SAFE_ENV], h.processes.environments, "and runs with lazy fetching off and no transport allowed, so a git ignoring GIT_NO_LAZY_FETCH fetches nothing either")

    # Scenario "Each sign kind shows on its lines".
    h = repository("one\nTWO\nthree\nnew\nfour\n", "one\ntwo\nthree\nfour\nfive\n")
    start(h, "a.txt")
    t.assert_equal(["", "╏", "", "▎", "▁"], signs(h, 5), "each sign kind shows on its lines: changed, added, and deleted on the line above")
    # Scenario "Git signs are green and cyan" (color-themes): each kind in its group.
    hl = Carat::Domain::Highlight
    t.assert_equal([hl::SIGN_COLUMN, hl::CHANGED, hl::SIGN_COLUMN, hl::ADDED, hl::REMOVED], [h.buffer.sign_group_at(0), h.buffer.sign_group_at(1), h.buffer.sign_group_at(2), h.buffer.sign_group_at(3), h.buffer.sign_group_at(4)], "Git signs are green and cyan: changed in Changed, added in Added, deleted in Removed")
    t.assert_equal(true, h.row(1).include?("╏"), "and the gutter draws them")

    # Scenario "The text capture refuses ext:: and fsmonitor".
    t.assert_equal([BRANCH, COUNTS, TEXT_A], h.processes.captured, "the text capture refuses ext:: and fsmonitor: the branch, the counts, then cat-file blob HEAD:./a.txt")
    t.assert_equal([SAFE_ENV, SAFE_ENV, SAFE_ENV], h.processes.environments, "each with lazy fetching off and no transport allowed")

    # Scenario "A focus with HEAD and the file unchanged runs no git".
    h.type("<C-w>s")
    h.wait
    h.type("<C-w>w")
    h.wait
    t.assert_equal([3, ["", "╏", "", "▎", "▁"]], [h.processes.captured.length, signs(h, 5)], "a focus with HEAD and the file unchanged runs no git and the signs stay")
    h.type(":w<CR>")
    h.wait
    t.assert_equal([BRANCH, COUNTS], h.processes.captured.drop(3), "a save asks for the branch and counts, not the text it holds")

    # Scenario "The signs follow an unsaved edit on focus".
    h.type("3Goadded<Esc>")
    h.type("<C-w>w")
    h.wait
    t.assert_equal(["", "╏", "", "▎", "▎", "▁"], signs(h, 6), "the signs follow an unsaved edit on focus: the added line has the added sign")
    t.assert_equal(5, h.processes.captured.length, "with no git run")

    # Scenario "A focus after HEAD moved asks git again".
    h.files.put(".git/refs/heads/main", "2222222\n")
    h.type("<C-w>w")
    h.wait
    t.assert_equal([BRANCH, COUNTS, TEXT_A], h.processes.captured.drop(5), "a focus after HEAD moved asks git for the branch, the counts, and the text again")

    # Scenario "A renamed buffer asks git for its new path".
    h = repository("one\nTWO\n", "one\ntwo\n")
    h.processes.script(TEXT_C, "one\nTWO\n")
    start(h, "a.txt")
    t.assert_equal(["", "╏"], signs(h, 2), "before the rename a.txt differs from its text at HEAD")
    renamed = h.assembly.plugins.rename_path.call("/project", "a.txt", "c.txt")
    t.assert_equal([true, "c.txt"], [renamed.ok, h.buffer.path.to_s], "the open buffer follows the rename")
    h.type("<C-w>s")
    h.wait
    t.assert_equal([BRANCH, COUNTS, TEXT_C], h.processes.captured.drop(3), "a renamed buffer asks git for its new path on focus, .git unchanged")
    t.assert_equal(["", ""], signs(h, 2), "and the signs compare with the new path's text at HEAD")
    h.type(":w<CR>")
    h.wait
    t.assert_equal([BRANCH, COUNTS], h.processes.captured.drop(6), "a save after it holds the new path's text")

    # A HEAD naming a ref outside refs/ gives no key: a focus asks git.
    h = repository("one\n", "one\n")
    h.files.put(".git/HEAD", "ref: refs/../../secret\n")
    h.files.put("secret", "1111111\n")
    start(h, "a.txt")
    h.type("<C-w>s")
    h.wait
    t.assert_equal([BRANCH, COUNTS, TEXT_A, BRANCH, COUNTS, TEXT_A], h.processes.captured, "a HEAD naming a ref outside refs/ is not followed, so a focus asks git")

    # Scenario "Lines removed at the top mark the first line".
    h = repository("one\ntwo\n", "zero\none\ntwo\n")
    start(h, "a.txt")
    t.assert_equal(["▔", ""], signs(h, 2), "lines removed at the top mark the first line")
    t.assert_equal(Carat::Domain::Highlight::REMOVED, h.buffer.sign_group_at(0), "and the top sign is drawn in Removed, as the deleted sign is")

    # Scenario "A file git does not hold shows no sign".
    h = repository("one\ntwo\n", "")
    start(h, "a.txt")
    t.assert_equal([false, 3], [h.buffer.signs?, h.processes.captured.length], "a file git does not hold shows no sign")
    h = repository("one\n", "one\n#{"x" * 70_000}\n")
    start(h, "a.txt")
    t.assert_equal(false, h.buffer.signs?, "a text at HEAD a capture may have cut shows no sign")

    # Scenario "A timed-out capture stalls no later event".
    h = editor
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    h.processes.script(TEXT_A, "zero\n")
    start(h, "a.txt")
    h.processes.time_out(BRANCH)
    h.type(":w<CR>")
    h.wait
    h.type("<C-w>s")
    h.wait
    h.type("<C-w>w")
    h.wait
    start(h, "b.txt")
    t.assert_equal([BRANCH, COUNTS, TEXT_A, BRANCH], h.processes.captured, "a timed-out capture stalls no later event: no git runs after the one that timed out")
    t.assert_equal(["± main", false], [segment(h), h.message.include?("git")], "and the segment stays, nothing said")
    h = repository("one\n", "one\n")
    h.processes.time_out(TEXT_A)
    start(h, "a.txt")
    h.type(":w<CR>")
    h.wait
    t.assert_equal([BRANCH, COUNTS, TEXT_A], h.processes.captured, "a timed-out text capture stalls the save after it too")

    # Scenario "git runs again after HEAD moves".
    h.files.put(".git/logs/HEAD", "one entry\ntwo entries\n")
    start(h, "b.txt")
    t.assert_equal([BRANCH, COUNTS, TEXT_B], h.processes.captured.drop(3), "git runs again after HEAD moves")

    t.finish
  end
end

EditorGitSignsTest.main if __FILE__ == $0
