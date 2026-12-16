require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git_signs plugin asks git for the branch, the counts, and the file's
# text as program tasks of the async port. Over the real fiber runner and
# a git the process double holds until the test releases it, keys are
# handled and frames drawn while git has not answered, and the answer is
# applied when it comes. Over the manual port the same asks wait for a
# tick instead of running inside the key that caused them.
module EditorGitSignsTasksTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  BRANCH = "#{SAFE} symbolic-ref --short -q HEAD"
  COUNTS = "#{SAFE} rev-list --left-right --count HEAD...@{upstream}"
  TEXT_A = "#{SAFE} cat-file blob HEAD:./a.txt"

  # The editor over the real runner with readers for the doubles.
  class Rig
    attr_reader :processes #: Carat::Doubles::FakeProcesses
    attr_reader :assembly #: Carat::Adapters::EditorAssembly
    attr_reader :frame #: Carat::Domain::Frame
    attr_reader :runner #: Carat::Drivers::FiberRunner

    #: (terminal: Carat::Doubles::FakeTerminal, processes: Carat::Doubles::FakeProcesses, assembly: Carat::Adapters::EditorAssembly, runner: Carat::Drivers::FiberRunner) -> void
    def initialize(terminal:, processes:, assembly:, runner:)
      @terminal = terminal
      @processes = processes
      @assembly = assembly
      @runner = runner
      @frame = assembly.render(24, 80)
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

    # One read with no key: an idle tick.
    #: () -> void
    def wait
      pump
    end

    # Idle ticks until git was asked count times, at most 20.
    #: (Integer) -> void
    def until_asked(count)
      i = 0
      while i < 20 && @processes.captured.length < count
        pump
        i += 1
      end
    end

    # Idle ticks until git was asked count times and no task is left but
    # the idle one, at most 60.
    #: (Integer) -> void
    def settle(count)
      i = 0
      while i < 60 && (@processes.captured.length < count || @runner.running.length > 1)
        pump
        i += 1
      end
    end

    #: () -> void
    def pump
      @assembly.controller.pump(@assembly.state)
      @frame = @assembly.render(24, 80)
    end

    # The plugin's segment, "" for none.
    #: () -> String
    def segment
      segments = @assembly.plugin_ui.segments
      segments.key?("git_signs") ? segments["git_signs"].to_s : ""
    end
  end

  # The plugin's segment of the manual editor, "" for none.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.segment(h)
    segments = h.assembly.plugin_ui.segments
    segments.key?("git_signs") ? segments["git_signs"].to_s : ""
  end

  # The repository files of a.txt on branch main.
  #: (Carat::Doubles::MemoryFiles) -> void
  def self.repository(files)
    files.move_to("/project")
    files.put("a.txt", "one\ntwo\n")
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    files.put(".git/refs/heads/main", "1111111\n")
    files.put(".git/logs/HEAD", "one entry\n")
  end

  # The editor over a.txt, a trusted /project that is a repository, git
  # installed and answering, the real runner on a manual clock.
  #: () -> Rig
  def self.rig
    files = Carat::Doubles::MemoryFiles.new
    repository(files)
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 24, cols: 80)
    processes = Carat::Doubles::FakeProcesses.new
    processes.install("git")
    processes.script(BRANCH, "main\n")
    processes.script(COUNTS, "1\t0\n")
    processes.script(TEXT_A, "one\ntwo\n")
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n"))
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: config, processes: processes, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: runner, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [Carat::Plugins::GitSigns::Plugin.new])
    r = Rig.new(terminal: terminal, processes: processes, assembly: assembly, runner: runner)
    assembly.screen_presenter.enter
    assembly.open("a.txt")
    r
  end

  # The editor over the manual port.
  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    repository(files)
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::GitSigns::Plugin.new])
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_signs_tasks")

    # Scenario "A slow git": git started at the first idle has not answered,
    # and keys are handled and frames drawn meanwhile.
    r = rig
    r.processes.hold(BRANCH)
    r.until_asked(1)
    r.wait
    t.assert_equal([[BRANCH], ""], [r.processes.captured, r.segment], "git is started at the first idle and has not answered")
    r.type("j")
    t.assert_equal([1, true, ""], [r.assembly.state.cursor.row, r.frame.text_rows[0].include?("one"), r.segment], "a key is handled and a frame drawn while git has not answered")
    r.type("k")
    t.assert_equal([0, ""], [r.assembly.state.cursor.row, r.segment], "and another, the segment still waiting")
    r.processes.release(BRANCH, "main\n")
    r.settle(3)
    t.assert_equal(["± main ↑1", [BRANCH, COUNTS, TEXT_A]], [r.segment, r.processes.captured], "the segment is applied when git answers, the counts and the text asked after it")
    t.assert_equal(true, r.frame.text_rows[23].include?("± main ↑1") || r.frame.text_rows[22].include?("± main ↑1"), "and the status bar shows it")

    # Over the manual port an ask waits for a tick: the key that causes it
    # asks and returns, and the answer comes at the next tick.
    h = editor
    h.open("a.txt")
    h.wait
    t.assert_equal(["± main", 0], [segment(h), h.tasks.pending], "the first idle asks git and the tick applies its answer")
    h.processes.script(BRANCH, "topic\n")
    h.type(":w<CR>")
    t.assert_equal(["± main", 1], [segment(h), h.tasks.pending], "a save asks git and returns, the old segment shown while the ask waits")
    h.wait
    t.assert_equal(["± topic", 0], [segment(h), h.tasks.pending], "the tick applies the answer")

    t.finish
  end
end

EditorGitSignsTasksTest.main if __FILE__ == $0
