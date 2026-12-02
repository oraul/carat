require_relative "../ports/async_port"
require_relative "../ports/clock_port"
require_relative "fiber_task"

module Carat
  module Drivers
    # The async port's first adapter: each task is a Fiber on the editor
    # thread, cooperative, with no fiber scheduler (Spinel supports none and
    # Fiber.scheduler is always nil). The main loop's tick resumes the ready
    # fibers, one step each, so a task that parks (pass) lets the loop turn;
    # one that never parks stalls the editor thread, which tick can only
    # report. spawn is the runner's own primitive, a block as a task; the
    # port's submit builds on it.
    class FiberRunner < Ports::AsyncPort
      # The most bytes one read takes from a handle.
      READ_CHUNK = 16384

      # @rbs @clock: Ports::ClockPort
      # @rbs @tasks: Array[FiberTask]
      # @rbs @next: Integer
      # @rbs @current: Integer
      # @rbs @at: Integer
      # @rbs @failures: Integer

      # How many tasks ended by raising.
      attr_reader :failures #: Integer

      #: (clock: Ports::ClockPort) -> void
      def initialize(clock:)
        @clock = clock
        @tasks = []
        @next = 1
        @current = 0
        @at = 0
        @failures = 0
      end

      # Starts the block as a task, run from the next tick, and returns its
      # id, a positive number. A task that raises ends alone and is counted
      # in failures.
      #: () { () -> void } -> Integer
      def spawn(&block)
        id = @next
        @next += 1
        fiber = Fiber.new do
          begin
            block.call
          rescue StandardError
            @failures += 1
          end
        end
        @tasks << FiberTask.new(id: id, fiber: fiber, state: FiberTask::READY, io: nil, wake_at: 0.0)
        id
      end

      # How many tasks are started or waiting to start.
      #: () -> Integer
      def running
        @tasks.length
      end

      #: () -> void
      def pass
        Fiber.yield if @current > 0
      end

      # @rbs io: IO
      def wait_readable(io)
        return if @current == 0
        @tasks[@at].park(io)
        Fiber.yield
      end

      # @rbs io: IO
      def read_all(io)
        out = +""
        while true
          chunk = read_chunk(io)
          break if chunk.nil?
          if chunk.is_a?(String)
            out << chunk
          else
            break if @current == 0
            wait_readable(io)
          end
        end
        out.force_encoding(Encoding::UTF_8)
      end

      #: (Float) -> void
      def sleep(seconds)
        return if @current == 0
        @tasks[@at].sleep_until(@clock.now + seconds)
        Fiber.yield
      end

      # @rbs timeout: Float
      def tick(timeout)
        wake_due
        count = @tasks.length
        i = 0
        while i < count
          step(i)
          i += 1
        end
        live = []
        j = 0
        while j < @tasks.length
          live << @tasks[j] if @tasks[j].alive?
          j += 1
        end
        @tasks = live
        wait(timeout)
        0.0
      end

      private

      # Runs the task until it parks or ends.
      #: (Integer) -> void
      def step(at)
        task = @tasks[at]
        return unless task.ready?
        @at = at
        @current = task.id
        task.fiber.resume if task.alive?
        @current = 0
      end

      # One read of at most READ_CHUNK bytes: the bytes, :wait_readable when
      # none can be read yet, nil at the end of file or when the handle
      # cannot be read.
      #: (IO) -> untyped
      def read_chunk(io)
        begin
          io.read_nonblock(READ_CHUNK, exception: false)
        rescue StandardError
          nil
        end
      end

      # Waits for at most timeout seconds, none when a task is ready to run
      # again and no longer than the next timer: on the parked handles with
      # IO.select, waking the tasks whose handle can be read or was closed,
      # or, when none is parked, asleep on the clock.
      #: (Float) -> void
      def wait(timeout)
        handles = []
        i = 0
        while i < @tasks.length
          task = @tasks[i]
          i += 1
          next unless task.parked?
          handle = task.io
          next if handle.nil?
          if handle.closed?
            task.wake
          else
            handles << handle
          end
        end
        limit = ready? ? 0.0 : timeout
        due = next_timer
        limit = due if due >= 0.0 && due < limit
        if handles.empty?
          @clock.sleep(limit) if limit > 0.0
          return
        end
        found = IO.select(handles, nil, nil, limit)
        return if found.nil?
        readable = found[0]
        i = 0
        while i < @tasks.length
          task = @tasks[i]
          i += 1
          next unless task.parked?
          handle = task.io
          task.wake if !handle.nil? && readable.include?(handle)
        end
      end

      # The seconds until the first sleeping task is due, 0.0 when one is,
      # -1.0 when none sleeps.
      #: () -> Float
      def next_timer
        soonest = -1.0
        now = @clock.now
        i = 0
        while i < @tasks.length
          task = @tasks[i]
          i += 1
          next unless task.sleeping?
          left = task.wake_at - now
          left = 0.0 if left < 0.0
          soonest = left if soonest < 0.0 || left < soonest
        end
        soonest
      end

      # Makes ready the sleeping tasks whose time has come.
      #: () -> void
      def wake_due
        now = @clock.now
        i = 0
        while i < @tasks.length
          task = @tasks[i]
          i += 1
          task.wake if task.sleeping? && task.wake_at <= now
        end
      end

      # Whether a task is ready to run at the next tick.
      #: () -> bool
      def ready?
        i = 0
        while i < @tasks.length
          return true if @tasks[i].ready?
          i += 1
        end
        false
      end
    end
  end
end
