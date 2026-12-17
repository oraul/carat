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
      # The seconds one step of a task may run without parking before the
      # tick reports it; the main loop's key waits are far shorter.
      OVERRUN_SECONDS = 0.05
      # The most bytes of a failure's text.
      FAILURE_LIMIT = 200
      # How many of the last failures the runner keeps.
      FAILURES_KEPT = 5

      # @rbs @clock: Ports::ClockPort
      # @rbs @tasks: Array[FiberTask]
      # @rbs @inputs: Array[IO]
      # @rbs @next: Integer
      # @rbs @current: Integer
      # @rbs @at: Integer
      # @rbs @applied: bool
      # @rbs @overrun: Float
      # @rbs @failure: String
      # @rbs @failed_labels: Array[String]
      # @rbs @failed_reasons: Array[String]
      # @rbs @failed_at: Array[Float]
      # @rbs @slowest: Float
      # @rbs @slowest_label: String

      #: (clock: Ports::ClockPort) -> void
      def initialize(clock:)
        @clock = clock
        @tasks = []
        @inputs = []
        @next = 1
        @current = 0
        @at = 0
        @applied = false
        @overrun = 0.0
        @failure = Ports::AsyncPort::NO_FAILURE
        @failed_labels = []
        @failed_reasons = []
        @failed_at = []
        @slowest = 0.0
        @slowest_label = ""
      end

      # Starts the block as a task, run from the next tick, and returns its
      # id, a positive number. A task that raises ends alone and is kept in
      # the last failures.
      #: () { () -> void } -> Integer
      def spawn(&block)
        id = @next
        @next += 1
        fiber = Fiber.new do
          begin
            block.call
          rescue StandardError, ScriptError, SystemStackError => e
            note_failure(task_label(@at), e.message)
          end
        end
        @tasks << FiberTask.new(id: id, fiber: fiber, state: FiberTask::READY, io: nil, wake_at: 0.0, job: nil, result: "", finished: false, started: false, since: @clock.now)
        id
      end

      # Runs the job as a task: its run is the task's body, and when it ends,
      # unless it was cancelled, the tick applies its result. A run that
      # raises ends the task as a cancel does, abandon and crashed called and
      # an empty result applied, so the owner learns it is over.
      #: (Domain::AsyncTask) -> Integer
      def submit(job)
        id = spawn do
          begin
            finish(job.run.to_s)
          rescue StandardError, ScriptError, SystemStackError => e
            ended_by_raise(job, e.message)
          end
        end
        @tasks[@tasks.length - 1].job = job
        id
      end

      # Stops the task before its next step and drops its result, telling
      # its job to abandon what it holds unless its run already ended; an
      # id that is not running changes nothing.
      #: (Integer) -> void
      def cancel(id)
        i = 0
        while i < @tasks.length
          task = @tasks[i]
          i += 1
          next unless task.id == id && !task.cancelled?
          task.cancel
          job = task.job
          next if job.nil? || task.finished || !task.alive?
          begin
            job.abandon
          rescue StandardError, ScriptError, SystemStackError => e
            record_failure(job.label, e.message)
          end
        end
      end

      #: () -> Float
      def overrun
        @overrun
      end

      # The text of each of the last FAILURES_KEPT failures, oldest first,
      # "<label> failed: <first line of the reason>", as take_failure
      # answers it.
      #: () -> Array[String]
      def failed
        texts = []
        i = 0
        while i < @failed_labels.length
          texts << failure_text(@failed_labels[i], @failed_reasons[i])
          i += 1
        end
        texts
      end

      # The listing of the failures (the last FAILURES_KEPT, newest first),
      # the tasks that run (the editor's idle work left out), and the slowest
      # step, in columns: the section's name padded to the widest plus 2, the
      # label padded to the widest plus 2, the age or duration right
      # aligned, 2 spaces, and the detail. "" when there is nothing. Built
      # only when :tasks asks, never per key.
      #: () -> String
      def report
        now = @clock.now
        kinds = []
        labels = []
        spans = []
        details = []
        i = @failed_labels.length - 1
        while i >= 0
          kinds << "Failed"
          labels << label_text(@failed_labels[i])
          spans << span_text(now - @failed_at[i], false)
          details << plain(first_line(@failed_reasons[i]))
          i -= 1
        end
        i = 0
        while i < @tasks.length
          task = @tasks[i]
          i += 1
          next if task.cancelled? || !task.alive?
          job = task.job
          owner = ""
          label = ""
          unless job.nil?
            next unless job.listed?
            owner = job.owner
            label = job.label
          end
          kinds << "Running"
          labels << label_text(label)
          spans << span_text(now - task.since, false)
          details << plain(owner)
        end
        if @slowest > 0.0
          kinds << "Slowest step"
          labels << label_text(@slowest_label)
          spans << span_text(@slowest, true)
          details << ""
        end
        return "" if kinds.empty?
        rows(kinds, labels, spans, details)
      end

      # Forgets the failures and the slowest step of the report, and answers
      # whether there were any.
      #: () -> bool
      def clear_report
        had = !@failed_labels.empty? || @slowest > 0.0
        @failed_labels.clear
        @failed_reasons.clear
        @failed_at.clear
        @slowest = 0.0
        @slowest_label = ""
        had
      end

      # The seconds of the slowest step of the session, one that ran past
      # OVERRUN_SECONDS, 0.0 when none did.
      #: () -> Float
      def slowest
        @slowest
      end

      # The label of the task of the slowest step, "" for a block.
      #: () -> String
      def slowest_label
        @slowest_label
      end

      #: () -> String
      def take_failure
        text = @failure
        @failure = Ports::AsyncPort::NO_FAILURE
        text
      end

      #: () -> bool
      def take_applied
        taken = @applied
        @applied = false
        taken
      end

      # Adds a handle the tick's wait also ends on, the terminal's input: a
      # key ends the wait as the terminal's own wait did. It wakes no task.
      #: (IO) -> void
      def listen(io)
        @inputs << io
        nil
      end

      # The tasks that run or wait to start, with the owner and label of
      # their job (empty for a task spawned with a block) and the time they
      # were submitted; a cancelled task is not listed.
      # @rbs skip
      def running
        list = []
        i = 0
        while i < @tasks.length
          task = @tasks[i]
          i += 1
          next if task.cancelled? || !task.alive?
          job = task.job
          owner = ""
          label = ""
          unless job.nil?
            owner = job.owner
            label = job.label
          end
          list << Domain::RunningTask.new(id: task.id, owner: owner, task_label: label, submitted_at: task.since)
        end
        list
      end

      #: () -> void
      def pass
        Fiber.yield if @current > 0
        nil
      end

      #: (IO) -> void
      def wait_readable(io)
        return if @current == 0
        @tasks[@at].park(io)
        Fiber.yield
        nil
      end

      #: (IO) -> void
      def wait_writable(io)
        return if @current == 0
        @tasks[@at].park_write(io)
        Fiber.yield
        nil
      end

      # Whether a task of the runner is running, the caller.
      #: () -> bool
      def in_task?
        @current > 0
      end

      # Reads READ_CHUNK bytes at a time and passes after each, so a source
      # that is always readable still lets the loop turn.
      #: (IO) -> String
      def read_all(io)
        out = +""
        while true
          chunk = read_chunk(io)
          break if chunk.nil?
          if chunk.is_a?(String)
            out << chunk
            pass
          else
            break if @current == 0
            wait_readable(io)
          end
        end
        out.force_encoding(Encoding::UTF_8)
      end

      # Reads like read_all, but stops once more than limit bytes were read
      # and answers what it read (a chunk past the limit may be in it), or
      # nil when the seconds pass first with the handle still open.
      #: (IO, Integer, Float) -> String?
      def read_within(io, limit, seconds)
        out = +""
        deadline = @clock.now + seconds
        while out.bytesize <= limit
          chunk = read_chunk(io)
          break if chunk.nil?
          if chunk.is_a?(String)
            out << chunk
            pass
          else
            return nil if @current == 0 || @clock.now >= deadline
            @tasks[@at].park_until(io, deadline)
            Fiber.yield
          end
        end
        out.force_encoding(Encoding::UTF_8)
      end

      #: (Float) -> void
      def sleep(seconds)
        return if @current == 0
        @tasks[@at].sleep_until(@clock.now + seconds)
        Fiber.yield
        nil
      end

      #: (Float) -> Float
      def tick(timeout)
        @overrun = 0.0
        wake_due
        count = @tasks.length
        held = key_waiting?
        i = 0
        while i < count
          step(i, held)
          i += 1
        end
        apply_results(count)
        live = []
        j = 0
        while j < @tasks.length
          live << @tasks[j] if @tasks[j].alive? && !@tasks[j].cancelled?
          j += 1
        end
        @tasks = live
        wait(timeout)
        0.0
      end

      private

      # The task that is running raised: kept in the last failures, and the
      # tick applies an empty result; unless it cancelled itself first, its
      # job abandons what it holds and learns it crashed, neither of them
      # able to keep the other, or the result, from happening. The failure is
      # kept for take_failure unless the job answers that its owner told the
      # user.
      #: (Domain::AsyncTask, String) -> void
      def ended_by_raise(job, reason)
        text = record_failure(job.label, reason)
        finish("")
        if @tasks[@at].cancelled?
          keep_failure(text)
          return
        end
        begin
          job.abandon
        rescue StandardError, ScriptError, SystemStackError => e
          record_failure(job.label, e.message)
        end
        told = false
        begin
          told = job.crashed
        rescue StandardError, ScriptError, SystemStackError => e
          record_failure(job.label, e.message)
        end
        keep_failure(text) unless told
        nil
      end

      # The label of the job of the task at the index, "" for a block.
      #: (Integer) -> String
      def task_label(at)
        job = @tasks[at].job
        return "" if job.nil?
        job.label
      end

      # The rows of the report, one line each, the columns padded to the
      # widest of their cells.
      #: (Array[String], Array[String], Array[String], Array[String]) -> String
      def rows(kinds, labels, spans, details)
        kind_width = 0
        label_width = 0
        span_width = 0
        i = 0
        while i < kinds.length
          kind_width = kinds[i].length if kinds[i].length > kind_width
          label_width = labels[i].length if labels[i].length > label_width
          span_width = spans[i].length if spans[i].length > span_width
          i += 1
        end
        lines = []
        i = 0
        while i < kinds.length
          row = kinds[i].ljust(kind_width + 2) + labels[i].ljust(label_width + 2) + spans[i].rjust(span_width)
          row = row + "  " + details[i] unless details[i].empty?
          lines << row
          i += 1
        end
        lines.join("\n")
      end

      # The label as a report cell: one line, "background task" for a task
      # with none.
      #: (String) -> String
      def label_text(label)
        return "background task" if label.empty?
        plain(first_line(label))
      end

      # An age or a duration as a report cell: whole milliseconds for a
      # duration under a second, else seconds to a tenth under a minute,
      # whole minutes under an hour, and whole hours; the minutes follow the
      # rounded tenths, so 59.96 s reads 1 min and never 0 min; a duration that
      # rounds up to 1000 ms reads 1.0 s.
      #: (Float, bool) -> String
      def span_text(seconds, duration)
        seconds = 0.0 if seconds < 0.0
        if duration && seconds < 1.0
          ms = (seconds * 1000.0 + 0.5).to_i
          return "#{ms} ms" if ms < 1000
        end
        tenths = (seconds * 10.0 + 0.5).to_i
        return "#{tenths / 10}.#{tenths % 10} s" if tenths < 600
        minutes = tenths / 600
        return "#{minutes} min" if minutes < 60
        "#{minutes / 60} h"
      end

      # The text up to its first line feed.
      #: (String) -> String
      def first_line(text)
        stop = text.index("\n")
        return text if stop.nil?
        text[0, stop].to_s
      end

      # The text with each control byte a space, so a cell is one line of
      # plain characters; the consumer cleans the rest with ControlText.
      #: (String) -> String
      def plain(text)
        out = +""
        start = 0
        changed = false
        i = 0
        while i < text.bytesize
          b = text.getbyte(i).to_i
          if b < 32 || b == 127
            out << text.byteslice(start, i - start).to_s << " "
            start = i + 1
            changed = true
          end
          i += 1
        end
        return text unless changed
        out << text.byteslice(start, text.bytesize - start).to_s
        out
      end

      # The text of a failure: the first line of the reason after the label,
      # cut at FAILURE_LIMIT bytes. The runner loads under the narrow budgets
      # of tools/load_budget.txt, so the consumer cleans the text with
      # ControlText.
      #: (String, String) -> String
      def failure_text(label, reason)
        head = label.empty? ? "A background task" : label
        text = "#{head} failed: #{first_line(reason)}"
        text = text.byteslice(0, FAILURE_LIMIT).to_s if text.bytesize > FAILURE_LIMIT
        text
      end

      # Keeps the failure among the last FAILURES_KEPT, the oldest dropped,
      # and answers its text.
      #: (String, String) -> String
      def record_failure(label, reason)
        @failed_labels << label
        @failed_reasons << reason
        @failed_at << @clock.now
        if @failed_labels.length > FAILURES_KEPT
          @failed_labels.shift
          @failed_reasons.shift
          @failed_at.shift
        end
        failure_text(label, reason)
      end

      # Keeps the text of a failure for take_failure unless one is waiting.
      #: (String) -> void
      def keep_failure(text)
        @failure = text if @failure.empty?
        nil
      end

      # Records a failure and keeps its text for take_failure.
      #: (String, String) -> void
      def note_failure(label, reason)
        keep_failure(record_failure(label, reason))
      end

      # Keeps the result of the task that is running, for the tick to apply.
      #: (String) -> void
      def finish(result)
        task = @tasks[@at]
        task.result = result
        task.finished = true
      end

      # Applies, on the editor thread, the result of each of the first count
      # tasks that ended in this tick and was not cancelled, in their order.
      #: (Integer) -> void
      def apply_results(count)
        i = 0
        while i < count
          task = @tasks[i]
          i += 1
          next unless task.finished && !task.cancelled?
          task.finished = false
          job = task.job
          next if job.nil?
          begin
            job.apply(task.result)
            @applied = true if job.redraw?
          rescue StandardError, ScriptError, SystemStackError => e
            @applied = true
            note_failure(job.label, e.message)
          end
        end
      end

      # Whether a handle of the terminal's input can be read now, a key
      # waiting.
      #: () -> bool
      def key_waiting?
        return false if @inputs.empty?
        !IO.select(@inputs, nil, nil, 0.0).nil?
      end

      # Runs the task until it parks or ends, a task that never ran only
      # when no key waits: it starts after the key was read, while one that
      # started goes on at its next pass.
      #: (Integer, bool) -> void
      def step(at, held)
        task = @tasks[at]
        return unless task.ready?
        return if held && !task.started
        task.started = true
        @at = at
        @current = task.id
        started = @clock.now
        task.fiber.resume if task.alive?
        @current = 0
        took = @clock.now - started
        return unless took > OVERRUN_SECONDS
        @overrun = took if took > @overrun
        return unless took > @slowest
        @slowest = took
        @slowest_label = task_label(at)
        nil
      end

      # One read of at most READ_CHUNK bytes: the bytes, :wait_readable when
      # none can be read yet, nil at the end of file or when the handle
      # cannot be read.
      #: (IO) -> untyped # bytes, :wait_readable, or nil
      def read_chunk(io)
        begin
          io.read_nonblock(READ_CHUNK, exception: false)
        rescue StandardError
          nil
        end
      end

      # Waits for at most timeout seconds, none when a task is ready to run
      # again and no longer than the next timer: on the parked handles with
      # IO.select, waking the tasks whose handle can be read (written, for a
      # task parked on a write) or was closed, or, when none is parked, asleep
      # on the clock.
      #: (Float) -> void
      def wait(timeout)
        handles = []
        writes = []
        i = 0
        while i < @tasks.length
          task = @tasks[i]
          i += 1
          next unless task.parked? || task.parked_write?
          handle = task.io
          next if handle.nil?
          if handle.closed?
            task.wake
          elsif task.parked_write?
            writes << handle
          else
            handles << handle
          end
        end
        i = 0
        while i < @inputs.length
          handles << @inputs[i]
          i += 1
        end
        limit = ready? ? 0.0 : timeout
        due = next_timer
        limit = due if due >= 0.0 && due < limit
        if handles.empty? && writes.empty?
          @clock.sleep(limit) if limit > 0.0
          return
        end
        found = IO.select(handles, writes.empty? ? nil : writes, nil, limit)
        return if found.nil?
        readable = found[0]
        writable = found[1]
        i = 0
        while i < @tasks.length
          task = @tasks[i]
          i += 1
          handle = task.io
          next if handle.nil?
          if task.parked_write?
            task.wake if writable.include?(handle)
          elsif task.parked?
            task.wake if readable.include?(handle)
          end
        end
      end

      # The seconds until the first sleeping or timed task is due, 0.0 when one is,
      # -1.0 when none sleeps.
      #: () -> Float
      def next_timer
        soonest = -1.0
        now = @clock.now
        i = 0
        while i < @tasks.length
          task = @tasks[i]
          i += 1
          next unless task.timing?
          left = task.wake_at - now
          left = 0.0 if left < 0.0
          soonest = left if soonest < 0.0 || left < soonest
        end
        soonest
      end

      # Makes ready the sleeping and timed tasks whose time has come.
      #: () -> void
      def wake_due
        now = @clock.now
        i = 0
        while i < @tasks.length
          task = @tasks[i]
          i += 1
          task.wake if task.timing? && task.wake_at <= now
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
