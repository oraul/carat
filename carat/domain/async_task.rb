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
    # which the port calls when the task is cancelled before its end, or
    # when its run raises (crashed then tells it so, and apply takes an empty
    # result). A task that cancels itself is abandoned once, at the cancel,
    # and is neither told it crashed nor applied, whatever its run does
    # next. Its owner and label name it for the port's list of running
    # tasks.
    class AsyncTask
      # Does the work and returns its result, a String.
      #: () -> String
      def run
        raise NotImplementedError, "AsyncTask#run"
      end

      # Takes the result run answered, on the editor thread.
      #: (String) -> void
      def apply(result)
        raise NotImplementedError, "AsyncTask#apply"
      end

      # Frees what the task holds outside the editor when the port cancels
      # it before its run ended, never called for a task that ended: the
      # task is not resumed again. Nothing by default.
      #: () -> void
      def abandon
      end

      # Tells the task its run raised, after abandon and before apply takes
      # an empty result, so it can say why it failed, and answers whether
      # its owner now tells the user (a plugin is told, a list shows its
      # failure): the port raises no notice for a task that did. False by
      # default, nobody told.
      #: () -> bool
      def crashed
        false
      end

      # Who the task works for: "editor" for the editor's own work, a plugin's
      # name for a plugin's task. Empty for a task that names nothing; the
      # port lists it with the label.
      #: () -> String
      def owner
        ""
      end

      # What the task does, one line a notice or a task list can show.
      # Empty for a task that names nothing.
      #: () -> String
      def label
        ""
      end

      # Whether the port's report lists the task as running: true unless it
      # is the editor's own idle work, which is never listed.
      #: () -> bool
      def listed?
        true
      end

      # Whether applying the result changed what the screen shows, so the
      # loop draws it: true unless a task knows nothing changed.
      #: () -> bool
      def redraw?
        true
      end
    end
  end
end
