require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# SocketChannel's write over a socket pair whose buffer is full: from a
# task it parks until the socket is writable, with no zero-wait turn of the
# loop per try, and from outside a task it gives up, answering -1, where it
# once spun for ever. The runner here counts its passes, and stops a spin
# with an error so a failing run ends.
module DriversSocketChannelFullTest
  # A fiber runner that counts the passes of its tasks.
  class Counting < Carat::Drivers::FiberRunner
    # @rbs @passes: Integer

    attr_reader :passes #: Integer

    #: (clock: Carat::Ports::ClockPort) -> void
    def initialize(clock:)
      super(clock: clock)
      @passes = 0
    end

    #: () -> void
    def pass
      @passes += 1
      raise "the write spun" if @passes > 500
      super
    end
  end

  # Writes to the socket until its buffer is full.
  #: (IO) -> Integer
  def self.fill(io)
    chunk = "x" * 65536
    turns = 0
    while turns < 1000
      sent = io.write_nonblock(chunk, exception: false)
      break if sent == :wait_writable
      turns += 1
    end
    turns
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_socket_channel_full")
    clock = Carat::Drivers::MonotonicClock.new
    runner = Counting.new(clock: clock)
    size = 600000
    body = "y" * size

    # A frame bigger than the socket's buffer, written from a task whose
    # peer reads nothing yet: the task parks, and the loop turns without it.
    left, right = UNIXSocket.pair
    writer = Carat::Drivers::SocketChannel.new(runner: runner, io: left)
    reader = Carat::Drivers::SocketChannel.new(runner: runner, io: right)
    log = []
    runner.spawn do
      log << "writing"
      sent = writer.write_frame(body)
      log << "written #{sent > size}"
    end
    runner.tick(0.0)
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal([["writing"], 0], [log, runner.passes], "a write to a full socket parks the task and passes no turn")
    start = clock.now
    runner.tick(0.2)
    waited = clock.now - start
    t.assert_equal([true, true, 0], [waited >= 0.15, waited < 1.0, runner.passes], "a tick with the writer parked waits about its timeout, no zero-wait turn")

    # The peer reads: the writer wakes, finishes the frame, and the peer has
    # the whole body.
    got = []
    runner.spawn do
      got << reader.read_frame.to_s.bytesize
    end
    i = 0
    while log.length < 2 && i < 2000
      runner.tick(0.05)
      i += 1
    end
    j = 0
    while got.empty? && j < 2000
      runner.tick(0.05)
      j += 1
    end
    t.assert_equal([["writing", "written true"], [size], 0], [log, got, runner.passes], "the writer finished once the peer read, and the peer got the whole body")
    left.close
    right.close

    # A write outside a task cannot park: on a full socket it answers -1 and
    # does not spin.
    left2, right2 = UNIXSocket.pair
    fill(left2)
    outside = Carat::Drivers::SocketChannel.new(runner: runner, io: left2)
    answer = -2
    begin
      answer = outside.write_frame("z" * 300000)
    rescue StandardError
      answer = -3
    end
    t.assert_equal([-1, 0], [answer, runner.passes], "a write outside a task to a full socket answers -1 and no longer hangs")
    left2.close
    right2.close

    t.finish
  end
end

DriversSocketChannelFullTest.main if __FILE__ == $0
