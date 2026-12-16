require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The diff and the blame refuse what git cannot show, with a message and no
# diff or blame run: a buffer with no file, a path outside the working
# directory, and a file git does not track run no git at all or only the
# tracked check; a repository with no commit has no diff to show; a file
# added and not committed has no blame, though its diff is shown; a filter
# driver of the repository's own configuration refuses both. Each row is
# run for the diff key and for the blame key, over the process double.
module EditorGitDiffRefusalsTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  ROOT = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  TRACKED = "#{SAFE} --literal-pathspecs -C /project --no-optional-locks ls-files --error-unmatch -z -- a.txt"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  HEAD = "#{SAFE} -C /project --no-optional-locks rev-parse --verify --quiet HEAD"
  HOLDS = "#{SAFE} -C /project --no-optional-locks cat-file -t HEAD:./a.txt"
  DIFF = "#{SAFE} --literal-pathspecs -C /project --no-optional-locks diff HEAD --no-color --no-ext-diff --no-textconv -- a.txt"
  BLAME = "#{SAFE} -C /project --no-optional-locks blame --porcelain --no-textconv -L 1,1 -- a.txt"
  LOCAL = "local\tfile:.git/config\tfilter.lfs.clean git-lfs clean -- %f\n"
  ADDED = "diff --git a/a.txt b/a.txt\nnew file mode 100644\n--- /dev/null\n+++ b/a.txt\n@@ -0,0 +1 @@\n+one\n"

  # What git answers each question of a row, "-" for the default answer of
  # a repository that tracks a.txt, has a commit, and holds the file there.
  class Rows
    attr_reader :tracked #: String
    attr_reader :filters #: String
    attr_reader :head #: String
    attr_reader :holds #: String

    #: (tracked: String, filters: String, head: String, holds: String) -> void
    def initialize(tracked:, filters:, head:, holds:)
      @tracked = tracked
      @filters = filters
      @head = head
      @holds = holds
    end
  end

  # Git's answers in a repository where nothing is wrong.
  #: () -> Rows
  def self.well
    Rows.new(tracked: "a.txt\0", filters: "", head: "0123456789abcdef\n", holds: "blob\n")
  end

  # A trusted editor over the path, none for "" (a buffer with no file),
  # git answering the rows.
  #: (String, Rows) -> Carat::Doubles::EditorHarness
  def self.editor(path, rows)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    files.put("/other/b.txt", "far\n")
    config = Carat::Doubles::FixedConfig.with_user("option.startscreen false\nlanguage.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 100, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(ROOT, "/project\n")
    h.processes.script(TRACKED, rows.tracked)
    h.processes.script(CONFIG, rows.filters)
    h.processes.script(HEAD, rows.head)
    h.processes.script(HOLDS, rows.holds)
    h.processes.script(DIFF, ADDED)
    h.processes.script(BLAME, "#{"1a2b3c4d5e6f708192a3b4c5d6e7f80910111213"} 1 1 1\nauthor Ann\nauthor-time 1764630000\nauthor-tz +0000\nsummary s\nfilename a.txt\n\tone\n")
    h.open(path)
    h
  end

  # The number of floats and of scratch windows the editor shows beside the
  # file: what a diff or a blame that ran would have opened.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.shown(h)
    h.state.tab.floats.count + h.window_count - 1
  end

  # One row run with a key: git's commands, whether the message holds the
  # phrase, and what was shown, as one array.
  #: (Carat::Doubles::EditorHarness, String, String) -> Array[untyped] # the rows read are mixed
  def self.run(h, keys, phrase)
    h.type(keys)
    h.wait
    [h.processes.captured, h.message.include?(phrase), shown(h)]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_diff_refusals")
    nothing = [""]
    nothing.clear

    # Scenario "A buffer with no file, and a path outside the tree, run no git".
    ["diff", "blame"].each do |kind|
      keys = kind == "diff" ? " gd" : " gb"
      t.assert_equal([nothing, true, 0], run(editor("", well), keys, "no file"), "a buffer with no file has no #{kind}: no git ran and the message says so")
      t.assert_equal([nothing, true, 0], run(editor("/other/b.txt", well), keys, "outside the working directory"), "a file outside the working directory has no #{kind}: no git ran and the message says so")
    end

    # Scenario "An untracked file runs only the tracked check".
    untracked = Rows.new(tracked: "", filters: "", head: "0123456789abcdef\n", holds: "blob\n")
    ["diff", "blame"].each do |kind|
      keys = kind == "diff" ? " gd" : " gb"
      t.assert_equal([[ROOT, TRACKED], true, 0], run(editor("a.txt", untracked), keys, "not tracked"), "an untracked file has no #{kind}: only the tracked check ran")
    end

    # Scenario "A repository with no commit runs no diff and no blame".
    fresh = Rows.new(tracked: "a.txt\0", filters: "", head: "", holds: "")
    ["diff", "blame"].each do |kind|
      keys = kind == "diff" ? " gd" : " gb"
      t.assert_equal([[ROOT, TRACKED, CONFIG, HEAD], true, 0], run(editor("a.txt", fresh), keys, "no commit"), "a repository with no commit has no #{kind}: the check, the filters, and HEAD ran, no more")
    end

    # Scenario "A file added and not committed has a diff and no blame".
    added = Rows.new(tracked: "a.txt\0", filters: "", head: "0123456789abcdef\n", holds: "")
    t.assert_equal([[ROOT, TRACKED, CONFIG, HEAD, HOLDS], true, 0], run(editor("a.txt", added), " gb", "not committed yet"), "a file added and not committed has no blame: HEAD was asked whether it holds the file, and no blame ran")
    h = editor("a.txt", added)
    h.type(" gd")
    h.wait
    t.assert_equal([[ROOT, TRACKED, CONFIG, HEAD, DIFF], 1], [h.processes.captured, shown(h)], "its diff against HEAD runs and is shown: the whole file as added")

    # Scenario "A filter driver of the repository refuses the diff and the blame".
    filtered = Rows.new(tracked: "a.txt\0", filters: LOCAL, head: "0123456789abcdef\n", holds: "blob\n")
    ["diff", "blame"].each do |kind|
      keys = kind == "diff" ? " gd" : " gb"
      t.assert_equal([[ROOT, TRACKED, CONFIG], true, 0], run(editor("a.txt", filtered), keys, "filter.lfs.clean"), "a filter driver of the repository's own file refuses the #{kind}: the message names the key and nothing ran after the check")
    end

    # Scenario "The user's own filter driver is not refused".
    own = Rows.new(tracked: "a.txt\0", filters: "global\tfile:/home/x/.gitconfig\tfilter.lfs.clean git-lfs clean -- %f\n", head: "0123456789abcdef\n", holds: "blob\n")
    t.assert_equal([[ROOT, TRACKED, CONFIG, HEAD, DIFF], false, 1], run(editor("a.txt", own), " gd", "refused"), "a filter driver of the global scope does not refuse the diff")

    t.finish
  end
end

EditorGitDiffRefusalsTest.main if __FILE__ == $0
