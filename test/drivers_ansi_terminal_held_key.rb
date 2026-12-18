require_relative "../carat/testing"
require_relative "../carat/drivers/ansi_terminal"
require_relative "../carat/doubles/manual_clock"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A key typed while the start of the terminal's background reply is held
# reaches the editor at once: a byte outside the characters of an answer
# (the hex digits, r, g, b, a, a colon, a slash) ends the held start as cut
# short, and that byte and the ones after it are the read's keys, not joined
# to the reply and not dropped with it at the idle timeout. A key that is one
# of the answer's own characters is indistinguishable from the rest of the
# answer and joins it until the next byte or the timeout.
module DriversAnsiTerminalHeldKeyTest
  # What one read of the terminal answers, "nil" for nil.
  #: (Carat::Drivers::AnsiTerminal) -> String
  def self.read(term)
    bytes = term.read_key(0.0)
    return "nil" if bytes.nil?
    bytes.to_s
  end

  # A terminal over a manual clock, reading the pipe, with its reply awaited
  # and the start of an answer, written to the pipe, held.
  #: (IO, IO) -> Carat::Drivers::AnsiTerminal
  def self.holding(input, sender)
    screen = IO.pipe
    term = Carat::Drivers::AnsiTerminal.new(input: input, output: screen[1], clock: Carat::Doubles::ManualClock.new)
    term.enter
    sender.write("\e]11;rgb:ff")
    sender.flush
    read(term)
    term
  end

  # Sends bytes as the terminal or the user would, then reads once.
  #: (Carat::Drivers::AnsiTerminal, IO, String) -> String
  def self.send_and_read(term, sender, bytes)
    sender.write(bytes)
    sender.flush
    read(term)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_ansi_terminal_held_key")

    # A key typed while the start is held is read at once, with no wait.
    reader, writer = IO.pipe
    term = holding(reader, writer)
    t.assert_equal("j", send_and_read(term, writer, "j"), "a key typed while the start is held reaches the editor at once")
    t.assert_equal("", term.background, "the start is ended as cut short, the background unknown")
    t.assert_equal("k", send_and_read(term, writer, "k"), "the next key is a key, the answer no longer awaited")

    # The held start is not joined to the key: the rest of it is keys too.
    reader, writer = IO.pipe
    term = holding(reader, writer)
    t.assert_equal("jff/ffff", send_and_read(term, writer, "jff/ffff"), "a key and the bytes after it are the read's keys")

    # Any printable byte outside the answer's characters ends it.
    reader, writer = IO.pipe
    term = holding(reader, writer)
    t.assert_equal("x", send_and_read(term, writer, "x"), "a key outside the answer's characters is read at once")

    # A control key ends the start too.
    reader, writer = IO.pipe
    term = holding(reader, writer)
    t.assert_equal("\r", send_and_read(term, writer, "\r"), "a control key typed while the start is held reaches the editor at once")

    # The residual: a key that is one of the answer's own characters joins it.
    reader, writer = IO.pipe
    term = holding(reader, writer)
    t.assert_equal("nil", send_and_read(term, writer, "a"), "a key that is an answer character joins the held start")
    t.assert_equal("j", send_and_read(term, writer, "j"), "the next byte outside the answer ends it, and is read at once")

    # An answer is still taken whole.
    reader, writer = IO.pipe
    term = holding(reader, writer)
    t.assert_equal(["nil", "light"], [send_and_read(term, writer, "ff/ffff/ffff\e\\"), term.background], "the rest of an answer completes it and arrives as no key")

    t.finish
  end
end

DriversAnsiTerminalHeldKeyTest.main if __FILE__ == $0
