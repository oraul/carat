require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A lone escape byte waits ESCAPE_TIMEOUT for the rest of a key sequence.
# The tick that stands in for the wait ends early when a task is ready or a
# timer is due, and a read with no wait after it must not take that for the
# timeout: the byte is flushed only once the time has passed.
module AdaptersEscapeWaitTest
  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_escape_wait")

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

    # A task that is always ready ends every tick at once, with no time passing.
    busy = runner.spawn do
      while true
        runner.pass
      end
    end
    terminal.push("\e")
    controller.pump(state)
    t.assert_equal(true, controller.decoder.pending?, "an escape byte is read and waits for the rest of a sequence")
    before = clock.now
    controller.pump(state)
    t.assert_equal([true, 0.0], [controller.decoder.pending?, clock.now - before], "a tick ended early by a ready task does not flush it")
    terminal.push("[A")
    controller.pump(state)
    t.assert_equal(false, controller.decoder.pending?, "the rest of the sequence arrives and is decoded with it")

    # Once the time has passed, with nothing ready, the byte is the Escape key.
    runner.cancel(busy)
    terminal.push("\e")
    controller.pump(state)
    t.assert_equal(true, controller.decoder.pending?, "a second escape byte waits")
    controller.pump(state)
    t.assert_equal(false, controller.decoder.pending?, "it is flushed when ESCAPE_TIMEOUT has passed")

    t.finish
  end
end

AdaptersEscapeWaitTest.main if __FILE__ == $0
