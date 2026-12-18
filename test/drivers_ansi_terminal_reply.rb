require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The held start of the terminal's background reply is dropped as cut short
# only by a read that waited its timeout, or once REPLY_SECONDS have passed
# since it was held: the main loop's tick does the waiting and reads with no
# wait after it, which an early tick must not turn into a timeout.
module DriversAnsiTerminalReplyTest
  # What one read of the terminal answers, "nil" for nil.
  #: (Carat::Drivers::AnsiTerminal, Float) -> String
  def self.read(term, timeout)
    bytes = term.read_key(timeout)
    return "nil" if bytes.nil?
    bytes.to_s
  end

  # A terminal reading the pipe, with its reply awaited and the start of an
  # answer, written to the pipe, held.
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
    t = Carat::Testing.new("drivers_ansi_terminal_reply")
    rest = "ff/ffff/ffff\e\\"
    clock = Carat::Doubles::ManualClock.new

    # A read with no wait right after the start was held keeps it: the rest
    # of the answer completes it and no byte of it is a key.
    pipes = IO.pipe
    term = holding(pipes, clock)
    t.assert_equal("nil", read(term, 0.0), "a read with no wait does not drop the held start")
    pipes[1].write(rest)
    pipes[1].flush
    t.assert_equal(["nil", "light"], [read(term, 0.0), term.background], "the rest completes the answer and arrives as no key")

    # A read that waited its timeout drops it, the rest arriving as keys.
    pipes = IO.pipe
    term = holding(pipes, clock)
    t.assert_equal("nil", read(term, 0.001), "a read that waited its timeout drops the held start")
    pipes[1].write(rest)
    pipes[1].flush
    t.assert_equal([rest, ""], [read(term, 0.0), term.background], "the rest arrives as keys, the background unknown")

    # A start held for REPLY_SECONDS is dropped by a read with no wait.
    pipes = IO.pipe
    term = holding(pipes, clock)
    clock.advance(0.3)
    t.assert_equal("nil", read(term, 0.0), "a read with no wait after the held start aged is its timeout")
    pipes[1].write(rest)
    pipes[1].flush
    t.assert_equal([rest, ""], [read(term, 0.0), term.background], "the rest of an aged answer arrives as keys")

    t.finish
  end
end

DriversAnsiTerminalReplyTest.main if __FILE__ == $0
