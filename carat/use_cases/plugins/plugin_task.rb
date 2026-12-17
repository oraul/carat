require_relative "../../domain/async_task"
require_relative "../../ports/async_port"
require_relative "plugin_router"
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
      # @rbs @plugin_name: String
      # @rbs @kind: String
      # @rbs @milliseconds: Integer
      # @rbs @task_id: Integer
      # @rbs @failure: String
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

      # Whether the plugin of that name submitted the task.
      #: (String) -> bool
      def owned_by?(name)
        @plugin_name == name
      end

      # Whether the task is the plugin's own, under the id.
      #: (Integer, String) -> bool
      def matches?(id, name)
        @task_id == id && @plugin_name == name
      end

      # The task was submitted under the id: its result is told under it.
      #: (Integer) -> void
      def numbered(id)
        @task_id = id
        nil
      end

      # Cancels the task on the port, under the id it was given.
      #: (Ports::AsyncPort) -> void
      def cancelled_on(port)
        port.cancel(@task_id)
        nil
      end

      # Tells the plugin that submitted the task how it ended, with the
      # text it answered, or why it failed.
      #: (PluginRouter, String) -> void
      def report_to(router, text)
        router.task_result(@plugin_name, @task_id, text, @failure)
        nil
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

      # Reads the program, noting in @failure why it failed, "" when it did
      # not.
      #: () -> String
      def program
        answer = @read.read(@argv, @environment)
        @failure = answer.failure
        answer.text
      end
    end
  end
end
