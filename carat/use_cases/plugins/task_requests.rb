require_relative "../../plugin_api"
require_relative "../../ports/async_port"
require_relative "plugin_router"
require_relative "plugin_events"
require_relative "plugin_task"
require_relative "plugin_tasks"

module Carat
  module UseCases
    # The task requests of the plugin API: submitting a task, cancelling it, which the
    # async port runs apart from the keys, and delivering its result to the
    # plugin on the editor thread, at the tick that applies it, through the
    # router, with the events the plugin caused flushed after. The
    # plugin link has checked that the plugin is enabled. A task of a plugin
    # that is disabled by the time its result arrives delivers nothing.
    class TaskRequests
      SLEEP_MAX = 60_000
      NO_SLEEP = "sleep takes milliseconds, 1 to 60000"
      private_constant :SLEEP_MAX, :NO_SLEEP

      # @rbs @router: PluginRouter
      # @rbs @running: PluginTasks
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @events: PluginEvents

      #: (router: PluginRouter, running: PluginTasks, tasks: Ports::AsyncPort, events: PluginEvents) -> void
      def initialize(router:, running:, tasks:, events:)
        @router = router
        @running = running
        @tasks = tasks
        @events = events
      end

      # Submits a task of the kind for the plugin; the response's number is
      # its id.
      #: (String, String, Array[String]) -> PluginApi::Response
      def submit_task(name, kind, args)
        return PluginApi::Response.failure("No task kind #{kind}") unless kind == "sleep"
        return PluginApi::Response.failure(NO_SLEEP) unless args.length == 1 && milliseconds?(args[0])
        return PluginApi::Response.failure("Too many tasks") unless @running.room?(name)
        job = PluginTask.new(owner: name, kind: kind, milliseconds: args[0].to_i, tasks: @tasks, requests: self)
        PluginApi::Response.success("", @running.hold(job))
      end

      # Cancels the plugin's own running task, which delivers nothing.
      #: (String, Integer) -> PluginApi::Response
      def cancel_task(name, id)
        return PluginApi::Response.failure("No task #{id}") if @running.cancel(name, id) == 0
        PluginApi::Response.success("", id)
      end

      # The port applied the task's result: delivers it to its owner.
      #: (PluginTask, String) -> void
      def deliver(job, text)
        @running.release(job)
        @router.task_result(job.plugin_name, job.task_id, text)
        @events.flush
      end

      private

      # Whether the text is a number of milliseconds, 1 to SLEEP_MAX, in
      # digits alone.
      #: (String) -> bool
      def milliseconds?(text)
        return false if text.empty? || text.length > 5
        i = 0
        while i < text.length
          c = text[i]
          return false if c < "0" || c > "9"
          i += 1
        end
        n = text.to_i
        n >= 1 && n <= SLEEP_MAX
      end
    end
  end
end
