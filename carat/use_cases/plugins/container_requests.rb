require_relative "../../plugin_api"
require_relative "../../ports/async_port"
require_relative "../../ports/container_port"
require_relative "../../domain/container_listener"
require_relative "plugin_router"
require_relative "plugin_events"
require_relative "container_answer"

module Carat
  module UseCases
    # The container requests of the plugin API: list_containers and
    # control_container, which take a verb and an id and nothing else, so a
    # plugin names no program, option, or argument list: the port builds
    # them, and refuses an id that is not 12 to 64 hexadecimal digits. Each
    # request is a task of the container port, answered to a ContainerAnswer
    # that delivers the result to the plugin on the editor thread; the
    # response's number is the port's task id, which cancel_task cancels on
    # the async port. A plugin holds at most MAX_PER_PLUGIN requests in
    # flight, as it holds that many tasks. The plugin link has checked that
    # the plugin is enabled.
    class ContainerRequests
      VERBS = ["start", "stop", "restart"]
      MAX_PER_PLUGIN = 16
      REFUSED = "The container request was refused"
      private_constant :VERBS, :MAX_PER_PLUGIN, :REFUSED

      # @rbs @router: PluginRouter
      # @rbs @events: PluginEvents
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @containers: Ports::ContainerPort
      # @rbs @running: Array[ContainerAnswer]
      # @rbs @asked: Domain::ContainerListener?

      #: (router: PluginRouter, events: PluginEvents, tasks: Ports::AsyncPort, containers: Ports::ContainerPort) -> void
      def initialize(router:, events:, tasks:, containers:)
        @router = router
        @events = events
        @tasks = tasks
        @containers = containers
        @running = []
        @asked = nil
      end

      # Asks the port for the list on the plugin's behalf; the response's
      # number is the task's id.
      #: (String) -> PluginApi::Response
      def list_containers(name)
        return PluginApi::Response.failure(PluginApi::TASKS_FULL) unless room?(name)
        answer = ContainerAnswer.new(router: @router, events: @events, owner: name)
        submitted(answer, @containers.list(as_listener(answer)))
      end

      # Asks the port to start, stop, or restart the container of the id.
      #: (String, String, String) -> PluginApi::Response
      def control_container(name, verb, id)
        return PluginApi::Response.failure("No container verb #{verb}") unless VERBS.include?(verb)
        return PluginApi::Response.failure(PluginApi::TASKS_FULL) unless room?(name)
        answer = ContainerAnswer.new(router: @router, events: @events, owner: name)
        task = 0
        if verb == "start"
          task = @containers.start(id.dup, as_listener(answer))
        elsif verb == "stop"
          task = @containers.stop(id.dup, as_listener(answer))
        else
          task = @containers.restart(id.dup, as_listener(answer))
        end
        submitted(answer, task)
      end

      # Whether the id is a container request of the plugin in flight.
      #: (String, Integer) -> bool
      def owns?(name, id)
        !find(name, id).nil?
      end

      # Cancels the plugin's own request with the id on the async port: it
      # tells nothing more. Failed with "No task N" for any other id.
      #: (String, Integer) -> PluginApi::Response
      def cancel(name, id)
        answer = find(name, id)
        return PluginApi::Response.failure("No task #{id}") if answer.nil?
        @tasks.cancel(id)
        answer.stop
        prune
        PluginApi::Response.success("", id)
      end

      private

      # The answer typed as the port's listener: a value passed to the port
      # takes its own class in the double's entry otherwise, and the
      # dispatch casts it to the base (docs/spinel-notes.md, Open, f34005bf),
      # so it goes through a member declared as the base.
      #: (ContainerAnswer) -> Domain::ContainerListener
      def as_listener(answer)
        @asked = answer
        asked = @asked
        asked.nil? ? Domain::ContainerListener.new : asked
      end

      # The response of a request the port took or refused.
      #: (ContainerAnswer, Integer) -> PluginApi::Response
      def submitted(answer, task)
        if task <= 0
          why = answer.failure
          return PluginApi::Response.failure(why.empty? ? REFUSED : why)
        end
        answer.arm(task)
        @running << answer
        PluginApi::Response.success("", task)
      end

      # The plugin's request in flight with the id, nil when there is none.
      #: (String, Integer) -> ContainerAnswer?
      def find(name, id)
        i = 0
        while i < @running.length
          answer = @running[i]
          return answer if answer.job_id == id && !answer.done? && answer.owned_by?(name)
          i += 1
        end
        nil
      end

      # Whether the plugin may make another request.
      #: (String) -> bool
      def room?(name)
        prune
        held = 0
        i = 0
        while i < @running.length
          held += 1 if @running[i].owned_by?(name)
          i += 1
        end
        held < MAX_PER_PLUGIN
      end

      # Forgets the requests that ended.
      #: () -> void
      def prune
        kept = []
        i = 0
        while i < @running.length
          kept << @running[i] unless @running[i].done?
          i += 1
        end
        @running = kept
        nil
      end
    end
  end
end
