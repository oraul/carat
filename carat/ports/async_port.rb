require_relative "../domain/async_task"
require_relative "../domain/running_task"

module Carat
  module Ports
    # Work that waits, apart from the keys: a caller submits a Domain::AsyncTask,
    # may cancel it, and has its result applied on the editor thread. A task
    # never makes a blocking call: it parks at pass, wait_readable, read_all,
    # or sleep, which the adapter runs without stopping the editor. The main
    # loop calls tick in place of its wait. The first adapter is a cooperative
    # fiber runner; a thread adapter or a Ractor adapter may follow behind the
    # same port. Return types of overridden methods are described in prose
    # because the compiler applies only the parameter types of a method a
    # subclass overrides.
    class AsyncPort
      # What take_failure answers when no task failed: one frozen String, so
      # a key allocates nothing for it.
      NO_FAILURE = "".freeze

      # Queues the task and returns its id, a positive number. It runs at the
      # next ticks; its result is applied by a tick, never from another
      # thread.
      #: (Domain::AsyncTask) -> Integer
      def submit(task)
        raise NotImplementedError, "AsyncPort#submit"
      end

      # Stops the task before its next step and drops its result, whether it
      # waits on a handle, on a timer, or is ready, and has the task abandon
      # what it holds (a child process is killed and reaped); an id that is
      # not running changes nothing.
      #: (Integer) -> void
      def cancel(id)
        raise NotImplementedError, "AsyncPort#cancel"
      end

      # Returns the tasks that run, each a Domain::RunningTask with its id,
      # owner, label, and the time the port stamped at submit, in the order
      # they were submitted; a task that was cancelled or ended is no longer
      # listed, a task submitted and not yet started is.
      # @rbs skip
      def running
        raise NotImplementedError, "AsyncPort#running"
      end

      # Lets the loop turn, then continues the task that called it.
      #: () -> void
      def pass
        raise NotImplementedError, "AsyncPort#pass"
      end

      # Parks the task until the handle can be read.
      #: (IO) -> void
      def wait_readable(io)
        raise NotImplementedError, "AsyncPort#wait_readable"
      end

      # Parks the task until the handle can be written, so a write to a full
      # socket waits without a turn of the loop per try; called outside a
      # task (see in_task?) it returns at once.
      #: (IO) -> void
      def wait_writable(io)
        raise NotImplementedError, "AsyncPort#wait_writable"
      end

      # Returns whether the caller is a task of the port, which can park; a
      # caller outside one cannot, and a wait it asks for returns at once, so
      # it gives up instead of spinning.
      #: () -> bool
      def in_task?
        raise NotImplementedError, "AsyncPort#in_task?"
      end

      # Reads the handle to its end without blocking, parking while nothing
      # can be read, and returns what it read, a String.
      #: (IO) -> String
      def read_all(io)
        raise NotImplementedError, "AsyncPort#read_all"
      end

      # Reads like read_all but stops once more than limit bytes were read,
      # answering what it read, a String that may run past limit by a chunk,
      # or nil when the seconds pass before the end of file with the handle
      # still open.
      #: (IO, Integer, Float) -> String?
      def read_within(io, limit, seconds)
        raise NotImplementedError, "AsyncPort#read_within"
      end

      # Parks the task for the seconds, a timer the loop wakes.
      #: (Float) -> void
      def sleep(seconds)
        raise NotImplementedError, "AsyncPort#sleep"
      end

      # One turn of the loop in place of its wait: continues the ready tasks
      # and the timers that are due, applies the results, then waits for at
      # most timeout seconds, ending early when a handle or a timer is ready.
      # Returns the part of timeout it did not wait, a Float the caller
      # waits itself (0.0 for an adapter that waited the whole of it).
      #: (Float) -> Float
      def tick(timeout)
        raise NotImplementedError, "AsyncPort#tick"
      end

      # Returns whether a result was applied since the last call, and clears
      # the flag, so the loop draws what the result changed.
      #: () -> bool
      def take_applied
        raise NotImplementedError, "AsyncPort#take_applied"
      end

      # Returns the first failure of a task since the last call as one line
      # of text, "<label> failed: <first line of the reason>" ("A background
      # task failed: ..." for a task with no label), cut at a limit of
      # bytes, and forgets it, so the loop can raise one notification; the
      # caller cleans it with ControlText. NO_FAILURE ("") when none failed.
      # A failure that comes while one waits to be taken is not kept.
      #: () -> String
      def take_failure
        raise NotImplementedError, "AsyncPort#take_failure"
      end

      # Returns the listing :tasks shows, on demand and never per key: one
      # row per failure (the last few, newest first), running task, and the
      # slowest step of the session (past the overrun limit), each the
      # section's name, the task label, its age or duration, and a detail
      # (the reason, the owner), in columns, rows separated by line feeds,
      # no control character in them. A section with nothing is left out,
      # the editor's idle work (AsyncTask#listed?) is never listed, and ""
      # says there is nothing to list.
      #: () -> String
      def report
        raise NotImplementedError, "AsyncPort#report"
      end

      # Forgets the failures and the slowest step of the report, as :tasks
      # clear asks, and answers whether it forgot any; the tasks that run
      # stay.
      #: () -> bool
      def clear_report
        raise NotImplementedError, "AsyncPort#clear_report"
      end

      # Returns the seconds the longest step of the last tick ran without
      # parking, a Float, 0.0 when none ran past its limit: a task that never
      # parks stalls the editor thread, and this is how it is found.
      #: () -> Float
      def overrun
        raise NotImplementedError, "AsyncPort#overrun"
      end
    end
  end
end
