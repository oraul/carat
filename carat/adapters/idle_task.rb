require_relative "../domain/async_task"
require_relative "../domain/editor_state"
require_relative "../domain/notices"
require_relative "../domain/signature_request"
require_relative "../domain/completion_request"
require_relative "../domain/hover_request"
require_relative "../domain/definition_request"
require_relative "../ports/async_port"
require_relative "../ports/clock_port"
require_relative "../ports/language_service_port"
require_relative "../use_cases/completion/show_completion"
require_relative "../use_cases/docs/show_hover"
require_relative "../use_cases/definitions/show_definition"
require_relative "../use_cases/docs/show_signature"
require_relative "../use_cases/plugins/plugin_host"

module Carat
  module Adapters
    # The editor's idle work as one task of the async port: the language
    # services' poll, then the arrived completion, hover, definition, and
    # signature answers, the notices whose time came, and the plugins' first
    # idle, each a slice, the task parking between two so a key that arrives
    # is handled at the next pass. The controller submits it at an idle read
    # and cancels it when a key is read: a slice already started goes on to
    # its next pass while a key waits, and a task submitted while a key waits
    # starts only after the key was read. A slice is a check that does
    # nothing when there is nothing to serve, so a task cancelled midway
    # loses nothing the next one does not find again. Its result says whether
    # any slice changed the state, which asks the screen to be drawn.
    class IdleTask < Domain::AsyncTask
      # @rbs @state: Domain::EditorState
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @clock: Ports::ClockPort
      # @rbs @services: Ports::LanguageServicePort
      # @rbs @notices: Domain::Notices
      # @rbs @show_completion: UseCases::ShowCompletion
      # @rbs @completion_request: Domain::CompletionRequest
      # @rbs @show_hover: UseCases::ShowHover
      # @rbs @hover: Domain::HoverRequest
      # @rbs @definition: Domain::DefinitionRequest
      # @rbs @show_definition: UseCases::ShowDefinition
      # @rbs @show_signature: UseCases::ShowSignature
      # @rbs @signature: Domain::SignatureRequest
      # @rbs @plugins: UseCases::PluginHost
      # @rbs @served: bool
      # @rbs @done: bool
      # @rbs @steps: Integer

      # How many slices ran and parked, the last one not counted.
      attr_reader :steps #: Integer
      # Whether the task ended and its result was applied.
      attr_reader :done #: bool

      #: (state: Domain::EditorState, tasks: Ports::AsyncPort, clock: Ports::ClockPort, services: Ports::LanguageServicePort, notices: Domain::Notices, show_completion: UseCases::ShowCompletion, completion_request: Domain::CompletionRequest, show_hover: UseCases::ShowHover, hover: Domain::HoverRequest, definition: Domain::DefinitionRequest, show_definition: UseCases::ShowDefinition, show_signature: UseCases::ShowSignature, signature: Domain::SignatureRequest, plugins: UseCases::PluginHost) -> void
      def initialize(state:, tasks:, clock:, services:, notices:, show_completion:, completion_request:, show_hover:, hover:, definition:, show_definition:, show_signature:, signature:, plugins:)
        @state = state
        @tasks = tasks
        @clock = clock
        @services = services
        @notices = notices
        @show_completion = show_completion
        @show_hover = show_hover
        @completion_request = completion_request
        @hover = hover
        @definition = definition
        @show_definition = show_definition
        @show_signature = show_signature
        @signature = signature
        @plugins = plugins
        @served = false
        @done = false
        @steps = 0
      end

      #: () -> String
      def owner
        "editor"
      end

      #: () -> String
      def label
        "idle work"
      end

      # The idle work is never listed as running.
      #: () -> bool
      def listed?
        false
      end

      private

      #: (bool) -> void
      def serve(changed)
        @served = true if changed
        nil
      end

      # Parks between two slices, counted.
      #: () -> void
      def rest
        @steps += 1
        @tasks.pass
        nil
      end

      public

      # Runs the slices in order and answers "1" when one changed the state.
      # The services read and send in the first; a completion answer they
      # kept fills the popup, resolved documentation the float beside it, a
      # hover answer the documentation float, a definition answer its
      # target, and a signature answer its float; the notices whose time
      # came are dropped; and the first idle after the first frame activates
      # the plugins that declare no trigger of their own (git_signs), so
      # none of their work, git included, runs before the editor is on
      # screen.
      #: () -> String
      def run
        serve(@services.poll(@state) == true)
        rest
        request = @completion_request
        if request.arrived || request.docs.arrived
          @show_completion.call(@state, false)
          serve(true)
        end
        rest
        if @hover.arrived
          @show_hover.call(@state)
          serve(true)
        end
        rest
        if @definition.arrived
          @show_definition.call(@state)
          serve(true)
        end
        rest
        if @signature.arrived
          @show_signature.call(@state)
          serve(true)
        end
        rest
        serve(@notices.expire(@clock.now)) if @notices.count > 0
        rest
        serve(@plugins.idle)
        @served ? "1" : ""
      end

      # The task ended without a cancel: nothing to take from the result, its
      # changes were made as the slices ran.
      #: (String) -> void
      def apply(result)
        @done = true
      end

      # Whether a slice changed the state since the last take_served, so the
      # port draws the screen when the task ends.
      #: () -> bool
      def redraw?
        @served
      end

      # Returns whether a slice changed the state since the last call, and
      # clears it, so the loop draws what the slices changed.
      #: () -> bool
      def take_served
        taken = @served
        @served = false
        taken
      end
    end
  end
end
