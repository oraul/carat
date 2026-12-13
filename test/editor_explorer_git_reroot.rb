require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The explorer's marks belong to the root they were read for. When the
# root changes to a directory whose git state cannot be asked, as one the
# host refuses because it is outside every root of language.trusted_roots,
# or whose root git does not name, the marks of the earlier root are
# dropped, so no row of the new tree shows a letter or a dot read for the
# old one.
module EditorExplorerGitRerootTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} -C /project --no-optional-locks rev-parse --show-toplevel"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  CHANGES = " M b.rb\0A  c.txt\0?? d.txt\0"

  # An editor with the explorer alone over a project of a few files, a.md
  # open, git installed, and /project trusted or not.
  #: (bool) -> Carat::Doubles::EditorHarness
  def self.editor(trusted)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.md", "alpha\n")
    files.put("b.rb", "puts 1\n")
    files.put("c.txt", "c\n")
    files.put("d.txt", "d\n")
    files.put("docs/guide.md", "guide\n")
    config = Carat::Doubles::FixedConfig.with_user("option.icons ascii\nplugin.explorer.width 30\n#{trusted ? "language.trusted_roots /project\n" : ""}")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Explorer::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, CHANGES)
    h.open("a.md")
    h
  end

  # The lines of the tree's buffer, [] when it is not listed.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.tree_lines(h)
    s = h.assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      return b.lines if b.title == "explorer"
      i += 1
    end
    [""].drop(1)
  end

  # How many rows of the tree carry a mark in the last cell, 30 columns
  # being the width of a row with one.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.marks(h)
    count = 0
    tree_lines(h).each { |line| count += 1 if line.length == 30 }
    count
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_explorer_git_reroot")

    # Scenario "A refused status after a reroot leaves no old mark".
    h = editor(true)
    h.type(" e")
    h.wait
    t.assert_equal(3, marks(h), "the tree shows a mark for each of the three changed files before the reroot")
    before = h.processes.captured.length
    h.type("-")
    h.wait
    t.assert_equal([0, before], [marks(h), h.processes.captured.length], "the root moved up to a directory outside every trusted root, the host refused its git, nothing ran, and no row keeps a mark")

    # The same through a text that is not a repository root.
    h = editor(true)
    h.type(" e")
    h.wait
    t.assert_equal(3, marks(h), "the marks show before the new root")
    h.processes.script("#{SAFE} -C /project/docs --no-optional-locks rev-parse --show-toplevel", "")
    h.type("ggC")
    h.wait
    t.assert_equal(0, marks(h), "a new root that is no repository shows no mark either")

    t.finish
  end
end

EditorExplorerGitRerootTest.main if __FILE__ == $0
