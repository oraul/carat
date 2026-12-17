require_relative "../../domain/async_task"
require_relative "../../ports/async_port"
require_relative "program_read"
require_relative "task_requests"

module Carat
  module UseCases
    # One task a plugin submitted, for the async port to run apart from the
    # keys: its owner (the plugin's name), its kind and its arguments, the
    # id the port gave it, and the port its run parks on. The kinds are
    # "sleep", which waits the milliseconds its argument names and answers
    # no text, and "program", which runs its words through ProgramRead and
    # answers the output, or no text with failure saying why. When the port
    # applies the result, on the editor thread, the task hands it to the
    # requests, which deliver it to the owner.
    class PluginTask < Domain::AsyncTask
      attr_reader :plugin_name #: String
      attr_reader :kind #: String
      attr_reader :milliseconds #: Integer
      attr_accessor :task_id #: Integer
      # Why the task failed, "" when it did not; set by run.
      attr_reader :failure #: String

      # @rbs @label: String
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @requests: TaskRequests
      # @rbs @read: ProgramRead
      # @rbs @argv: Array[String]
      # @rbs @environment: Hash[String, String]

      #: (owner: String, label: String, kind: String, milliseconds: Integer, argv: Array[String], environment: Hash[String, String], tasks: Ports::AsyncPort, read: ProgramRead, requests: TaskRequests) -> void
      def initialize(owner:, label:, kind:, milliseconds:, argv:, environment:, tasks:, read:, requests:)
        @plugin_name = owner
        @label = label
        @kind = kind
        @milliseconds = milliseconds
        @argv = argv
        @environment = environment
        @tasks = tasks
        @read = read
        @requests = requests
        @task_id = 0
        @failure = ""
      end

      # The plugin's name.
      #: () -> String
      def owner
        @plugin_name
      end

      # What the task is called in the port's list.
      #: () -> String
      def label
        @label
      end

      # Waits the milliseconds, parked, and answers no text; or reads the
      # program's output.
      #: () -> String
      def run
        return program if @kind == "program"
        @tasks.sleep(@milliseconds / 1000.0)
        ""
      end

      #: (String) -> void
      def apply(result)
        @requests.deliver(self, result)
      end

      # Kills and reaps a program's child when the task is cancelled.
      #: () -> void
      def abandon
        @read.abandon
      end

      # The run raised: the plugin is told the task failed, so the user
      # needs no notice from the port: true.
      #: () -> bool
      def crashed
        @failure = "the task failed"
        true
      end

      private

      # Reads the program, noting why it failed.
      #: () -> String
      def program
        text = @read.read(@argv, @environment)
        @failure = @read.failure
        text
      end
    end
  end
end
