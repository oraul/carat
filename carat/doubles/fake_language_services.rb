require_relative "../ports/language_service_port"
require_relative "../domain/buffer"
require_relative "../domain/editor_state"

module Carat
  module Doubles
    # Language services with no server, for a test that builds a use case
    # by hand: polls change nothing and the writes reported are recorded.
    class FakeLanguageServices < Ports::LanguageServicePort
      # @rbs @saves: Array[Integer]

      attr_reader :saves #: Array[Integer]

      #: () -> void
      def initialize
        @saves = []
      end

      # Answers false: nothing changes.
      #: (Domain::EditorState) -> bool
      def poll(state)
        false
      end

      # Answers that no server is configured.
      #: (Domain::EditorState) -> String
      def start(state)
        "No language server for this buffer"
      end

      # Answers that no server is configured.
      #: (Domain::EditorState) -> String
      def restart(state)
        "No language server for this buffer"
      end

      #: (Domain::Buffer) -> void
      def saved(buffer)
        @saves << buffer.id
        nil
      end

      # Answers false: nothing waits.
      #: () -> bool
      def waiting?
        false
      end

      #: () -> void
      def stop
        nil
      end
    end
  end
end
