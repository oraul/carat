require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The diff and the blame run in the repository git finds, which may lie
# above the working directory, and a trusted working directory says nothing
# of the repository above it. So the plugin asks the root alone first
# (`rev-parse --show-toplevel`), refuses with a message and no other git
# unless the answer is exactly one absolute line, and runs every later
# command with -C that root and the path relative to it, which the host
# holds to `language.trusted_roots`: a root outside every trusted root runs
# nothing more. Over the process double, for the diff and the blame.
module EditorGitViewRootTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  ROOT = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  TEXT = "diff --git a/sub/x.txt b/sub/x.txt\n--- a/sub/x.txt\n+++ b/sub/x.txt\n@@ -1 +1 @@\n-one\n+uno\n"
  BLAME = "1a2b3c4d5e6f708192a3b4c5d6e7f80910111213 2 2 1\nauthor Ann\nauthor-time 1764630000\nauthor-tz +0000\nsummary s\nfilename sub/x.txt\n\ttwo\n"

  # The commands one chain runs from the root, for the path.
  #: (String, String) -> Array[String]
  def self.chain(root, path)
    [
      "#{SAFE} --literal-pathspecs -C #{root} --no-optional-locks ls-files --error-unmatch -z -- #{path}",
      "#{SAFE} -C #{root} --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$",
      "#{SAFE} -C #{root} --no-optional-locks rev-parse --verify --quiet HEAD"
    ]
  end

  # The diff and the blame of the path from the root.
  #: (String, String, String) -> String
  def self.last(kind, root, path)
    if kind == "diff"
      "#{SAFE} --literal-pathspecs -C #{root} --no-optional-locks diff HEAD --no-color --no-ext-diff --no-textconv -- #{path}"
    else
      "#{SAFE} -C #{root} --no-optional-locks blame --porcelain --no-textconv -L 2,2 -- #{path}"
    end
  end

  # A trusted editor over /project/sub/x.txt, the working directory
  # /project/sub, git answering the root and what the chain asks from
  # /project, the path sub/x.txt.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.editor(root)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/project/sub")
    files.put("/project/sub/x.txt", "one\ntwo\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 100, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(ROOT, root)
    from = chain("/project", "sub/x.txt")
    h.processes.script(from[0].to_s, "sub/x.txt\0")
    h.processes.script(from[1].to_s, "")
    h.processes.script(from[2].to_s, "0123456789abcdef\n")
    h.processes.script("#{SAFE} -C /project --no-optional-locks cat-file -t HEAD:./sub/x.txt", "blob\n")
    h.processes.script(last("diff", "/project", "sub/x.txt"), TEXT)
    h.processes.script(last("blame", "/project", "sub/x.txt"), BLAME)
    h.open("x.txt")
    h
  end

  # How many floats and scratch windows beside the file are open: what a
  # diff or a blame that ran would have opened.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.shown(h)
    h.state.tab.floats.count + h.window_count - 1
  end

  # The commands the key runs, whether the message names the repository
  # root, and what is shown.
  #: (String, String) -> Array[untyped] # the rows read are mixed
  def self.run(root, keys)
    h = editor(root)
    h.type(keys)
    h.wait
    [h.processes.captured, h.message.include?("repository root"), shown(h)]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_view_root")
    nothing = [""]
    nothing.clear

    # Scenario "A diff and a blame run from the repository root".
    h = editor("/project\n")
    h.type(" gd")
    h.wait
    t.assert_equal([[ROOT] + chain("/project", "sub/x.txt") + [last("diff", "/project", "sub/x.txt")], 1], [h.processes.captured, shown(h)], "the root is asked alone first, then every command is -C the root with the path relative to it, from a working directory below it")
    h = editor("/project\n")
    h.type("j gb")
    h.wait
    held = "#{SAFE} -C /project --no-optional-locks cat-file -t HEAD:./sub/x.txt"
    t.assert_equal([[ROOT] + chain("/project", "sub/x.txt") + [held, last("blame", "/project", "sub/x.txt")], 1], [h.processes.captured, shown(h)], "the blame runs from the root the same way")

    # Scenario "A root outside every trusted root runs no diff and no blame".
    ["diff", "blame"].each do |kind|
      keys = kind == "diff" ? " gd" : " gb"
      t.assert_equal([[ROOT], false, 0], run("/work\n", keys), "a root outside the trusted roots runs only the question for the root: no #{kind}")
    end

    # Scenario "A root that is not one absolute line runs no diff and no blame".
    ["", "/project\n/other\n", "project\n", "/pro\nject\n"].each do |answer|
      t.assert_equal([[ROOT], true, 0], run(answer, " gd"), "the root answer #{answer.inspect} runs no other git and the message names the repository root")
      t.assert_equal([[ROOT], true, 0], run(answer, " gb"), "the root answer #{answer.inspect} runs no blame either")
    end

    t.finish
  end
end

EditorGitViewRootTest.main if __FILE__ == $0
