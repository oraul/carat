module Carat
  module Domain
    # One piece of work that waits, for the async port to run apart from the
    # keys: run does the work, parking at the port's waits (pass,
    # wait_readable, read_all, sleep) and never making a blocking call
    # itself, and answers its result as text; apply takes that result on the
    # editor thread, once, and is never called for a task that was
    # cancelled. A use case or a plugin subclasses it and keeps what it needs
    # in its own instance variables, the port among them. A task that holds
    # something outside the editor, a child process, frees it in abandon,
    # which the port calls when the task is cancelled before its end.
    class AsyncTask
      # Does the work and returns its result, a String.
      # @rbs skip
      def run
        raise NotImplementedError, "AsyncTask#run"
      end

      # Takes the result run answered, on the editor thread.
      # @rbs result: String
      def apply(result)
        raise NotImplementedError, "AsyncTask#apply"
      end

      # Frees what the task holds outside the editor when the port cancels
      # it before its run ended, never called for a task that ended: the
      # task is not resumed again. Nothing by default.
      #: () -> void
      def abandon
      end

      # Whether applying the result changed what the screen shows, so the
      # loop draws it: true unless a task knows nothing changed.
      # @rbs skip
      def redraw?
        true
      end
    end
  end
end
