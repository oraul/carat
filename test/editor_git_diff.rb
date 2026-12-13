require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A command (:GitDiff) and its key (<leader>gd) open the current file's
# diff against HEAD in a scratch buffer beside it, `git diff HEAD
# --no-color --no-ext-diff --no-textconv -- PATH` with the safety words and
# --literal-pathspecs, so a change staged and not yet committed is in it,
# its added and removed lines colored by the plugin's tokenizer. The tracked
# check (`git ls-files --error-unmatch -z -- PATH`), the filter drivers of
# the repository, and HEAD are asked first, each as a task of the async
# port; a modified buffer is told the diff is of the saved file, and a slow
# git leaves the keys handled and the frames drawn. Over the process
# double, with git answering what each test scripted.
module EditorGitDiffTest
  H = Carat::Domain::Highlight
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  ROOT = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  HEAD = "#{SAFE} -C /project --no-optional-locks rev-parse --verify --quiet HEAD"
  CUT = "(diff cut at the read cap)"
  MARK = "\x01diff against HEAD"
  TEXT = "diff --git a/a.txt b/a.txt\nindex 1111111..2222222 100644\n--- a/a.txt\n+++ b/a.txt\n@@ -1,2 +1,2 @@\n one\n-two\n+three\n"
  STAR = "diff --git a/*.rb b/*.rb\n--- a/*.rb\n+++ b/*.rb\n@@ -1 +1 @@\n-old star\n+new star\n"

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

  # The disk of the project: a.txt, and a file named *.rb beside a.rb and
  # b.rb.
  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    files.put("*.rb", "star\n")
    files.put("a.rb", "a\n")
    files.put("b.rb", "b\n")
    files
  end

  # A trusted editor over the path in a repository at /project, 120 columns
  # wide, git answering that a.txt and *.rb are tracked, no filter driver,
  # a commit, and the scripted diffs.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.editor(path)
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: disk, config: config, rows: 24, cols: 120, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(ROOT, "/project\n")
    h.processes.script(tracked("a.txt"), "a.txt\0")
    h.processes.script(tracked("*.rb"), "*.rb\0")
    h.processes.script(CONFIG, "")
    h.processes.script(HEAD, "0123456789abcdef\n")
    h.processes.script(diff("a.txt"), TEXT)
    h.processes.script(diff("*.rb"), STAR)
    h.open(path)
    h
  end

  # The lines of the diff's scratch buffer, [] when it is not listed.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.diff_lines(h)
    s = h.assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      return b.lines if b.title == "git diff"
      i += 1
    end
    [""].drop(1)
  end

  # The path of every window as the editor shows it, a scratch one blank.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.paths(h)
    out = [""]
    out.clear
    h.windows.each { |w| out << w[4].to_s }
    out
  end

  # The group the first cell of the screen row that holds the text is drawn
  # in, -1 when no row holds it.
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

  # The editor over the real runner with readers for the doubles.
  class Rig
    attr_reader :processes #: Carat::Doubles::FakeProcesses
    attr_reader :assembly #: Carat::Adapters::EditorAssembly
    attr_reader :frame #: Carat::Domain::Frame

    #: (terminal: Carat::Doubles::FakeTerminal, processes: Carat::Doubles::FakeProcesses, assembly: Carat::Adapters::EditorAssembly) -> void
    def initialize(terminal:, processes:, assembly:)
      @terminal = terminal
      @processes = processes
      @assembly = assembly
      @frame = assembly.render(24, 120)
    end

    # Types keys in Vim notation, one read per key.
    #: (String) -> void
    def type(notation)
      codes = Carat::Domain::KeyNotation.parse(notation, "").codes
      i = 0
      while i < codes.length
        @terminal.push(Carat::Adapters::KeyDecoder.encode(codes[i]))
        pump
        pump while @assembly.controller.decoder.pending?
        i += 1
      end
    end

    # Idle ticks until git was asked count times, at most 40.
    #: (Integer) -> void
    def until_asked(count)
      i = 0
      while i < 40 && @processes.captured.length < count
        pump
        i += 1
      end
    end

    # Idle ticks until the diff is in its buffer, at most 60.
    #: () -> void
    def settle
      i = 0
      while i < 60 && lines.empty?
        pump
        i += 1
      end
    end

    #: () -> void
    def pump
      @assembly.controller.pump(@assembly.state)
      @frame = @assembly.render(24, 120)
    end

    # The lines of the diff's buffer, [] when it is not listed.
    #: () -> Array[String]
    def lines
      s = @assembly.buffers
      i = 0
      while i < s.count
        b = s.buffer_at(i)
        return b.lines if b.title == "git diff"
        i += 1
      end
      [""].drop(1)
    end
  end

  # The editor over a.txt with the real runner on a manual clock, the diff
  # held.
  #: () -> Rig
  def self.rig
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 24, cols: 120)
    processes = Carat::Doubles::FakeProcesses.new
    processes.install("git")
    processes.script(ROOT, "/project\n")
    processes.script(tracked("a.txt"), "a.txt\0")
    processes.script(CONFIG, "")
    processes.script(HEAD, "0123456789abcdef\n")
    processes.hold(diff("a.txt"))
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n"))
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: disk, config: config, processes: processes, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: runner, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [Carat::Plugins::Git::Plugin.new])
    r = Rig.new(terminal: terminal, processes: processes, assembly: assembly)
    assembly.screen_presenter.enter
    assembly.open("a.txt")
    r
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_diff")

    # Scenario "A key opens the diff against HEAD beside the file".
    h = editor("a.txt")
    h.type(" gd")
    t.assert_equal([[], 1], [h.processes.captured, h.tasks.pending], "the key asks git as a task and returns: nothing ran yet")
    h.wait
    t.assert_equal([ROOT, tracked("a.txt"), CONFIG, HEAD, diff("a.txt")], h.processes.captured, "git ran the root, the tracked check, the filter check, HEAD, then the diff against HEAD, each with the safety words and -C ROOT, and no other command")
    t.assert_equal("GIT_NO_LAZY_FETCH=1 GIT_ALLOW_PROTOCOL=", h.processes.environments[4], "the diff runs with lazy fetching off and no transport allowed")
    t.assert_equal([MARK] + TEXT.split("\n"), diff_lines(h), "the scratch buffer holds the diff, so a change staged and not committed is in it")
    t.assert_equal(["a.txt", ""], paths(h), "the diff is in a scratch window beside the file's")

    # Scenario "The added and removed lines are colored by the tokenizer".
    t.assert_equal([H::COMMENT, H::COMMENT, H::FOLDED, H::REMOVED, H::ADDED], [group(h, "diff --git"), group(h, "+++ b/a.txt"), group(h, "@@ -1,2"), group(h, "-two"), group(h, "+three")], "the header is a comment, the hunk line folded, a removed line removed, an added line added")

    # Scenario "q closes the diff".
    h.type("q")
    t.assert_equal([["a.txt"], []], [paths(h), diff_lines(h)], "q in the diff closes its window and its buffer")

    # The command opens it too.
    h = editor("a.txt")
    h.type(":GitDiff<CR>")
    h.wait
    t.assert_equal([diff("a.txt"), [MARK] + TEXT.split("\n")], [h.processes.captured.last.to_s, diff_lines(h)], "the command :GitDiff runs the same diff and shows it")

    # Scenario "A modified buffer is told the diff is of the saved file".
    h = editor("a.txt")
    h.type("ix<Esc>")
    h.type(" gd")
    h.wait
    t.assert_equal([true, [MARK] + TEXT.split("\n")], [h.message.include?("saved file"), diff_lines(h)], "the note says the diff is of the saved file, and the diff of the saved file is shown")

    # Scenario "A file with no change against HEAD shows a note".
    h = editor("a.txt")
    h.processes.script(diff("a.txt"), "")
    h.type(" gd")
    h.wait
    t.assert_equal([true, [], ["a.txt"]], [h.message.include?("No changes against HEAD"), diff_lines(h), paths(h)], "an empty diff opens nothing and says there is no change")

    # Scenario "A diff past the read cap ends with a marker".
    h = editor("a.txt")
    h.processes.script(diff("a.txt"), "+x\n" * 22_000)
    h.type(" gd")
    h.wait
    shown = diff_lines(h)
    t.assert_equal([CUT, "+x"], [shown.last.to_s, shown[shown.length - 2].to_s], "a diff of the read cap or more ends at a whole line and a marker row")

    # Scenario "A file named *.rb is read literally".
    h = editor("*.rb")
    h.type(" gd")
    h.wait
    t.assert_equal([ROOT, tracked("*.rb"), CONFIG, HEAD, diff("*.rb")], h.processes.captured, "the tracked check and the diff of *.rb carry --literal-pathspecs and the name after --")
    t.assert_equal([MARK] + STAR.split("\n"), diff_lines(h), "only the diff of the file named *.rb is shown, not those of a.rb and b.rb")

    # Scenario "A slow git leaves keys handled while the diff waits".
    r = rig
    r.type(" gd")
    r.until_asked(5)
    t.assert_equal([[ROOT, tracked("a.txt"), CONFIG, HEAD, diff("a.txt")], []], [r.processes.captured, r.lines], "git was asked for the root, the check, the filters, HEAD, and the diff, which waits")
    r.type("j")
    t.assert_equal([1, true, []], [r.assembly.state.cursor.row, r.frame.text_rows[0].include?("one"), r.lines], "a key is handled and a frame drawn while git has not answered")
    r.processes.release(diff("a.txt"), TEXT)
    r.settle
    t.assert_equal([MARK] + TEXT.split("\n"), r.lines, "the diff is shown when git answers")

    t.finish
  end
end

EditorGitDiffTest.main if __FILE__ == $0
