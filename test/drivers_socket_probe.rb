require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The debugger's channel may be a socket or pipes. This probe compiles at
# the pinned Spinel and has tasks of the fiber runner read and write framed
# messages (the language server's Content-Length frames) through a
# SocketChannel over a socket pair and over a server on the loopback
# address, parked on wait_readable while the loop keeps turning. The bound
# on the gap between turns is several times the tick's own timeout, so a
# loaded machine does not fail the test.
module DriversSocketProbeTest
  TIMEOUT = 0.02
  BOUND = 0.3
  MESSAGES = 20

  # What a tick loop saw: the turns it took and the longest gap between two.
  class Turns
    attr_reader :count #: Integer
    attr_reader :longest #: Float

    #: (Integer, Float) -> void
    def initialize(count, longest)
      @count = count
      @longest = longest
    end
  end

  # Ticks until no task is left, timing the gap between turns.
  #: (Carat::Drivers::FiberRunner, Carat::Drivers::MonotonicClock) -> DriversSocketProbeTest::Turns
  def self.turn(runner, clock)
    count = 0
    longest = 0.0
    last = clock.now
    while runner.running.length > 0 && count < 100000
      runner.tick(TIMEOUT)
      now = clock.now
      longest = now - last if now - last > longest
      last = now
      count += 1
    end
    Turns.new(count, longest)
  end

  # An echo server task: answers each frame it reads with the same body
  # upper-cased, until the client closes its side.
  #: (Carat::Drivers::FiberRunner, Carat::Drivers::SocketChannel, Array[String]) -> Integer
  def self.serve(runner, channel, log)
    runner.spawn do
      while true
        body = channel.read_frame
        break if body.nil?
        log << body
        channel.write_frame(body.upcase)
      end
      channel.close
    end
  end

  # A client task: writes each message, reads its answer before the next,
  # sleeping between them so that the server parks, then closes.
  #: (Carat::Drivers::FiberRunner, Carat::Drivers::SocketChannel, Array[String]) -> Integer
  def self.client(runner, channel, answers)
    runner.spawn do
      i = 0
      while i < MESSAGES
        channel.write_frame("message #{i} é")
        runner.sleep(0.001) if i % 5 == 0
        answers << channel.read_frame.to_s
        i += 1
      end
      channel.close
    end
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_socket_probe")
    clock = Carat::Drivers::MonotonicClock.new
    expected = []
    i = 0
    while i < MESSAGES
      expected << "MESSAGE #{i} é".upcase
      i += 1
    end

    # A socket pair: framed messages both ways, the loop turning.
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    left, right = UNIXSocket.pair
    log = []
    answers = []
    serve(runner, Carat::Drivers::SocketChannel.new(runner: runner, io: right), log)
    client(runner, Carat::Drivers::SocketChannel.new(runner: runner, io: left), answers)
    turns = turn(runner, clock)
    t.assert_equal(MESSAGES, log.length, "the server task read every frame a socket pair carried")
    t.assert_equal(expected, answers, "the client task read every answer, in order, UTF-8 text")
    t.assert_equal(true, turns.count > MESSAGES, "the loop kept turning while the tasks waited on the pair")
    t.assert_equal(true, turns.longest < BOUND, "the longest gap between loop turns stays under #{BOUND} seconds")

    # A server on the loopback address, a free port, accepted at once: the
    # same exchange through TCP.
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    server = TCPServer.new("127.0.0.1", 0)
    port = server.addr[1]
    client_io = TCPSocket.new("127.0.0.1", port)
    served_io = server.accept
    log = []
    answers = []
    serve(runner, Carat::Drivers::SocketChannel.new(runner: runner, io: served_io), log)
    client(runner, Carat::Drivers::SocketChannel.new(runner: runner, io: client_io), answers)
    turns = turn(runner, clock)
    server.close
    t.assert_equal([MESSAGES, expected], [log.length, answers], "framed messages crossed the loopback socket both ways")
    t.assert_equal(true, turns.longest < BOUND, "the loop kept turning, its longest gap under #{BOUND} seconds")

    # A frame written in two parts is read whole once its second part comes,
    # and the end of file answers nil.
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    left, right = UNIXSocket.pair
    channel = Carat::Drivers::SocketChannel.new(runner: runner, io: right)
    got = []
    runner.spawn do
      got << channel.read_frame.to_s
      got << channel.read_frame.inspect
    end
    runner.tick(0.0)
    left.write("Content-Length: 5\r\n\r\nhe")
    runner.tick(TIMEOUT)
    runner.tick(TIMEOUT)
    t.assert_equal([], got, "half a frame leaves the reading task parked")
    left.write("llo")
    left.close
    turn(runner, clock)
    t.assert_equal(["hello", "nil"], got, "the frame is whole when its rest comes, then nil at the end of file")

    # A header over the limit refuses the stream: nil, and refused?.
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    left, right = UNIXSocket.pair
    channel = Carat::Drivers::SocketChannel.new(runner: runner, io: right)
    got = []
    runner.spawn do
      got << channel.read_frame.inspect
    end
    left.write("X" * 2000)
    turn(runner, clock)
    t.assert_equal([["nil"], true], [got, channel.refused?], "a stream that breaks a frame limit is refused")
    left.close

    t.finish
  end
end

DriversSocketProbeTest.main if __FILE__ == $0
