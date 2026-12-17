require_relative "../ports/terminal_port"
require_relative "../ports/clock_port"
require_relative "../domain/editor_state"
require_relative "../domain/input_state"
require_relative "../domain/key"
require_relative "../domain/start_screen"
require_relative "../domain/notices"
require_relative "../domain/control_text"
require_relative "../domain/message_history"
require_relative "../domain/status_slots"
require_relative "../use_cases/handle_key"
require_relative "../use_cases/completion/show_completion"
require_relative "../use_cases/docs/show_hover"
require_relative "../use_cases/definitions/show_definition"
require_relative "../use_cases/docs/show_signature"
require_relative "../use_cases/discovery/show_key_hints"
require_relative "../domain/signature_request"
require_relative "../domain/completion_request"
require_relative "../domain/hover_request"
require_relative "../use_cases/plugins/plugin_host"
require_relative "key_decoder"
require_relative "idle_task"

module Carat
  module Adapters
    # Owns the key-to-use-case path: reads bytes from the terminal with a
    # timeout, decodes them, feeds each key through HandleKey, and resolves
    # the escape and timeoutlen waits with the clock. Keys HandleKey keeps
    # :pending get a deadline of timeoutlen; keys it keeps :waiting get
    # none and wait for the next key however long it takes. While the
    # start screen animates, a read waits no longer than its next frame,
    # and a read that times out advances it; any key read dismisses it and
    # is handled as usual. While the language services wait (a wanted
    # completion or a request in flight) a read waits at most
    # SERVICE_TIMEOUT, so an answer arriving between two keys is read and
    # shown before the next one; so is a signature answer, in its float.
    # While a notification shows, a read waits no longer than the next one
    # leaves, and a read that times out drops those whose time has come.
    # Keys HandleKey keeps :waiting arm the key hints: once
    # keyhints.delay passes with the keys still pending, a read that times
    # out shows them through ShowKeyHints. Keys kept :pending get none, as
    # timeoutlen resolves them. Keys kept :expiring get both: the hints
    # open at keyhints.delay when that comes before timeoutlen, and then
    # the keys wait as :waiting ones do, else timeoutlen resolves them.
    # The clock is read for the hints only after a :waiting or :expiring
    # key, as for timeoutlen after a :pending or :expiring one. The status
    # slots' progress clock moves at every turn (StatusSlots#advance), and a
    # read waits no longer than the next spinner frame or the end of a
    # shown segment's hold.
    class InputController
      ESCAPE_TIMEOUT = 0.05
      IDLE_TIMEOUT = 0.25
      SERVICE_TIMEOUT = 0.02
      # The most bytes of a failure's notification.
      FAILURE_NOTICE_LIMIT = 200

      attr_reader :terminal #: Ports::TerminalPort
      attr_reader :clock #: Ports::ClockPort
      attr_reader :handle_key #: UseCases::HandleKey
      attr_reader :input #: Domain::InputState
      attr_reader :start_screen #: Domain::StartScreen
      attr_reader :services #: Ports::LanguageServicePort
      attr_reader :notices #: Domain::Notices
      attr_reader :show_completion #: UseCases::ShowCompletion
      attr_reader :show_hover #: UseCases::ShowHover
      attr_reader :completion_request #: Domain::CompletionRequest
      attr_reader :hover #: Domain::HoverRequest
      attr_reader :show_definition #: UseCases::ShowDefinition
      attr_reader :show_signature #: UseCases::ShowSignature
      attr_reader :signature #: Domain::SignatureRequest
      attr_reader :show_key_hints #: UseCases::ShowKeyHints
      attr_reader :plugins #: UseCases::PluginHost
      attr_reader :tasks #: Ports::AsyncPort
      attr_reader :slots #: Domain::StatusSlots

      # @rbs @decoder: KeyDecoder
      # @rbs @wait_until: Float
      # @rbs @deadline: bool
      # @rbs @hint_at: Float
      # @rbs @hinting: bool
      # @rbs @escape_at: Float
      # @rbs @idle: IdleTask?
      # @rbs @idle_id: Integer
      # @rbs @reported: String
      # @rbs @failure_told: bool
      # @rbs @failure_text: String

      #: (terminal: Ports::TerminalPort, clock: Ports::ClockPort, decoder: KeyDecoder, handle_key: UseCases::HandleKey, input: Domain::InputState, start_screen: Domain::StartScreen, services: Ports::LanguageServicePort, show_completion: UseCases::ShowCompletion, completion_request: Domain::CompletionRequest, show_hover: UseCases::ShowHover, hover: Domain::HoverRequest, show_definition: UseCases::ShowDefinition, show_signature: UseCases::ShowSignature, signature: Domain::SignatureRequest, show_key_hints: UseCases::ShowKeyHints, notices: Domain::Notices, plugins: UseCases::PluginHost, tasks: Ports::AsyncPort, slots: Domain::StatusSlots) -> void
      def initialize(terminal:, clock:, decoder:, handle_key:, input:, start_screen:, services:, show_completion:, completion_request:, show_hover:, hover:, show_definition:, show_signature:, signature:, show_key_hints:, notices:, plugins:, tasks:, slots:)
        @tasks = tasks
        @slots = slots
        @plugins = plugins
        @notices = notices
        @show_key_hints = show_key_hints
        @show_signature = show_signature
        @signature = signature
        @services = services
        @show_hover = show_hover
        @completion_request = completion_request
        @hover = hover
        @show_definition = show_definition
        @show_completion = show_completion
        @terminal = terminal
        @clock = clock
        @decoder = decoder
        @handle_key = handle_key
        @input = input
        @start_screen = start_screen
        @wait_until = 0.0
        @deadline = false
        @hint_at = 0.0
        @hinting = false
        @escape_at = 0.0
        @idle = nil
        @idle_id = 0
        @reported = terminal.background
        @failure_told = false
        @failure_text = ""
      end

      # One turn of the loop: the async port's tick in place of the wait, then
      # one read and everything it unlocks. Returns true when the state may
      # have changed and the screen should be redrawn, as when the read took
      # in the terminal's answer to the background query, which the screen
      # presenter draws in the next frame.
      #: (Domain::EditorState) -> bool
      def pump(state)
        changed = turn(state)
        told = tell_failure
        changed || told
      end

      # The tasks were opened (:tasks): the next failure is told again.
      #: () -> void
      def tasks_opened
        @failure_told = false
        nil
      end

      #: () -> KeyDecoder
      def decoder
        @decoder
      end

      # The idle task last submitted and not dropped, or nil.
      #: () -> IdleTask?
      def idle
        @idle
      end

      private

      # Raises one error notification for the failure the port took: at
      # most one until the tasks are opened, and never the text just told.
      # True when it raised one. A turn with no failure allocates nothing.
      #: () -> bool
      def tell_failure
        text = @tasks.take_failure
        return false if text.empty?
        return false if @failure_told || text == @failure_text
        @failure_told = true
        @failure_text = text
        @notices.add(Domain::ControlText.line(text, FAILURE_NOTICE_LIMIT), Domain::MessageHistory::ERROR, @clock.now)
        true
      end

      #: (Domain::EditorState) -> bool
      def turn(state)
        wait = @tasks.tick(next_timeout(state)).to_f
        applied = @tasks.take_applied
        applied = take_idle || applied
        applied = @slots.advance(@clock.now, state.options.reducedmotion) || applied
        bytes = @terminal.read_key(wait)
        reported = @terminal.background
        if reported != @reported
          @reported = reported
          applied = true
        end
        drop_idle unless bytes.nil?
        if bytes.nil?
          if @decoder.pending?
            # The tick may end early (a task is ready, a timer is due) and
            # the read after it waits for nothing: the byte is the Escape
            # key only once ESCAPE_TIMEOUT has passed since it was read.
            return applied if @clock.now < @escape_at
            return handle(state, @decoder.flush) || applied
          end
          if @deadline && @input.pending? && @clock.now >= @wait_until
            @handle_key.call(state, Domain::Key::TIMEOUT)
            return true
          end
          if @hinting && @input.pending? && @clock.now >= @hint_at
            @hinting = false
            @deadline = false
            @show_key_hints.call(state)
            return true
          end
          # Idle: the editor's idle work (the language services' poll, the
          # answers they kept, the notices, the plugins' first idle) runs as
          # a task of the async port, in slices between keys, never while a
          # key waits.
          served = idle_work(state)
          return tick || served || applied
        end
        start = @start_screen
        shown = start.showing
        start.dismiss
        take_bytes(state, bytes.to_s) || shown || applied
      end

      #: (Domain::EditorState) -> Float
      def next_timeout(state)
        if @decoder.pending?
          left = @escape_at - @clock.now
          return left > 0.0 ? left : 0.0
        end
        if (@deadline || @hinting) && @input.pending?
          due = @deadline ? @wait_until : @hint_at
          due = @hint_at if @hinting && @hint_at < due
          remaining = due - @clock.now
          return remaining > 0.0 ? remaining : 0.0
        end
        if @start_screen.animating?
          frame = @start_screen.wait(@clock.now)
          return frame if frame < IDLE_TIMEOUT
        end
        wait = IDLE_TIMEOUT
        if @notices.count > 0
          due = @notices.wait(@clock.now)
          wait = due if due < wait
        end
        due = @slots.progress_wake(@clock.now, state.options.reducedmotion)
        wait = due if due > 0.0 && due < wait
        return SERVICE_TIMEOUT if @services.waiting? && SERVICE_TIMEOUT < wait
        wait
      end

      # At an idle read: submits the idle task when none runs and ticks the
      # port with no wait, so it takes its first slice at once, and a port
      # that runs a task to its end (the manual double) serves in the same
      # read; the later slices of the fiber runner run at the next ticks.
      # True when a slice changed the state.
      #: (Domain::EditorState) -> bool
      def idle_work(state)
        current = @idle
        changed = false
        if current.nil? || current.done
          current = IdleTask.new(state: state, tasks: @tasks, clock: @clock, services: @services, notices: @notices, show_completion: @show_completion, completion_request: @completion_request, show_hover: @show_hover, hover: @hover, show_definition: @show_definition, show_signature: @show_signature, signature: @signature, plugins: @plugins)
          @idle = current
          @idle_id = submit(current)
          @tasks.tick(0.0)
          changed = @tasks.take_applied
        end
        take_idle || changed
      end

      # Hands the job to the port as the base type: the port's entry takes the
      # class of its call's argument (docs/spinel-notes.md), and a double or
      # another caller passes another subclass.
      #: (Domain::AsyncTask) -> Integer
      def submit(job)
        @tasks.submit(job)
      end

      # Whether the idle task's slices changed the state since the last call.
      #: () -> bool
      def take_idle
        current = @idle
        return false if current.nil?
        current.take_served
      end

      # A key was read: the idle task, if it still runs, is cancelled and
      # forgotten, and the next idle read starts it again.
      #: () -> void
      def drop_idle
        current = @idle
        return if current.nil?
        @tasks.cancel(@idle_id) unless current.done
        @idle = nil
      end

      # Moves the start screen to the frame of the clock when its next one
      # is due; true when it moved and the screen should be redrawn.
      #: () -> bool
      def tick
        @start_screen.advance(@clock.now)
      end

      # Decodes the bytes and handles the keys; what stays pending waits
      # ESCAPE_TIMEOUT from now for the rest of its sequence.
      #: (Domain::EditorState, String) -> bool
      def take_bytes(state, bytes)
        handled = handle(state, @decoder.feed(bytes))
        @escape_at = @clock.now + ESCAPE_TIMEOUT if @decoder.pending?
        handled
      end

      #: (Domain::EditorState, Array[Integer]) -> bool
      def handle(state, codes)
        return false if codes.empty?
        i = 0
        while i < codes.length
          result = @handle_key.call(state, codes[i])
          @deadline = result == :pending || result == :expiring
          @wait_until = @clock.now + state.options.timeoutlen / 1000.0 if @deadline
          @hinting = (result == :waiting || result == :expiring) && state.options.keyhints_delay > 0
          @hint_at = @clock.now + state.options.keyhints_delay / 1000.0 if @hinting
          i += 1
        end
        @handle_key.call(state, Domain::Key::PASTE_END)
        true
      end
    end
  end
end
