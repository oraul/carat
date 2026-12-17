require_relative "../carat/testing"
require_relative "../carat/drivers/ansi_terminal"
require_relative "../carat/doubles/manual_clock"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# AnsiTerminal takes a ClockPort as FiberRunner does, so the age of the held
# start of the terminal's background reply is the clock's: the test moves a
# ManualClock instead of sleeping, and no real time passes.
module DriversAnsiTerminalClockTest
  # What one read of the terminal answers, "nil" for nil.
  #: (Carat::Drivers::AnsiTerminal, Float) -> String
  def self.read(term, timeout)
    bytes = term.read_key(timeout)
    return "nil" if bytes.nil?
    bytes.to_s
  end

  # A terminal over a manual clock, reading the pipe, with its reply awaited
  # and the start of an answer, written to the pipe, held at the clock's now.
  #: (Array[IO], Carat::Doubles::ManualClock) -> Carat::Drivers::AnsiTerminal
  def self.holding(keys, clock)
    screen = IO.pipe
    term = Carat::Drivers::AnsiTerminal.new(input: keys[0], output: screen[1], clock: clock)
    term.enter
    keys[1].write("\e]11;rgb:ff")
    keys[1].flush
    read(term, 0.0)
    term
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_ansi_terminal_clock")
    rest = "ff/ffff/ffff\e\\"

    # A start younger than REPLY_SECONDS by the clock is kept by a read with
    # no wait, and the rest completes it.
    clock = Carat::Doubles::ManualClock.new
    pipes = IO.pipe
    term = holding(pipes, clock)
    clock.advance(0.1)
    t.assert_equal("nil", read(term, 0.0), "a start 0.1 s old by the clock is held")
    pipes[1].write(rest)
    pipes[1].flush
    t.assert_equal(["nil", "light"], [read(term, 0.0), term.background], "the rest completes the answer and arrives as no key")

    # A start REPLY_SECONDS old by the clock is dropped by a read with no wait.
    clock = Carat::Doubles::ManualClock.new
    pipes = IO.pipe
    term = holding(pipes, clock)
    clock.advance(0.25)
    t.assert_equal("nil", read(term, 0.0), "a start 0.25 s old by the clock is dropped by a read with no wait")
    pipes[1].write(rest)
    pipes[1].flush
    t.assert_equal([rest, ""], [read(term, 0.0), term.background], "the rest of an aged answer arrives as keys")

    # The age counts from the last piece that came, by the clock.
    clock = Carat::Doubles::ManualClock.new
    pipes = IO.pipe
    term = holding(pipes, clock)
    clock.advance(0.15)
    pipes[1].write("ff/ff")
    pipes[1].flush
    t.assert_equal("nil", read(term, 0.0), "a second piece is held with the first")
    clock.advance(0.15)
    t.assert_equal("nil", read(term, 0.0), "a start 0.3 s old but fed 0.15 s ago by the clock is still held")

    t.finish
  end
end

DriversAnsiTerminalClockTest.main if __FILE__ == $0
