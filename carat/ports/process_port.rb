module Carat
  module Ports
    # Child processes with live pipes, as language servers run: a child's
    # output comes back as Domain::ServiceMessage values on the message
    # queue its driver was given, never through this port, so the editor
    # thread never waits on a child. A short command a plugin runs is the
    # exception: capture waits for its output, within a deadline, while
    # begin_capture and end_capture start it and reap it for a task that
    # reads the output without waiting, on the async port, and begin_job and
    # end_job run a program with no deadline, a job. The environment a
    # command is given is variables added to the editor's own; a name that
    # starts with a minus removes that variable from the child's
    # environment instead (-GIT_SSH removes GIT_SSH), its value ignored, so
    # a program of the editor's own environment is never reached.
    class ProcessPort
      # Starts the command and answers its handle, a positive number, or 0
      # when it cannot start.
      #: (Array[String]) -> Integer
      def spawn(argv)
        raise NotImplementedError, "ProcessPort#spawn"
      end

      # Queues bytes for the child's input and answers whether the child
      # still takes input: false once it was stopped or a write to it
      # failed.
      # @rbs handle: Integer
      # @rbs bytes: String
      def write(handle, bytes)
        raise NotImplementedError, "ProcessPort#write"
      end

      # Closes the child's input once what was queued is written, ends
      # that child, and no other process, and reaps it when it ends,
      # waiting a moment at most: a child that has not ended by then is
      # killed.
      #: (Integer) -> void
      def stop(handle)
        raise NotImplementedError, "ProcessPort#stop"
      end

      # Runs the command without a shell, with no input and its error
      # output discarded, the variables of environment added to the
      # editor's own, and answers its standard output, at most 64 KiB,
      # or nil when it cannot start or runs past its deadline, when it is
      # stopped.
      # @rbs argv: Array[String]
      # @rbs environment: Hash[String, String]
      def capture(argv, environment)
        raise NotImplementedError, "ProcessPort#capture"
      end

      # Starts the command as capture does, without waiting, and answers
      # the read end of its standard output, which only end_capture
      # closes, or nil when it cannot start. A task reads it through the
      # async port.
      # @rbs argv: Array[String]
      # @rbs environment: Hash[String, String]
      def begin_capture(argv, environment)
        raise NotImplementedError, "ProcessPort#begin_capture"
      end

      # Closes the output begin_capture answered and reaps its child,
      # killing it first when kill is true; an output that is not one of
      # an open begin_capture changes nothing.
      # @rbs output: IO
      # @rbs kill: bool
      def end_capture(output, kill)
        raise NotImplementedError, "ProcessPort#end_capture"
      end

      # Starts the command as a job, with no deadline and without waiting,
      # and answers the read end of its output, standard and error output
      # together, which only end_job closes, or nil when it cannot start.
      # A task reads it through the async port.
      # @rbs argv: Array[String]
      # @rbs environment: Hash[String, String]
      def begin_job(argv, environment)
        raise NotImplementedError, "ProcessPort#begin_job"
      end

      # The exit status of the job's child, 128 and the signal's number for
      # one a signal ended, or -1 while it runs or for an output that is not
      # an open job's.
      # @rbs output: IO
      def job_status(output)
        raise NotImplementedError, "ProcessPort#job_status"
      end

      # Closes the output begin_job answered and forgets the job. With
      # cancel true the child is also ended: TERM at once, KILL STOP_SECONDS
      # later if it still runs, reaped, never waiting. An output that is not
      # an open job's changes nothing.
      # @rbs output: IO
      # @rbs cancel: bool
      def end_job(output, cancel)
        raise NotImplementedError, "ProcessPort#end_job"
      end

      # Whether a program of the name would start: a name with a slash is
      # an executable file, any other name is held by an executable file in
      # a directory of the PATH that is itself absolute, so a project's own
      # program in the working directory never counts. The base answers
      # false rather than raising, as timed_out? does. Returns a bool.
      # @rbs skip
      def installed?(name)
        false
      end

      # Whether the last capture answered nil because it ran past its
      # deadline and was killed, rather than because it could not start.
      # The base answers false rather than raising, as Host#stat does
      # (spinel-notes, Known miscompilations). Returns a bool.
      # @rbs skip
      def timed_out?
        false
      end
    end
  end
end
