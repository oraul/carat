require_relative "../../domain/container_listener"
require_relative "../../domain/container"
require_relative "../../ports/async_port"
require_relative "plugin_router"
require_relative "plugin_events"
require_relative "container_log_view"

module Carat
  module UseCases
    # What owns one container request a plugin made: it hears the port's
    # answer on the editor thread, keeps each container of a list as a line
    # of four tab-separated fields (a tab or a line break inside a field
    # made a space, the rest left as the tool answered it), and when the
    # request is done tells the plugin that made it, once, as a task result
    # of the request's id, the lines as its text or the reason as its
    # failure, with the events the plugin caused flushed after. A request the
    # port refuses is done before it has an id: the listener keeps the
    # reason for the response and tells the plugin nothing. A cancelled
    # request tells nothing more. Each container of a list also has its
    # name and state kept for its id in the ContainerNames the requests share.
    class ContainerAnswer < Domain::ContainerListener
      # @rbs @router: PluginRouter
      # @rbs @events: PluginEvents
      # @rbs @names: ContainerLogView::ContainerNames
      # @rbs @owner: String
      # @rbs @text: String
      # @rbs @failure: String
      # @rbs @armed: bool
      # @rbs @done: bool
      # @rbs @job_id: Integer

      #: (router: PluginRouter, events: PluginEvents, names: ContainerLogView::ContainerNames, owner: String) -> void
      def initialize(router:, events:, names:, owner:)
        @router = router
        @events = events
        @names = names
        @owner = owner
        @text = +""
        @failure = ""
        @armed = false
        @done = false
        @job_id = 0
      end

      # The request was submitted under the id: from now on an answer is
      # the plugin's to hear.
      #: (Integer) -> void
      def arm(id)
        @job_id = id
        @armed = true
      end

      # Why the port refused the request, "" when it did not.
      #: () -> String
      def failure
        @failure
      end

      # Whether the request ended or was cancelled.
      #: () -> bool
      def done?
        @done
      end

      # Whether the plugin of that name made the request.
      #: (String) -> bool
      def owned_by?(name)
        @owner == name
      end

      # Whether the request is the one of the id that the plugin of that
      # name made, and is still in flight.
      #: (Integer, String) -> bool
      def runs?(id, name)
        !@done && @job_id == id && @owner == name
      end

      # Cancels the request's job on the port, under the id it was given.
      #: (Ports::AsyncPort) -> void
      def cancel_on(tasks)
        tasks.cancel(@job_id)
        nil
      end

      # The request was cancelled: it ends here and tells nothing.
      #: () -> void
      def stop
        @done = true
      end

      # @rbs container: Domain::Container
      def found(container)
        return if @done
        @names.note(container.id, container.name, container.state)
        @text << plain(container.id) << "\t" << plain(container.name) << "\t" << plain(container.image) << "\t" << plain(container.state) << "\n"
      end

      # @rbs failure: String
      def done(failure)
        return if @done
        @failure = failure
        return unless @armed
        @done = true
        @router.task_result(@owner, @job_id, @text, failure)
        @events.flush
      end

      private

      # The field with each tab and line break a space.
      #: (String) -> String
      def plain(field)
        return field unless field.include?("\t") || field.include?("\n") || field.include?("\r")
        field.tr("\t\n\r", "   ")
      end
    end
  end
end
