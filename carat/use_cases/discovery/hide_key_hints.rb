require_relative "../../domain/editor_state"
require_relative "../../domain/key_hints"
require_relative "../windows/close_float"

module Carat
  module UseCases
    # Closes the key hints float, which the next key does before it is
    # handled, as does a binding resolved by timeoutlen. The check is its
    # own: HandleKey calls it for every key and it returns at once while no
    # hints show, as ShowKeyHints finds when it calls it; it notes whether it
    # closed them for the key being handled (KeyHints#closed).
    class HideKeyHints
      # @rbs @hints: Domain::KeyHints
      # @rbs @close_float: CloseFloat

      #: (hints: Domain::KeyHints, close_float: CloseFloat) -> void
      def initialize(hints:, close_float:)
        @hints = hints
        @close_float = close_float
      end

      #: (Domain::EditorState) -> void
      def call(state)
        hints = @hints
        if hints.showing?
          @close_float.call(state, hints.float_id)
          hints.float_id = 0
          hints.closed = true
        else
          hints.closed = false
        end
        nil
      end
    end
  end
end
