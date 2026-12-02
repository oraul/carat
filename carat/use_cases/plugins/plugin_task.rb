require_relative "../../domain/async_task"
require_relative "../../ports/async_port"
require_relative "task_requests"

module Carat
  module UseCases
    # One task a plugin submitted, for the async port to run apart from the
    # keys: its owner (the plugin's name), its kind and its arguments, the
    # id the port gave it, and the port its run parks on. The only kind is
    # "sleep", which waits the milliseconds its argument names and answers
    # no text. When the port applies the result, on the editor thread, the
    # task hands it to the requests, which deliver it to the owner.
    class PluginTask < Domain::AsyncTask
      attr_reader :plugin_name #: String
      attr_reader :kind #: String
      attr_reader :milliseconds #: Integer
      attr_accessor :task_id #: Integer

      # @rbs @tasks: Ports::AsyncPort
      # @rbs @requests: TaskRequests

      #: (owner: String, kind: String, milliseconds: Integer, tasks: Ports::AsyncPort, requests: TaskRequests) -> void
      def initialize(owner:, kind:, milliseconds:, tasks:, requests:)
        @plugin_name = owner
        @kind = kind
        @milliseconds = milliseconds
        @tasks = tasks
        @requests = requests
        @task_id = 0
      end

      # Waits the milliseconds, parked, and answers no text.
      # @rbs skip
      def run
        @tasks.sleep(@milliseconds / 1000.0)
        ""
      end

      # @rbs result: String
      def apply(result)
        @requests.deliver(self, result)
      end
    end
  end
end
