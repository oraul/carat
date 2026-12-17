require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DriversMainLoopTest
  # A task that logs when it runs and when its result is applied.
  class Marker < Carat::Domain::AsyncTask
    # @rbs @log: Array[String]

    #: (Array[String]) -> void
    def initialize(log)
      @log = log
    end

    #: () -> String
    def run
      @log << "ran"
      "done"
    end

    #: (String) -> void
    def apply(result)
      @log << "applied #{result}"
    end
  end

  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    h = Carat::Doubles::EditorHarness.default(files, 10, 40)
    h.open("a.txt")
    h
  end

  #: (Carat::Doubles::EditorHarness, Carat::Doubles::ManualSignals) -> Carat::Drivers::MainLoop
  def self.loop_over(h, signals)
    Carat::Drivers::MainLoop.new(assembly: h.assembly, terminal: h.terminal, signals: signals)
  end

  # The task as the port takes it, typed as the base class: a subclass
  # handed whole to submit meets the other kinds of task and widens the
  # parameter of every submit (docs/spinel-notes.md).
  #: (Carat::Domain::AsyncTask) -> Carat::Domain::AsyncTask
  def self.as_task(job)
    job
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_main_loop")

    # Without a signal the loop draws once and pumps until the poll limit.
    h = editor
    signals = Carat::Doubles::ManualSignals.new
    signals.terminate_after(4)
    writes = h.terminal.writes.length
    loop_over(h, signals).run
    t.assert_equal([1, 4, 0, false], [h.terminal.writes.length - writes, signals.polls, signals.acknowledged, h.quit?], "the loop draws the first frame and ends at the terminate signal")

    # A resize tripped while the loop runs is acknowledged and redrawn.
    h = editor
    signals = Carat::Doubles::ManualSignals.new
    signals.resize_after(2)
    signals.terminate_after(4)
    writes = h.terminal.writes.length
    loop_over(h, signals).run
    t.assert_equal([2, 1], [h.terminal.writes.length - writes, signals.acknowledged], "the resize draws a second frame")
    t.assert_true(h.terminal.last_write.start_with?("\e[?2026h\e[?25l"), "the redraw is a frame")

    # A terminate before the loop starts ends it without drawing.
    h = editor
    signals = Carat::Doubles::ManualSignals.new
    signals.terminate
    writes = h.terminal.writes.length
    loop_over(h, signals).run
    t.assert_equal([0, 1], [h.terminal.writes.length - writes, signals.polls], "a terminated loop draws nothing")

    # :q typed through the terminal ends the loop through the state.
    h = editor
    signals = Carat::Doubles::ManualSignals.new
    signals.terminate_after(100)
    codes = Carat::Domain::KeyNotation.parse(":q<CR>", "").codes
    i = 0
    while i < codes.length
      h.terminal.push(Carat::Adapters::KeyDecoder.encode(codes[i]))
      i += 1
    end
    loop_over(h, signals).run
    t.assert_equal([true, true], [h.quit?, signals.polls < 100], ":q ends the loop before the poll limit")

    # The driver: its handlers set the flags the port reports.
    real = Carat::Drivers::Signals.new
    t.assert_equal([false, false], [real.terminated?, real.resized?], "no signal at first")
    real.install
    Process.kill("WINCH", Process.pid)
    i = 0
    while i < 2000 && !real.resized?
      sleep 0.001
      i += 1
    end
    t.assert_equal(true, real.resized?, "WINCH sets the resize flag")
    real.acknowledge_resize
    t.assert_equal(false, real.resized?, "acknowledging clears it")
    Process.kill("TERM", Process.pid)
    i = 0
    while i < 2000 && !real.terminated?
      sleep 0.001
      i += 1
    end
    t.assert_equal(true, real.terminated?, "TERM sets the terminate flag")

    # The loop's wait is the async port's tick: a pump ticks it with the key
    # wait before it reads, runs what was submitted, and reports the change
    # a result made so the screen is drawn.
    h = editor
    state = h.assembly.state
    log = []
    h.tasks.submit(as_task(Marker.new(log)))
    changed = h.assembly.controller.pump(state)
    t.assert_equal([[Carat::Adapters::InputController::IDLE_TIMEOUT, 0.0], ["ran", "applied done"], true], [h.tasks.ticks, log, changed], "an idle pump ticks the port with the key wait, then at once for its idle task, and a result it applied redraws")
    changed = h.assembly.controller.pump(state)
    t.assert_equal([4, false], [h.tasks.ticks.length, changed], "the next idle pump ticks again and draws nothing")
    h.terminal.push("j")
    changed = h.assembly.controller.pump(state)
    t.assert_equal([5, true], [h.tasks.ticks.length, changed], "a pump with a key waiting ticks first, then reads it")

    # Over the real runner and a terminal on two pipes: a key ends the wait,
    # as the terminal's own wait did, and the terminal then reads it at once.
    keys, sender = IO.pipe
    screen, painted = IO.pipe
    clock = Carat::Drivers::MonotonicClock.new
    terminal = Carat::Drivers::AnsiTerminal.new(input: keys, output: painted, clock: clock)
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    runner.listen(keys)
    start = clock.now
    left = runner.tick(0.2)
    waited = clock.now - start
    t.assert_equal([0.0, true, true], [left, waited >= 0.15, waited < 1.0], "with no key the tick waits its timeout and leaves no wait to the terminal")
    runner.spawn do
      runner.sleep(10.0)
    end
    sender.write("x")
    start = clock.now
    runner.tick(5.0)
    waited = clock.now - start
    t.assert_equal([true, "x"], [waited < 1.0, terminal.read_key(0.0)], "a key ends the wait though a task sleeps, and the terminal reads it")
    screen.close
    painted.close

    t.finish
  end
end

DriversMainLoopTest.main if __FILE__ == $0
