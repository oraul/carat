require_relative "../../domain/editor_state"
require_relative "../../domain/command"
require_relative "../outcome"
require_relative "action_handler"
require_relative "action_table"
require_relative "../discovery/show_key_hints"

module Carat
  module UseCases
    # `?` in a window with keys of its own (hints.window): opens the key
    # hints dock over the root of the focused buffer's own keymap through
    # ShowKeyHints, titled with the buffer's name; a buffer with none says
    # so.
    class HintsHandler < ActionHandler
      # @rbs @show_key_hints: ShowKeyHints

      #: (show_key_hints: ShowKeyHints) -> void
      def initialize(show_key_hints:)
        super(kind: :action, repeat: false)
        @show_key_hints = show_key_hints
      end

      # @rbs state: Domain::EditorState
      # @rbs command: Domain::Command
      def call(state, command)
        text = @show_key_hints.call(state, true)
        return Outcome.none if text.empty?
        Outcome.success(text)
      end

      #: (ActionTable, show_key_hints: ShowKeyHints) -> void
      def self.register(table, show_key_hints:)
        table.register("hints.window", HintsHandler.new(show_key_hints: show_key_hints), "Show this window's keys")
      end
    end
  end
end
