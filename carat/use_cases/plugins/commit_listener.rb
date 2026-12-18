require_relative "../../domain/job_listener"
require_relative "../../domain/control_text"
require_relative "../../domain/editor_state"
require_relative "plugin_router"
require_relative "plugin_events"

module Carat
  module UseCases
    # What owns a git job the host runs for a plugin, the commit, the push,
    # or the pull, under the label it was given ("git commit"): it shows each
    # line of the job's output in the message row as untrusted text (the
    # escape sequences and controls dropped, cut to LINE_BYTES), keeps the
    # last one, and when the job ends shows its exit status with that line,
    # an error for a status that is not 0, then tells the plugin that
    # submitted it, once, as a task result with the job's id, so its panel
    # can read the list again; for the push and the pull it also queues the
    # git_change event, so the plugins that show the repository's state ask
    # git again. Both calls arrive on the editor thread.
    class CommitListener < Domain::JobListener
      LINE_BYTES = 200
      private_constant :LINE_BYTES

      # @rbs @state: Domain::EditorState
      # @rbs @router: PluginRouter
      # @rbs @events: PluginEvents
      # @rbs @owner: String
      # @rbs @label: String
      # @rbs @refresh: bool
      # @rbs @last: String
      # @rbs @done: bool
      # @rbs @job_id: Integer

      #: (state: Domain::EditorState, router: PluginRouter, events: PluginEvents, owner: String, label: String, refresh: bool) -> void
      def initialize(state:, router:, events:, owner:, label:, refresh:)
        @state = state
        @router = router
        @events = events
        @owner = owner
        @label = label
        @refresh = refresh
        @last = ""
        @done = false
        @job_id = 0
      end

      # Whether the job ended.
      #: () -> bool
      def done?
        @done
      end

      # The job was submitted under the id the port gave it, given once.
      #: (Integer) -> void
      def numbered(id)
        @job_id = id
        nil
      end

      # Whether the job is the one of the id that the plugin of that name
      # submitted, and still runs.
      #: (Integer, String) -> bool
      def runs?(id, name)
        !@done && @job_id == id && @owner == name
      end

      # The job was cancelled: it ends here, and its listener hears nothing
      # more.
      #: () -> void
      def stop
        @done = true
      end

      # Shows the line, cleaned.
      # @rbs text: String
      def line(text)
        shown = Domain::ControlText.plain(text, LINE_BYTES).strip
        return if shown.empty?
        @last = shown
        @state.show("#{@label}: #{shown}", false)
      end

      # Shows how the job ended and tells the plugin.
      # @rbs status: Integer
      # @rbs failure: String
      def ended(status, failure)
        @done = true
        reason = failure.empty? && status == 0 ? "" : (failure.empty? ? "#{@label} failed with status #{status}" : "#{@label}: #{failure}")
        tail = @last.empty? ? "" : ": #{@last}"
        @state.show(reason.empty? ? "#{@label} done#{tail}" : "#{reason}#{tail}", !reason.empty?)
        @router.task_result(@owner, @job_id, "", reason)
        @events.repository_changed if @refresh
        @events.flush
      end
    end
  end
end
