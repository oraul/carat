require_relative "../domain/editor_state"
require_relative "../domain/input_state"
require_relative "../domain/keymap"
require_relative "../domain/key"
require_relative "../domain/key_notation"
require_relative "../domain/command"
require_relative "../domain/command_grammar"
require_relative "../domain/search_prompt"
require_relative "../domain/completion_menu"
require_relative "outcome"
require_relative "concerns/reporting"
require_relative "actions/action_table"
require_relative "dispatcher"
require_relative "insert_text"
require_relative "paste_text"
require_relative "completion/show_completion"
require_relative "completion/close_completion"
require_relative "edit_command_line"
require_relative "plugins/plugin_host"
require_relative "arrange_view"
require_relative "search/open_search_prompt"
require_relative "docs/follow_hover"
require_relative "definitions/follow_definition"
require_relative "../domain/definition_request"
require_relative "docs/request_signature"
require_relative "docs/follow_signature"
require_relative "discovery/hide_key_hints"
require_relative "discovery/follow_palette"
require_relative "close_cmdline_menu"
require_relative "../domain/cmdline_menu"
require_relative "../domain/palette"
require_relative "../domain/plugin_ui"
require_relative "../domain/mode"

module Carat
  module UseCases
    # The central use case: feeds one key through the current mode's keymap
    # and, in normal, operator-pending, and the visual modes, through the
    # command grammar, dispatching the command when it completes; in a
    # visual mode an operator completes at once and the mode stays until
    # the command ends it. Returns :handled, :pending when the keymap waits
    # for more keys until timeoutlen (keys that are bound and begin a longer
    # binding, or any prefix in insert and command-line modes), :waiting
    # when it waits with no time limit (keys that only begin a binding of
    # a shipped default or a plugin, in the grammar modes, as Neovim's
    # built-in commands wait), or :expiring when it waits until timeoutlen
    # unless the key hints open first, which then wait for the next key
    # (keys that only begin bindings of the user's or a project's
    # configuration, in the grammar modes).
    # A remap sequence is queued in front of the keys still to handle, so
    # replay is a loop, not a recursion; one key may cause at most
    # MAX_REPLAYS remaps before E223 stops it. A key is looked up first in
    # the keymap of a scratch buffer the current window shows, then in the
    # mode's keymap. The grammar reads each action with the kind of its
    # handler in the action table. After every key the plugin host
    # observes the state and delivers the events the key caused.
    # ArrangeView lays out the windows again before every further key taken
    # from the queue and after the plugins observed the state, so the next
    # key sees current geometry. It owns the input state: the keys
    # the keymap waits on and the grammar. A key arriving while a message
    # of several lines shows dismisses it; Enter and Space do nothing
    # else, as at Neovim's hit-enter prompt. A search action makes the
    # grammar wait for a pattern: OpenSearchPrompt opens the command line,
    # and once a command-line action closed the prompt the text entered
    # completes the command, which is dispatched, or the command is dropped
    # when the prompt was cancelled. While the completion popup shows in
    # insert mode, a key is looked up first in the completion keymap
    # layer; a typed character and, while the popup shows, every key end
    # in ShowCompletion, which opens, filters, or closes the popup. While
    # a documentation float shows, every key ends in FollowHover, which
    # closes it when the cursor moved; with none, one comparison; the
    # definition peek float and pick list end in FollowDefinition
    # alike. A typed `(` or `,` in insert mode ends in RequestSignature,
    # and while a call is followed every key ends in FollowSignature,
    # which asks again as the cursor moves through the call and closes
    # the signature float outside it; with none, one comparison. A key
    # arriving while the key hints show closes them first, through
    # HideKeyHints, which does nothing when none show. While the command
    # palette follows, every key ends in FollowPalette, which filters and
    # shows its list or closes it; an action its Enter chose is then dispatched
    # with no keys, as if its key had been pressed. While a plugin's
    # live prompt is open its keymap answers first on the command line
    # and every key ends in PluginHost#follow_prompt, which reports a
    # changed text; with none, one comparison. While the completion menu
    # of the `:` prompt shows, a key that left the line other than <Tab>
    # left it (CmdlineMenu#current?) closes it through CloseCmdlineMenu;
    # with none, one comparison.
    class HandleKey
      include Reporting

      MAX_REPLAYS = 100
      private_constant :MAX_REPLAYS

      attr_reader :keymap #: Domain::Keymap
      attr_reader :input #: Domain::InputState
      attr_reader :completion #: Domain::CompletionMenu
      attr_reader :show_completion #: ShowCompletion
      attr_reader :plugins #: PluginHost
      attr_reader :arrange_view #: ArrangeView
      attr_reader :search_prompt #: Domain::SearchPrompt
      attr_reader :open_search_prompt #: OpenSearchPrompt
      attr_reader :follow_hover #: FollowHover
      attr_reader :hover #: Domain::HoverRequest
      attr_reader :definition #: Domain::DefinitionRequest
      attr_reader :follow_definition #: FollowDefinition
      attr_reader :request_signature #: RequestSignature
      attr_reader :follow_signature #: FollowSignature
      attr_reader :signature #: Domain::SignatureRequest
      attr_reader :actions #: ActionTable
      attr_reader :dispatcher #: Dispatcher
      attr_reader :insert_text #: InsertText
      attr_reader :command_line #: EditCommandLine
      attr_reader :hide_key_hints #: HideKeyHints
      attr_reader :palette #: Domain::Palette
      attr_reader :follow_palette #: FollowPalette
      attr_reader :cmdline_menu #: Domain::CmdlineMenu
      attr_reader :close_cmdline_menu #: CloseCmdlineMenu
      attr_reader :plugin_ui #: Domain::PluginUi
      attr_reader :paste_text #: PasteText

      # @rbs @close_completion: CloseCompletion
      # @rbs @replays: Integer
      # @rbs @refreshed: bool
      # @rbs @pasted: String

      #: (keymap: Domain::Keymap, input: Domain::InputState, actions: ActionTable, dispatcher: Dispatcher, insert_text: InsertText, command_line: EditCommandLine, completion: Domain::CompletionMenu, show_completion: ShowCompletion, close_completion: CloseCompletion, plugins: PluginHost, arrange_view: ArrangeView, search_prompt: Domain::SearchPrompt, open_search_prompt: OpenSearchPrompt, follow_hover: FollowHover, hover: Domain::HoverRequest, definition: Domain::DefinitionRequest, follow_definition: FollowDefinition, request_signature: RequestSignature, follow_signature: FollowSignature, signature: Domain::SignatureRequest, hide_key_hints: HideKeyHints, palette: Domain::Palette, follow_palette: FollowPalette, cmdline_menu: Domain::CmdlineMenu, close_cmdline_menu: CloseCmdlineMenu, plugin_ui: Domain::PluginUi, paste_text: PasteText) -> void
      def initialize(keymap:, input:, actions:, dispatcher:, insert_text:, command_line:, completion:, show_completion:, close_completion:, plugins:, arrange_view:, search_prompt:, open_search_prompt:, follow_hover:, hover:, definition:, follow_definition:, request_signature:, follow_signature:, signature:, hide_key_hints:, palette:, follow_palette:, cmdline_menu:, close_cmdline_menu:, plugin_ui:, paste_text:)
        @hide_key_hints = hide_key_hints
        @palette = palette
        @follow_palette = follow_palette
        @cmdline_menu = cmdline_menu
        @close_cmdline_menu = close_cmdline_menu
        @plugin_ui = plugin_ui
        @paste_text = paste_text
        @pasted = +""
        @request_signature = request_signature
        @follow_signature = follow_signature
        @signature = signature
        @keymap = keymap
        @input = input
        @actions = actions
        @dispatcher = dispatcher
        @insert_text = insert_text
        @command_line = command_line
        @completion = completion
        @show_completion = show_completion
        @close_completion = close_completion
        @plugins = plugins
        @arrange_view = arrange_view
        @search_prompt = search_prompt
        @open_search_prompt = open_search_prompt
        @follow_hover = follow_hover
        @hover = hover
        @definition = definition
        @follow_definition = follow_definition
        @replays = 0
        @refreshed = false
      end

      # Domain::Key::TIMEOUT is no key: it says the wait for more keys of
      # a binding ran out, which resolves the pending keys, and
      # Domain::Key::PASTE_END is none either: it says the pasted
      # characters of one read are all handed over. The remap count
      # is the key's own and is restored when it is done, so a key :normal
      # feeds from inside a remap neither resets nor adds to the count of
      # the key whose remap ran :normal. A key of a bracketed paste
      # (Key::PASTED set) is text and is never looked up in a keymap:
      # insert mode inserts it, the command line takes it into its text,
      # normal mode puts it after the cursor, and a visual mode replaces its
      # selection with it.
      #: (Domain::EditorState, Integer) -> Symbol
      def call(state, code)
        return timeout(state) if code == Domain::Key::TIMEOUT
        return end_paste(state) if code == Domain::Key::PASTE_END
        return paste(state, code) if Domain::Key.pasted?(code)
        @hide_key_hints.call(state)
        outer = @replays
        @replays = 0
        queue = [code]
        result = :handled
        until queue.empty?
          result = step(state, queue.shift, queue)
          @arrange_view.call(state) unless queue.empty?
        end
        follow(state)
        @replays = outer
        result
      end

      private

      # The end of the pasted characters one read held: the text they
      # gathered in normal mode is put once, so a paste is one undo step,
      # and the text gathered in the command line is inserted once, so a
      # paste is one search or one prompt update, not one per character.
      # With none gathered, one comparison.
      #: (Domain::EditorState) -> Symbol
      def end_paste(state)
        return :handled if @pasted.empty?
        text = @pasted
        @pasted = +""
        if state.mode == Domain::Mode::CMDLINE
          @command_line.call(state, text)
        else
          @paste_text.call(state, text)
        end
        follow(state)
        :handled
      end

      # One pasted character: text in insert mode, where a pasted newline
      # breaks the line through the insert.newline action, not the keymaps
      # (the popup is closed first, and no <CR> binding applies), and in
      # the command line, where a newline is dropped so a paste never runs
      # the command; the completion popup is not asked for each character.
      # In the command line, normal, and the visual modes the character joins
      # the text end_paste puts; no other mode does anything with it. Keys
      # the keymap still waits on when the paste begins are resolved first,
      # as timeoutlen would, so the text does not come before them.
      #: (Domain::EditorState, Integer) -> Symbol
      def paste(state, code)
        timeout(state) if @input.pending?
        key = code & ~Domain::Key::PASTED
        mode = state.mode
        if mode == Domain::Mode::INSERT
          if key == Domain::Key::CR
            @close_completion.call(state) if @completion.showing?
            @dispatcher.call(state, Domain::Command.plain("insert.newline"))
          else
            @insert_text.call(state, key == Domain::Key::TAB ? "\t" : Domain::Key.char(key))
          end
          follow(state)
        elsif mode == Domain::Mode::CMDLINE
          @pasted << Domain::Key.char(key) if Domain::Key.printable?(key)
        elsif mode == Domain::Mode::NORMAL || Domain::Mode.visual?(mode)
          @pasted << (key == Domain::Key::CR ? "\n" : key == Domain::Key::TAB ? "\t" : Domain::Key.char(key))
        end
        :handled
      end

      # After the keys of a typed key or a timeout ran: the completion menu
      # (unless the typed character that ran last refreshed it already, so
      # a typed key ends in one ShowCompletion call), the documentation and
      # definition floats, the signature help, the palette, the command
      # line's completion menu, and a plugin prompt follow the result, each
      # behind one comparison, then the plugins observe and the view is
      # arranged.
      #: (Domain::EditorState) -> void
      def follow(state)
        @show_completion.call(state, false) if @completion.showing? && !@refreshed
        @refreshed = false
        @follow_hover.call(state) if @hover.float_id != 0
        @follow_definition.call(state) if @definition.following?
        @follow_signature.call(state) if @signature.active?
        @follow_palette.call(state) if @palette.following?
        @close_cmdline_menu.call(state) if @cmdline_menu.showing? && !@cmdline_menu.current?(state)
        @plugins.follow_prompt(state) if @plugin_ui.prompt_live
        @plugins.observe
        @arrange_view.call(state)
      end

      # Resolves pending keys after timeoutlen: the binding of the keys
      # fires if they are bound, otherwise the longest bound prefix fires
      # and the keys after it are handled again, and with no prefix bound
      # the keys are dropped (or inserted as text); :idle when no key was
      # pending.
      #: (Domain::EditorState) -> Symbol
      def timeout(state)
        @hide_key_hints.call(state)
        input = @input
        keys = input.pending_keys
        return :idle if keys.empty?
        outer = @replays
        @replays = 0
        match = lookup(state, keys)
        input.pending_keys = []
        value = match.value
        queue = []
        if value.nil?
          resolve_broken(state, keys, queue)
        else
          dispatch(state, value, keys, queue)
        end
        until queue.empty?
          @arrange_view.call(state)
          step(state, queue.shift, queue)
        end
        follow(state)
        @replays = outer
        :handled
      end

      # A live prompt's keymap answers first on the command line, then the
      # scratch buffer's own keymap; a key neither binds nor starts a
      # binding with falls through to the mode's keymap, where a lone
      # Shift or Ctrl arrow the mode does not bind is looked up as the
      # plain arrow.
      #: (Domain::EditorState, Array[Integer]) -> Domain::KeymapMatch
      def lookup(state, keys)
        prompt_keys = @plugin_ui.prompt_keymap
        if !prompt_keys.nil? && state.mode == Domain::Mode::CMDLINE
          found = prompt_keys.lookup(Domain::Mode::CMDLINE, keys)
          return found unless found.kind == :none
        end
        local = state.buffer.keymap
        unless local.nil?
          match = local.lookup(state.mode, keys)
          return match unless match.kind == :none
        end
        found = @keymap.lookup(state.mode, keys)
        return found unless found.kind == :none && keys.length == 1
        plain = Domain::Key.unmodified(keys[0])
        plain == keys[0] ? found : @keymap.lookup(state.mode, [plain])
      end

      # Whether the grammar reads keys in the current mode.
      #: (Domain::EditorState) -> bool
      def grammar_mode?(state)
        Domain::Mode.grammar?(state.mode)
      end

      # Handles one key; a remap it triggers is pushed to the front of queue.
      #: (Domain::EditorState, Integer, Array[Integer]) -> Symbol
      def step(state, code, queue)
        @refreshed = false
        listed = state.list_message?
        state.clear_message
        return :handled if listed && (code == Domain::Key::CR || code == Domain::Key::SPACE)
        input = @input
        if @completion.showing? && state.mode == Domain::Mode::INSERT && input.pending_keys.empty?
          keys = [code]
          layer = @keymap.lookup(Domain::Mode::COMPLETION, keys)
          return complete(state, layer, keys, queue) if layer.kind == :match
        end
        if grammar_mode?(state)
          grammar = input.grammar
          if grammar.wants_char?
            finish(state, grammar.char(code))
            return :handled
          end
          if input.pending_keys.empty? && grammar.digit?(code)
            grammar.digit(code)
            return :handled
          end
        end
        return back(state) if code == Domain::Key::BS && grammar_mode?(state) && !input.pending_keys.empty? && lookup(state, input.pending_keys + [code]).kind == :none
        input.pending_keys << code
        match = lookup(state, input.pending_keys)
        case match.kind
        when :match
          keys = input.take_keys
          dispatch(state, match.value, keys, queue)
          :handled
        when :prefix
          return :pending unless grammar_mode?(state)
          match.builtin ? :waiting : :expiring
        when :match_prefix
          :pending
        else
          resolve_broken(state, input.take_keys, queue)
          :handled
        end
      end

      # Keys that stopped matching, a key breaking them or timeoutlen
      # ending their wait: the longest bound prefix fires and the keys
      # after it go back to the front of the queue, as Vim does it; with no
      # prefix bound they are dropped, in insert and command-line modes
      # their printable keys inserted as text.
      #: (Domain::EditorState, Array[Integer], Array[Integer]) -> void
      def resolve_broken(state, keys, queue)
        n = bound_prefix(state, keys)
        if n == 0
          cancel(state)
          insert_literal(state, keys)
          return nil
        end
        i = keys.length - 1
        while i >= n
          queue.unshift(keys[i])
          i -= 1
        end
        head = keys[0, n]
        dispatch(state, lookup(state, head).value, head, queue)
        nil
      end

      # The length of the longest proper prefix of the keys that is bound,
      # 0 when none is.
      #: (Domain::EditorState, Array[Integer]) -> Integer
      def bound_prefix(state, keys)
        n = keys.length - 1
        while n > 0
          return n unless lookup(state, keys[0, n]).value.nil?
          n -= 1
        end
        0
      end

      # Backspace over a waiting prefix that binds no <BS> after it: the
      # last pending key is dropped, so the key hints show the level
      # above, and the keys are done when none is left.
      #: (Domain::EditorState) -> Symbol
      def back(state)
        input = @input
        input.pending_keys.pop
        input.pending_keys.empty? ? :handled : :waiting
      end

      # Runs the completion layer's binding of the key, the match step
      # found for it (only single keys bind there).
      #: (Domain::EditorState, Domain::KeymapMatch, Array[Integer], Array[Integer]) -> Symbol
      def complete(state, layer, keys, queue)
        dispatch(state, layer.value, keys, queue)
        :handled
      end

      # Runs the binding's value: an action through the grammar or the
      # dispatcher, a key sequence by putting its keys at the front of the
      # queue, in place: the caller's queue is the one it reads next,
      # whether it began as [code] or as [] (a timeout's); at 13ec4862 a
      # method's appends to an empty literal are kept (docs/spinel-notes.md).
      #: (Domain::EditorState, String?, Array[Integer], Array[Integer]) -> void
      def dispatch(state, value, keys, queue)
        return nil if value.nil?
        unless Domain::Keymap.action_name?(value)
          replay(state, value, queue)
          return nil
        end
        if Domain::Mode.visual?(state.mode)
          finish(state, @input.grammar.accept_visual(value, @actions.kind_of(value), keys))
        elsif grammar_mode?(state)
          finish(state, @input.grammar.accept(value, @actions.kind_of(value), keys))
        else
          @dispatcher.call(state, Domain::Command.plain(value))
          resume(state) if state.mode != Domain::Mode::CMDLINE && @input.grammar.wants_pattern?
          dispatch(state, @palette.take_chosen, [], queue) unless @palette.chosen.empty?
        end
        nil
      end

      # The search prompt has closed: the text entered finishes the
      # waiting search command, which is dispatched in the mode the prompt
      # returned to (OpenSearchPrompt chose it, the command line restored
      # it, and nothing here decides it again); a cancelled prompt drops
      # the command.
      #: (Domain::EditorState) -> void
      def resume(state)
        grammar = @input.grammar
        prompt = @search_prompt
        unless prompt.entered
          grammar.reset
          return nil
        end
        command = grammar.pattern(prompt.take_text)
        @dispatcher.call(state, command)
        nil
      end

      # Acts on what the grammar said: an operator switches to
      # operator-pending mode, a search opens its prompt, a complete
      # command returns to normal mode
      # and is dispatched (the command itself may enter insert mode), a
      # cancel returns to normal mode, and pending waits. In a visual mode
      # the mode stays: the dispatched command decides what comes next.
      #: (Domain::EditorState, Symbol) -> void
      def finish(state, result)
        visual = Domain::Mode.visual?(state.mode)
        case result
        when :operator
          state.mode = Domain::Mode::OPERATOR_PENDING
        when :prompt
          @open_search_prompt.call(state, @input.grammar.action)
        when :complete
          state.mode = Domain::Mode::NORMAL unless visual
          @dispatcher.call(state, @input.grammar.take)
        when :cancel
          state.mode = Domain::Mode::NORMAL unless visual
        end
        nil
      end

      # An unbound key drops whatever command was being typed; a visual
      # mode stays.
      #: (Domain::EditorState) -> void
      def cancel(state)
        return nil unless grammar_mode?(state)
        @input.grammar.reset
        state.mode = Domain::Mode::NORMAL unless Domain::Mode.visual?(state.mode)
        nil
      end

      # Puts the sequence's keys at the front of the queue.
      #: (Domain::EditorState, String, Array[Integer]) -> void
      def replay(state, sequence, queue)
        @replays += 1
        if @replays > MAX_REPLAYS
          report(state, Outcome.failure("E223: Recursive mapping"))
          queue.clear
          return
        end
        parsed = Domain::KeyNotation.parse(sequence, "")
        unless parsed.ok?
          report(state, Outcome.failure("Bad mapping: #{sequence}"))
          return
        end
        codes = parsed.codes
        i = codes.length - 1
        while i >= 0
          queue.unshift(codes[i])
          i -= 1
        end
      end

      #: (Domain::EditorState, Array[Integer]) -> void
      def insert_literal(state, keys)
        mode = state.mode
        return unless mode == Domain::Mode::INSERT || mode == Domain::Mode::CMDLINE
        i = 0
        while i < keys.length
          code = keys[i]
          if Domain::Key.printable?(code)
            text = Domain::Key.char(code)
            if mode == Domain::Mode::INSERT
              report(state, @insert_text.call(state, text))
              @show_completion.call(state, true)
              @refreshed = true
              @request_signature.call(state) if code == Domain::Key::OPEN_PAREN || code == Domain::Key::COMMA
            else
              @command_line.call(state, text)
            end
          end
          i += 1
        end
      end
    end
  end
end
