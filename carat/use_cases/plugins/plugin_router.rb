require_relative "../../plugin_api"
require_relative "../../domain/editor_state"
require_relative "../../domain/plugin_ui"
require_relative "../../domain/command"
require_relative "../../domain/ex_command"
require_relative "../../domain/messages"
require_relative "../outcome"
require_relative "../concerns/guarded"
require_relative "plugin_registry"

module Carat
  module UseCases
    # Routes what the user does to the plugin that owns it: a
    # plugin.<name>.<action> action with the count, register, and cursor
    # of the command, an ex command a plugin declared, and the answer to a
    # prompt a plugin opened, and a task's result. Every call into a plugin is guarded.
    class PluginRouter
      include Guarded

      # @rbs @state: Domain::EditorState
      # @rbs @registry: PluginRegistry
      # @rbs @plugin_ui: Domain::PluginUi

      #: (state: Domain::EditorState, registry: PluginRegistry, plugin_ui: Domain::PluginUi) -> void
      def initialize(state:, registry:, plugin_ui:)
        @state = state
        @registry = registry
        @plugin_ui = plugin_ui
      end

      # Runs a plugin.<name>.<action> action, with the count and register
      # of the command, in the plugin that owns it, activating it on its
      # first action (a key bound to the action comes here too); an action
      # no enabled plugin declares is a failure to report.
      #: (String, Domain::Command) -> Outcome
      def action(name, command)
        state = @state
        parts = name.split(".")
        plugin_name = parts.length > 1 ? parts[1] : ""
        entry = @registry.find(plugin_name)
        return Outcome.failure("No plugin named #{plugin_name}") if entry.nil?
        return Outcome.failure("Plugin #{plugin_name} is disabled") unless entry.enabled
        actions = entry.manifest.actions
        return Outcome.failure("Plugin #{plugin_name} has no action #{name}") unless actions.is_a?(Hash) && actions.key?(name)
        return Outcome.none unless @registry.activate(entry)
        cursor = state.cursor
        context = PluginApi::Context.new(count: command.count, register: command.register, buffer: state.buffer.id, window: state.window.id, path: state.buffer.path_text.dup, row: cursor.row, col: cursor.col)
        guarded(entry) { entry.plugin.on_action(name, context) }
        Outcome.none
      end

      # Whether an enabled plugin declared the ex command, by name or
      # abbreviation.
      #: (String) -> bool
      def command?(name)
        !@registry.owner_of_command(name).nil?
      end

      # Runs the ex command in the plugin that declared it, activating it on
      # its first command; the plugin's own messages go through its requests, so the outcome is silent.
      #: (Domain::ExCommand) -> Outcome
      def command(ex_command)
        entry = @registry.owner_of_command(ex_command.name)
        return Outcome.failure(Domain::Messages.not_an_editor_command(ex_command.name)) if entry.nil?
        return Outcome.success("") unless @registry.activate(entry)
        call = PluginApi::Command.new(name: entry.full_command(ex_command.name), bang: ex_command.bang, args: ex_command.args.dup)
        guarded(entry) { entry.plugin.on_command(call) }
        Outcome.success("")
      end

      # Ends the open prompt: delivers the text, or a cancel, to the plugin
      # that opened it.
      #: (String, bool) -> void
      def answer(text, cancelled)
        ui = @plugin_ui
        owner = ui.prompt_owner
        id = ui.prompt_id
        ui.close_prompt
        entry = @registry.find(owner)
        return nil if entry.nil? || !entry.enabled
        input = PluginApi::Input.new(id: id, text: cancelled ? "" : text.dup, cancelled: cancelled)
        guarded(entry) { entry.plugin.on_input(input) }
        nil
      end

      # Delivers the result of a task to the plugin that submitted it, when
      # that plugin is still enabled: a failure when the task says why it
      # failed, else the text.
      #: (String, Integer, String, String) -> void
      def task_result(name, id, text, failure)
        entry = @registry.find(name)
        return nil if entry.nil? || !entry.enabled
        result = failure.empty? ? PluginApi::TaskResult.success(id, text.dup) : PluginApi::TaskResult.failure(id, failure.dup)
        guarded(entry) { entry.plugin.on_task(result) }
        nil
      end

      # Reports a live prompt's changed text to the plugin that opened it.
      #: (String) -> void
      def follow_prompt(text)
        ui = @plugin_ui
        entry = @registry.find(ui.prompt_owner)
        return nil if entry.nil? || !entry.enabled
        input = PluginApi::Input.new(id: ui.prompt_id.dup, text: text.dup, cancelled: false)
        guarded(entry) { entry.plugin.on_prompt_change(input) }
        nil
      end

      private

      # The concern's reader.
      #: () -> PluginRegistry
      def registry
        @registry
      end
    end
  end
end
