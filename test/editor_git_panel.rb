require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git plugin's panel over FakeProcesses: git is installed and its
# answers scripted per command. <leader>gs and :Git ask git for the
# repository root, then for the status from that root, as tasks of the
# async port, and list the changed files in a panel at the right, each row
# the path with its one letter in the second to last cell, under a
# Staged or a Changes heading.
module EditorGitPanelTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  SAFE_ENV = "GIT_NO_LAZY_FETCH=1 GIT_ALLOW_PROTOCOL="
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  WIDTH = 40
  CHANGES = " M a.txt\0A  b.txt\0?? d/x\0?? d/y\0R  n.txt\0o.txt\0UU c.txt\0"

  # A panel row: the path, then the one letter in the second to last cell.
  #: (String, String) -> String
  def self.row(name, letter)
    "#{name}#{" " * (WIDTH - name.length - 2)}#{letter} "
  end

  # The rows CHANGES lists.
  #: () -> Array[String]
  def self.listed
    ["Staged", row("b.txt", "A"), row("n.txt", "R"), "Changes", row("a.txt", "M"), row("d/x", "?"), row("d/y", "?"), row("c.txt", "U")]
  end

  # The defaults with the working directory trusted.
  #: () -> Carat::Domain::Config
  def self.trusted
    Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\nplugin.git.width 40\n")
  end

  # An editor over a.txt with the git plugin alone, under the config.
  #: (Carat::Domain::Config) -> Carat::Doubles::EditorHarness
  def self.editor_with(config)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Git::Plugin.new])
  end

  # A trusted editor in a repository at /project whose status is the text.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.repository(status)
    h = editor_with(trusted)
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, status)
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

  # Every window as [col, columns, name].
  #: (Carat::Doubles::EditorHarness) -> Array[Array[untyped]] # the rows read are mixed
  def self.shape(h)
    layout = h.state.tab.layout
    out = []
    layout.leaves.each do |id|
      w = layout.window_at(id)
      name = w.buffer.display_name
      out << [w.col, w.width, name.nil? ? "" : name]
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_panel")

    # Scenario "Git runs on the async port under the safety words": the
    # key asks and returns, git is run by the tick.
    h = repository(CHANGES)
    h.open("a.txt")
    h.type(" gs")
    t.assert_equal([[], 1, []], [h.processes.captured, h.tasks.pending, panel_lines(h)], "the key asks git as a task and returns: nothing ran, nothing listed")
    h.wait
    # Scenario "The panel lists the changed files with their letters".
    # Scenario "An untracked directory is listed as its files".
    # Scenario "A rename's second path is part of its entry".
    # Scenario "A conflicted entry is a change".
    t.assert_equal(listed, panel_lines(h), "the panel lists each changed file with its letter in the second to last cell: a rename once, an untracked directory as its files, a conflict as U")
    t.assert_equal([[0, 39, "a.txt"], [40, 40, "git"]], shape(h), "the panel is a window of 40 columns at the right, a separator column before it")
    # Scenario "Git runs with the safety words and the root".
    t.assert_equal([TOPLEVEL, CONFIG, STATUS], h.processes.captured, "git is asked for the root, the filter drivers of the configuration, then the status, with the safety words, -C ROOT, and --no-optional-locks")
    t.assert_equal([SAFE_ENV, SAFE_ENV, SAFE_ENV], h.processes.environments, "each with lazy fetching off and no transport allowed")

    h = repository(CHANGES)
    h.open("a.txt")
    h.type(":Git<CR>")
    h.wait
    t.assert_equal(listed, panel_lines(h), ":Git opens the same panel")

    # A clean tree.
    h = repository("")
    h.open("a.txt")
    h.type(" gs")
    h.wait
    t.assert_equal(["No changes"], panel_lines(h), "a clean tree lists a row saying so")

    # Scenario "A status past the read cap ends with a truncated marker".
    big = +""
    n = 0
    while big.bytesize < 70_000
      big << "?? f#{n}\0"
      n += 1
    end
    h = repository(big)
    h.open("a.txt")
    h.type(" gs")
    h.wait
    rows = panel_lines(h)
    whole = true
    i = 1
    while i < rows.length - 1
      whole = false unless rows[i].start_with?("f#{i - 1} ")
      i += 1
    end
    t.assert_equal([true, "Changes", "(list cut at the read cap)"], [whole && rows.length > 1000, rows[0], rows[rows.length - 1]], "a status past the cap lists whole entries only under Changes and ends with the truncated marker")

    # Scenario "A name holding an escape and U+202E shows safe".
    h = repository("?? a\e[31m‮b\0")
    h.open("a.txt")
    h.type(" gs")
    h.wait
    t.assert_equal(["Changes", row("a [31m b", "?")], panel_lines(h), "a name holding an escape and U+202E shows with spaces in their place")

    # q closes the panel, R lists again.
    h = repository(CHANGES)
    h.open("a.txt")
    h.type(" gs")
    h.wait
    h.processes.script(STATUS, " M z.txt\0")
    h.type("R")
    h.wait
    t.assert_equal(["Changes", row("z.txt", "M")], panel_lines(h), "R in the panel lists the status again")
    h.type("q")
    t.assert_equal([[0, 80, "a.txt"]], shape(h), "q closes the panel")

    # Scenario "Outside a trusted root no git runs".
    h = editor_with(Carat::Doubles::FixedConfig.defaults)
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.open("a.txt")
    h.type(" gs")
    h.wait
    t.assert_equal([[], [], true], [h.processes.captured, panel_lines(h), h.message.include?("trusted")], "outside a trusted root no git runs, nothing is listed, and the message names the trust")

    # Outside a repository, and a root outside the working directory.
    h = editor_with(trusted)
    h.processes.install("git")
    h.open("a.txt")
    h.type(" gs")
    h.wait
    t.assert_equal([[TOPLEVEL], [], true], [h.processes.captured, panel_lines(h), h.message.include?("Not a git repository")], "outside a repository the status is not asked and the message says so")
    h.processes.script(TOPLEVEL, "/elsewhere\n")
    h.type(" gs")
    h.wait
    t.assert_equal([[TOPLEVEL, TOPLEVEL], [], true], [h.processes.captured, panel_lines(h), h.message.include?("language.trusted_roots")], "a root outside every trusted root is refused by the host and no status runs")

    t.finish
  end
end

EditorGitPanelTest.main if __FILE__ == $0
