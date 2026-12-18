require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git panel over the real fiber runner and a git the process double
# holds until the test releases it, as a slow git: keys are handled and
# frames drawn while the status has not answered, a later ask drops the
# answer of the earlier one, and the list is applied when git answers.
module EditorGitPanelSlowTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"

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

    # Idle ticks until git was asked count times, at most 40.
    #: (Integer) -> void
    def until_asked(count)
      i = 0
      while i < 40 && @processes.captured.length < count
        pump
        i += 1
      end
    end

    # Idle ticks until the list is on the panel, at most 60.
    #: () -> void
    def settle
      i = 0
      while i < 60 && panel_lines.empty?
        pump
        i += 1
      end
    end

    #: () -> void
    def pump
      @assembly.controller.pump(@assembly.state)
      @frame = @assembly.render(24, 80)
    end

    # The lines of the panel's buffer, [] when it is not listed.
    #: () -> Array[String]
    def panel_lines
      s = @assembly.buffers
      i = 0
      while i < s.count
        b = s.buffer_at(i)
        return b.lines if b.title == "git"
        i += 1
      end
      [""].drop(1)
    end
  end

  # The editor over a.txt, a trusted /project, git installed and answering
  # the root, the status held, the real runner on a manual clock.
  #: () -> Rig
  def self.rig
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/project")
    files.put("a.txt", "one\ntwo\n")
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 24, cols: 80)
    processes = Carat::Doubles::FakeProcesses.new
    processes.install("git")
    processes.script(TOPLEVEL, "/project\n")
    processes.hold(STATUS)
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n"))
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: config, processes: processes, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: runner, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [Carat::Plugins::Git::Plugin.new])
    r = Rig.new(terminal: terminal, processes: processes, assembly: assembly, runner: runner)
    assembly.screen_presenter.enter
    assembly.open("a.txt")
    r
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_panel_slow")

    # Scenario "A slow git leaves keys handled": the status has not answered.
    r = rig
    r.type(" gs")
    r.until_asked(3)
    t.assert_equal([[TOPLEVEL, CONFIG, STATUS], []], [r.processes.captured, r.panel_lines], "git was asked for the root, the filter drivers, and the status, and the list waits")
    r.type("j")
    t.assert_equal([1, true, []], [r.assembly.state.cursor.row, r.frame.text_rows[0].include?("one"), r.panel_lines], "a key is handled and a frame drawn while git has not answered")
    r.type("k")
    t.assert_equal([0, []], [r.assembly.state.cursor.row, r.panel_lines], "and another, the list still waiting")
    r.processes.release(STATUS, " M a.txt\0")
    r.settle
    t.assert_equal(2, r.panel_lines.length, "the list is applied when git answers")
    t.assert_equal(true, r.panel_lines[0] == "Changes" && r.panel_lines[1].start_with?("a.txt") && r.panel_lines[1].end_with?("M "), "its row is the changed file with its letters")

    t.finish
  end
end

EditorGitPanelSlowTest.main if __FILE__ == $0
