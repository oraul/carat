require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git panel opened from a subdirectory: the repository root git
# answers is above the working directory, and the host, not the plugin,
# checks that every -C directory of a git argv is under a root of
# language.trusted_roots. Under /project the panel lists the repository
# from /project/sub and stages a file of the sibling directory with the
# path relative to the root; with only /project/sub trusted the host
# refuses the status, and nothing runs for the root above it.
module EditorGitRootTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  ADD = "#{SAFE} --literal-pathspecs -C /project add -- other/b.txt"
  CHANGES = " M sub/x.txt\0 M other/b.txt\0"

  # An editor in /project/sub over x.txt, trusting the roots, git installed
  # and answering /project as the root.
  #: (String, String) -> Carat::Doubles::EditorHarness
  def self.subdirectory(roots, root)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/project/sub")
    files.put("x.txt", "in sub\n")
    files.put("/project/sub/x.txt", "in sub\n")
    files.put("/project/other/b.txt", "in other\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots #{roots}\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "#{root}\n")
    h.processes.script(STATUS, CHANGES)
    h.open("x.txt")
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
    t = Carat::Testing.new("editor_git_root")

    # Scenario "The panel opens from a subdirectory and stages a file of a sibling directory".
    h = subdirectory("/project", "/project")
    h.type(" gs")
    h.wait
    t.assert_equal([TOPLEVEL, CONFIG, STATUS], h.processes.captured, "from /project/sub the root is /project and the check and the status run from it, trusted by the host")
    t.assert_equal(3, panel_lines(h).length, "the panel lists the changes of the whole repository")
    h.type("js")
    h.wait
    t.assert_equal(ADD, h.processes.captured[4], "a file of the sibling directory is staged by its path relative to the root")
    h.type("<CR>")
    t.assert_equal("/project/other/b.txt", h.buffer.path.to_s, "Enter opens a file of the sibling directory, outside the working directory, by its absolute path")

    # Scenario "A root outside every trusted root is refused by the host".
    h = subdirectory("/project/sub", "/project")
    h.type(" gs")
    h.wait
    t.assert_equal([[TOPLEVEL], [], true], [h.processes.captured, panel_lines(h), h.message.include?("language.trusted_roots")], "with only /project/sub trusted the host refuses -C /project, so no status runs and the message names the roots")

    # A root that climbs out through dot segments is no trusted root either.
    h = subdirectory("/project/sub", "/project/sub/../other")
    h.type(" gs")
    h.wait
    t.assert_equal([[TOPLEVEL], []], [h.processes.captured, panel_lines(h)], "a root answered with a dot segment is read as the directory it names, outside the trusted root")

    t.finish
  end
end

EditorGitRootTest.main if __FILE__ == $0
