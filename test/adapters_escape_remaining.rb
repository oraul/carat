require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A pending escape byte is waited for the time it has left, so a tick that a
# timer shortens does not push its flush past ESCAPE_TIMEOUT by a whole wait.
module AdaptersEscapeRemainingTest
  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_escape_remaining")

    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 10, cols: 40)
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.defaults)
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: config, processes: Carat::Doubles::FakeProcesses.new, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: runner, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [])
    assembly.screen_presenter.enter
    assembly.open("a.txt")
    assembly.render(10, 40)
    controller = assembly.controller
    state = assembly.state

    # A timer that comes due every 40 ms ends each tick before 50 ms.
    runner.spawn do
      while true
        runner.sleep(0.04)
      end
    end
    terminal.push("\e")
    controller.pump(state)
    fed = clock.now
    pumps = 0
    while controller.decoder.pending? && pumps < 20
      controller.pump(state)
      pumps += 1
    end
    t.assert_equal([false, true], [controller.decoder.pending?, clock.now - fed < 0.0501], "the byte is flushed when ESCAPE_TIMEOUT has passed since it was read, not a wait later")

    t.finish
  end
end

AdaptersEscapeRemainingTest.main if __FILE__ == $0
