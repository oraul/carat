require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The held start of the terminal's background reply is REPLY_SECONDS old
# counted from the last piece that came, so a reply that arrives slowly in
# several pieces is not dropped while it still grows.
module DriversAnsiTerminalReplyGrowsTest
  # What one read of the terminal answers, "nil" for nil.
  #: (Carat::Drivers::AnsiTerminal) -> String
  def self.read(term)
    bytes = term.read_key(0.0)
    return "nil" if bytes.nil?
    bytes.to_s
  end

  # Sends bytes as the terminal would, then reads once.
  #: (Carat::Drivers::AnsiTerminal, IO, String) -> String
  def self.send_and_read(term, sender, bytes)
    sender.write(bytes)
    sender.flush
    read(term)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_ansi_terminal_reply_grows")

    clock = Carat::Doubles::ManualClock.new
    keys = IO.pipe
    screen = IO.pipe
    term = Carat::Drivers::AnsiTerminal.new(input: keys[0], output: screen[1], clock: clock)
    term.enter
    send_and_read(term, keys[1], "\e]11;rgb:ff")
    clock.advance(0.15)
    t.assert_equal("nil", send_and_read(term, keys[1], "ff/ff"), "a second piece is held with the first")
    clock.advance(0.15)
    t.assert_equal("nil", read(term), "a start 0.3 seconds old but fed 0.15 seconds ago is still held")
    t.assert_equal(["nil", "light"], [send_and_read(term, keys[1], "ff/ffff\e\\"), term.background], "the last piece completes the answer and no byte of it is a key")

    t.finish
  end
end

DriversAnsiTerminalReplyGrowsTest.main if __FILE__ == $0
