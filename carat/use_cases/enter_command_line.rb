require_relative "../domain/editor_state"
require_relative "../domain/mode"
require_relative "../domain/plugin_ui"
require_relative "../domain/history"
require_relative "../domain/search_prompt"
require_relative "outcome"

module Carat
  module UseCases
    # ":": command-line mode with an empty line, or from a visual mode,
    # which it leaves as Esc does, with "'<,'>", the range of the
    # selection; a count typed before it starts the line with the range
    # of that many lines from the cursor line, as Vim does (3: is
    # ".,.+2", 1: is "."); a plugin's prompt or a search prompt that was
    # open is closed, and a recall of the command history starts again.
    class EnterCommandLine
      attr_reader :plugin_ui #: Domain::PluginUi
      attr_reader :search_prompt #: Domain::SearchPrompt
      attr_reader :command_history #: Domain::History

      #: (plugin_ui: Domain::PluginUi, search_prompt: Domain::SearchPrompt, command_history: Domain::History) -> void
      def initialize(plugin_ui:, search_prompt:, command_history:)
        @plugin_ui = plugin_ui
        @search_prompt = search_prompt
        @command_history = command_history
      end

      #: (Domain::EditorState, Integer) -> Outcome
      def call(state, count)
        visual = Domain::Mode.visual?(state.mode)
        state.end_visual if visual
        state.mode = Domain::Mode::CMDLINE
        state.replace_cmdline(visual ? "'<,'>" : counted(count))
        @plugin_ui.close_prompt
        @search_prompt.close
        @command_history.restart
        Outcome.none
      end

      private

      # The range a count before ":" types, "" for none.
      #: (Integer) -> String
      def counted(count)
        return "" if count <= 0
        return "." if count == 1
        ".,.+#{count - 1}"
      end
    end
  end
end
