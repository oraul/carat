require_relative "../../domain/job_listener"
require_relative "../../domain/control_text"
require_relative "../../domain/editor_state"
require_relative "plugin_router"
require_relative "plugin_events"

module Carat
  module UseCases
    # What owns the commit job the host runs for a plugin: it shows each
    # line of the job's output in the message row as untrusted text (the
    # escape sequences and controls dropped, cut to LINE_BYTES), keeps the
    # last one, and when the job ends shows its exit status with that line,
    # an error for a status that is not 0, then tells the plugin that
    # submitted it, once, as a task result with the job's id, so its panel
    # can read the list again. Both calls arrive on the editor thread.
    class CommitListener < Domain::JobListener
      LINE_BYTES = 200
      private_constant :LINE_BYTES

      # @rbs @state: Domain::EditorState
      # @rbs @router: PluginRouter
      # @rbs @events: PluginEvents
      # @rbs @owner: String
      # @rbs @last: String
      # @rbs @done: bool

      # The id the port gave the job, set once it is submitted.
      attr_accessor :job_id #: Integer

      #: (state: Domain::EditorState, router: PluginRouter, events: PluginEvents, owner: String) -> void
      def initialize(state:, router:, events:, owner:)
        @state = state
        @router = router
        @events = events
        @owner = owner
        @last = ""
        @done = false
        @job_id = 0
      end

      # Whether the job ended.
      #: () -> bool
      def done?
        @done
      end

      # Shows the line, cleaned.
      # @rbs text: String
      def line(text)
        shown = Domain::ControlText.plain(text, LINE_BYTES).strip
        return if shown.empty?
        @last = shown
        @state.show("git commit: #{shown}", false)
      end

      # Shows how the job ended and tells the plugin.
      # @rbs status: Integer
      # @rbs failure: String
      def ended(status, failure)
        @done = true
        reason = failure.empty? && status == 0 ? "" : (failure.empty? ? "git commit failed with status #{status}" : "git commit: #{failure}")
        tail = @last.empty? ? "" : ": #{@last}"
        @state.show(reason.empty? ? "git commit done#{tail}" : "#{reason}#{tail}", !reason.empty?)
        @router.task_result(@owner, @job_id, "", reason)
        @events.flush
      end
    end
  end
end
