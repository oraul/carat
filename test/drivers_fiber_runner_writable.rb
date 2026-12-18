require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# wait_writable parks a task until a handle can be written, as wait_readable
# does for reading: the runner's tick waits on the write set of IO.select,
# a task outside the runner never waits, and the double returns at once.
module DriversFiberRunnerWritableTest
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

  # Reads from the socket until nothing more can be read now.
  #: (IO) -> Integer
  def self.drain(io)
    total = 0
    while total < 100000000
      got = io.read_nonblock(65536, exception: false)
      break unless got.is_a?(String)
      total += got.bytesize
    end
    total
  end

  # Whether the block raises NotImplementedError, which is not a StandardError.
  #: () -> bool
  def self.unimplemented
    begin
      yield
    rescue NotImplementedError
      return true
    end
    false
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_fiber_runner_writable")
    clock = Carat::Drivers::MonotonicClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)

    # The base port leaves it to the adapter.
    t.assert_true(unimplemented { Carat::Ports::AsyncPort.new.wait_writable(STDOUT) }, "the port's wait_writable is the adapter's")

    # The double parks nothing.
    Carat::Doubles::ManualAsync.new.wait_writable(STDOUT)
    t.assert_true(true, "the double's wait_writable returns at once")

    # A task parks on a full socket until the peer reads, and the wait is a
    # select on the write set: it ends at the timeout with the socket still
    # full, and at once when the peer has read.
    left, right = UNIXSocket.pair
    t.assert_true(fill(left) > 0, "the socket pair's buffer fills")
    log = []
    runner.spawn do
      log << "parked"
      runner.wait_writable(left)
      log << "woken"
    end
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal(["parked"], log, "a task waiting on a full socket stays parked")
    start = clock.now
    runner.tick(0.2)
    waited = clock.now - start
    t.assert_equal([true, true], [waited >= 0.15, waited < 1.0], "a tick with a task parked on a full socket waits about its timeout")
    t.assert_equal(["parked"], log, "the task stays parked while the socket stays full")
    drain(right)
    start = clock.now
    runner.tick(5.0)
    waited = clock.now - start
    t.assert_equal(true, waited < 1.0, "a socket the peer read ends the wait long before the timeout")
    runner.tick(0.0)
    t.assert_equal(["parked", "woken"], log, "the task parked on it runs once it can be written")
    t.assert_equal(0, runner.running.length, "the woken task ran to its end")

    # A handle that can be written at once wakes the task in one tick.
    log = []
    runner.spawn do
      runner.wait_writable(left)
      log << "woken"
    end
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal(["woken"], log, "a writable socket wakes the task at the next tick")

    # A handle closed under a parked task wakes it instead of raising.
    left2, right2 = UNIXSocket.pair
    fill(left2)
    log = []
    runner.spawn do
      runner.wait_writable(left2)
      log << "woken"
    end
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal([], log, "the second writer is parked")
    left2.close
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal([["woken"], 0], [log, runner.running.length], "a closed handle wakes the task parked on it")

    # Outside a task it never waits, even on a full socket.
    left3, right3 = UNIXSocket.pair
    fill(left3)
    start = clock.now
    runner.wait_writable(left3)
    t.assert_equal(true, clock.now - start < 1.0, "wait_writable outside a task returns at once")

    # The architecture's AsyncPort row names it.
    text = File.read("docs/architecture.md")
    t.assert_equal(true, text.include?("`wait_writable(io)`"), "the AsyncPort row of docs/architecture.md names wait_writable")

    left.close
    right.close
    right2.close
    left3.close
    right3.close
    t.finish
  end
end

DriversFiberRunnerWritableTest.main if __FILE__ == $0
