require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Enter on a row of the git panel opens that file in the editing window,
# its path joined to the repository root, a renamed file by its new path;
# a path git gives that leaves the repository, a file the work tree no
# longer holds, and a row that is no file open nothing and say why.
module EditorGitPanelOpenTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  CHANGES = " M a.txt\0A  src/e.txt\0R  n.txt\0o.txt\0 D gone.txt\0?? ../evil\0"

  # An editor over open_path in a trusted repository at /project, the panel
  # open on CHANGES: under Staged src/e.txt and n.txt (renamed from o.txt),
  # under Changes a.txt, gone.txt (deleted), and ../evil, in rows 1, 2, 4, 5,
  # and 6, the cursor on the first entry, row 1.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.panel(open_path)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    files.put("b.txt", "bee\n")
    files.put("src/e.txt", "deep\n")
    files.put("n.txt", "new\n")
    files.put("o.txt", "old\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, CHANGES)
    h.open(open_path) unless open_path.empty?
    h.type(" gs")
    h.wait
    h
  end

  # The path of every window as the editor shows it, the panel's blank.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.paths(h)
    out = [""]
    out.clear
    h.windows.each { |w| out << w[4].to_s }
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_panel_open")

    # Scenario "Enter opens the file".
    h = panel("b.txt")
    h.type("jjj<CR>")
    t.assert_equal(["a.txt", ""], paths(h), "Enter on the row of a.txt opens a.txt in the editing window")

    # Scenario "Enter on a path in a subdirectory opens the file joined to the root".
    h = panel("b.txt")
    h.type("<CR>")
    t.assert_equal(["src/e.txt", ""], paths(h), "Enter on src/e.txt opens the file at the root joined to its path")
    t.assert_equal(["deep"], h.lines, "and its text is the file's")

    h = panel("b.txt")
    h.type("j<CR>")
    t.assert_equal(["n.txt", ""], paths(h), "Enter on a renamed file opens its new path, not the original")

    # With no file open, the panel's file opens as a tab.
    h = panel("")
    h.type("<CR>")
    t.assert_equal([1, "src/e.txt"], [h.tab_count, h.buffer.path.to_s], "with no file window Enter opens the file as a buffer tab of the one tab page")

    # Rows that open nothing.
    h = panel("b.txt")
    h.type("jjjj<CR>")
    t.assert_equal([["b.txt", ""], true], [paths(h), h.message.include?("No such file")], "Enter on a file the work tree no longer holds opens nothing and says so")
    h = panel("b.txt")
    h.type("jjjjj<CR>")
    t.assert_equal([["b.txt", ""], true], [paths(h), h.message.include?("outside the repository")], "Enter on a path that leaves the repository opens nothing")

    t.finish
  end
end

EditorGitPanelOpenTest.main if __FILE__ == $0
