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
      # @rbs @clock: Ports::ClockPort
      # @rbs @tasks: Array[FiberTask]
      # @rbs @next: Integer
      # @rbs @current: Integer
      # @rbs @failures: Integer

      # How many tasks ended by raising.
      attr_reader :failures #: Integer

      #: (clock: Ports::ClockPort) -> void
      def initialize(clock:)
        @clock = clock
        @tasks = []
        @next = 1
        @current = 0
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
        @tasks << FiberTask.new(id: id, fiber: fiber)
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

      # @rbs timeout: Float
      def tick(timeout)
        count = @tasks.length
        i = 0
        while i < count
          step(@tasks[i])
          i += 1
        end
        live = []
        j = 0
        while j < @tasks.length
          live << @tasks[j] if @tasks[j].alive?
          j += 1
        end
        @tasks = live
        0.0
      end

      private

      # Runs the task until it parks or ends.
      #: (FiberTask) -> void
      def step(task)
        @current = task.id
        task.fiber.resume if task.alive?
        @current = 0
      end
    end
  end
end
