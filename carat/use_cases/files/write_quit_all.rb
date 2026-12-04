require_relative "../../domain/editor_state"
require_relative "../outcome"
require_relative "save_all"
require_relative "quit_all"

module Carat
  module UseCases
    # :wqa and leader q w: write every modified buffer, then quit, which
    # nothing unsaved refuses after a write that succeeded. A failed write
    # is the outcome, and the editor stays open.
    class WriteQuitAll
      attr_reader :save_all #: SaveAll
      attr_reader :quit_all #: QuitAll

      #: (save_all: SaveAll, quit_all: QuitAll) -> void
      def initialize(save_all:, quit_all:)
        @save_all = save_all
        @quit_all = quit_all
      end

      #: (Domain::EditorState) -> Outcome
      def call(state)
        written = @save_all.call(state)
        return written unless written.ok
        @quit_all.call(state, true)
      end
    end
  end
end
