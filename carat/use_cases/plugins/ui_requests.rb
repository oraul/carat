require_relative "../../plugin_api"
require_relative "../../domain/editor_state"
require_relative "../../domain/input_state"
require_relative "../../domain/plugin_ui"
require_relative "../../domain/icons"
require_relative "../../domain/highlight"
require_relative "../../domain/mode"
require_relative "../../domain/keymap"
require_relative "../../ports/file_port"
require_relative "../ex/command_runner"
require_relative "plugin_registry"
require_relative "boundary"

module Carat
  module UseCases
    # The requests of the plugin API about the editor around the text: a
    # message, the plugin's status segment and its priority, a prompt, a
    # live prompt with its keymap, its float, closing the plugin's prompt, an icon, a highlight
    # group's id, the plugin's options, the working directory, and running an ex command
    # line, which is refused with E169 when plugin calls are already
    # nested MAX_DEPTH deep. The command runner is given at construction,
    # already built; the plugin link has checked that the plugin is
    # enabled. The segments and the prompt live in the plugin UI state.
    class UiRequests
      MAX_DEPTH = 4
      E169 = "E169: Command too recursive"
      FILTER_PROMPT = "log filter"
      private_constant :MAX_DEPTH, :E169, :FILTER_PROMPT

      # @rbs @state: Domain::EditorState
      # @rbs @registry: PluginRegistry
      # @rbs @files: Ports::FilePort
      # @rbs @plugin_ui: Domain::PluginUi
      # @rbs @input: Domain::InputState
      # @rbs @runner: CommandRunner

      #: (state: Domain::EditorState, registry: PluginRegistry, files: Ports::FilePort, plugin_ui: Domain::PluginUi, input: Domain::InputState, runner: CommandRunner) -> void
      def initialize(state:, registry:, files:, plugin_ui:, input:, runner:)
        @state = state
        @registry = registry
        @files = files
        @plugin_ui = plugin_ui
        @input = input
        @runner = runner
      end

      #: (String, String, bool) -> PluginApi::Response
      def message(name, text, error)
        @state.show(text.dup, error)
        PluginApi::Response.success("", 0)
      end

      #: (String, String) -> PluginApi::Response
      def set_status(name, text)
        set_segment(name, text, PluginApi::STATUS_PRIORITY)
      end

      # Sets the plugin's segment with its priority, refused out of range.
      #: (String, String, Integer) -> PluginApi::Response
      def set_segment(name, text, priority)
        return PluginApi::Response.failure("priority must be 0 to #{PluginApi::PRIORITY_MAX}") if priority < 0 || priority > PluginApi::PRIORITY_MAX
        @plugin_ui.segment(name, text.dup, priority)
        PluginApi::Response.success("", 0)
      end

      # Opens a prompt in the command-line row for the plugin.
      #: (String, String, String, String) -> PluginApi::Response
      def prompt(name, id, text, initial)
        state = @state
        return PluginApi::Response.failure("A prompt is already open") if @plugin_ui.prompting?
        @plugin_ui.open_prompt(name, id.dup, text.dup)
        state.replace_cmdline(initial.dup)
        @input.pending_keys = []
        state.mode = Domain::Mode::CMDLINE
        PluginApi::Response.success("", 0)
      end

      # Opens a prompt whose changes reach the plugin after each key and
      # whose bindings answer before the command-line keymap.
      #: (String, String, String, String, Array[String]) -> PluginApi::Response
      def live_prompt(name, id, text, initial, bindings)
        opened = prompt(name, id, text, initial)
        return opened unless opened.ok
        keymap = Domain::Keymap.from_lines(Boundary.copied_lines(bindings), @registry.leader)
        errors = keymap.errors
        i = 0
        while i < errors.length
          @registry.record("plugin #{name}: binding #{errors[i]}")
          i += 1
        end
        @plugin_ui.go_live(initial.dup, keymap)
        opened
      end

      # Opens the host's own prompt of a container's log filter for the
      # plugin that owns the log buffer: "&" on the command line, live with
      # no keys of its own, the hint its dim placeholder while no text is
      # typed, and before the filter that stands, which is its text and the
      # one to put back when it is cancelled. It is the host that hears
      # its changes and its answer (PluginHost), never the plugin.
      #: (String, Integer, String, String) -> PluginApi::Response
      def log_prompt(owner, buffer, hint, before)
        opened = prompt(owner, FILTER_PROMPT, "&", before)
        return opened unless opened.ok
        ui = @plugin_ui
        ui.go_live(before.dup, Domain::Keymap.new)
        ui.host_filter(buffer, hint.dup, before.dup)
        opened
      end

      # Attaches the plugin's open prompt to its float with the id: the
      # presenter then draws the typed text there, not on the command line,
      # and the float is modal, the screen behind it dimmed.
      #: (String, Integer) -> PluginApi::Response
      def float_prompt(name, id)
        ui = @plugin_ui
        return PluginApi::Response.failure("No prompt is open") unless ui.prompting? && ui.prompt_owner == name
        ui.prompt_float = id
        floats = @state.tab.floats
        at = floats.index_of(id)
        floats.at(at).modal = true if at >= 0
        PluginApi::Response.success("", 0)
      end

      # Closes the plugin's own prompt, with no answer, to normal mode.
      #: (String) -> PluginApi::Response
      def close_prompt(name)
        ui = @plugin_ui
        return PluginApi::Response.failure("No prompt is open") unless ui.prompting? && ui.prompt_owner == name
        ui.close_prompt
        @state.replace_cmdline("")
        @state.mode = Domain::Mode::NORMAL
        PluginApi::Response.success("", 0)
      end

      #: (String, String) -> PluginApi::TextResponse
      def icon(name, icon_name)
        glyph = Domain::Icons.glyph(icon_name, @state.options.icons)
        return PluginApi::TextResponse.failure("No icon named #{icon_name}") if glyph.empty?
        PluginApi::TextResponse.success(glyph)
      end

      # The id of a syntax, file-icon, or markup group, or of PmenuSel,
      # PmenuMatch, PmenuMarkSel, or PmenuLabelSel for a float's spans, by
      # its name, as the number of a response.
      #: (String, String) -> PluginApi::Response
      def syntax_group(name, group)
        id = Domain::Highlight.float_style_id(group)
        return PluginApi::Response.failure("No highlight group named #{group}") if id < 0
        PluginApi::Response.success("", id)
      end

      #: (String, String) -> PluginApi::TextResponse
      def option(name, key)
        value = @registry.option_value(name, key)
        return PluginApi::TextResponse.failure("No option named #{key}") if value.nil?
        PluginApi::TextResponse.success(value.dup)
      end

      #: (String) -> PluginApi::TextResponse
      def working_directory(name)
        PluginApi::TextResponse.success(@files.cwd.dup)
      end

      #: (String, String) -> PluginApi::Response
      def run_ex(name, text)
        return PluginApi::Response.failure(E169) if @registry.depth >= MAX_DEPTH
        outcome = @runner.call(@state, text)
        PluginApi::Response.new(ok: outcome.ok, message: outcome.message, number: 0, lines: [])
      end
    end
  end
end
