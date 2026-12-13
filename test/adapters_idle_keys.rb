require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module AdaptersIdleKeysTest
  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_idle_keys")

    # Over the real runner: the idle task takes one slice at the idle read and
    # parks; a key that comes is handled in the next pump, after the task's
    # next pass and with no wait, and the task is dropped for the key.
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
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
    controller.pump(state)
    idle = controller.idle
    t.assert_equal([false, 1, 1], [idle.nil?, idle.nil? ? 0 : idle.steps, runner.running.length], "an idle read starts the idle task, which parks after its first slice")
    terminal.push("j")
    before = clock.now
    controller.pump(state)
    t.assert_equal([[1, 0], 2, 0.0, true], [state.cursor.to_a, idle.nil? ? 0 : idle.steps, clock.now - before, controller.idle.nil?], "a key is handled at the task's next pass with no wait, and drops the task")
    controller.pump(state)
    fresh = controller.idle
    t.assert_equal([false, 1], [fresh.nil?, fresh.nil? ? 0 : fresh.steps], "the next idle read starts the idle work again from its first slice")

    # Over pipes: a task submitted while a key waits starts only after it was
    # read, and a task already started goes on at its next pass.
    keys, sender = IO.pipe
    pace = Carat::Doubles::ManualClock.new
    pipe_runner = Carat::Drivers::FiberRunner.new(clock: pace)
    pipe_runner.listen(keys)
    log = []
    sender.write("x")
    pipe_runner.spawn do
      log << "started"
      pipe_runner.pass
      log << "resumed"
    end
    pipe_runner.tick(0.0)
    t.assert_equal([], log, "a task submitted while a key waits does not start")
    keys.read_nonblock(1)
    pipe_runner.tick(0.0)
    t.assert_equal(["started"], log, "it starts once the key was read")
    sender.write("y")
    pipe_runner.tick(0.0)
    t.assert_equal(["started", "resumed"], log, "a started task goes on at its next pass while a key waits")
    keys.close
    sender.close

    t.finish
  end
end

AdaptersIdleKeysTest.main if __FILE__ == $0
