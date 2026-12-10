require_relative "../../domain/editor_state"
require_relative "../../domain/command"
require_relative "../../domain/registers"
require_relative "../../domain/messages"
require_relative "../outcome"
require_relative "replace_selection"

module Carat
  module UseCases
    # Visual p (keep false) and P (keep true): leaves visual mode and
    # replaces the selection by the register, read before anything is
    # removed, as Neovim's nv_put does in visual mode; p stores the
    # removed text in the unnamed register, P leaves every register
    # alone. E353 when the register is empty.
    class PutOverSelection
      attr_reader :registers #: Domain::Registers
      attr_reader :replace_selection #: ReplaceSelection

      #: (registers: Domain::Registers, replace_selection: ReplaceSelection) -> void
      def initialize(registers:, replace_selection:)
        @registers = registers
        @replace_selection = replace_selection
      end

      #: (Domain::EditorState, Domain::Command, bool) -> Outcome
      def call(state, command, keep)
        entry = @registers.read_with_file(command.register, state.buffer.path_text)
        selection = state.end_visual
        return Outcome.failure(Domain::Messages.nothing_in_register(command.register)) if entry.nil?
        count = command.count_or(1)
        @replace_selection.call(state, selection, entry, count, keep)
        Outcome.none
      end
    end
  end
end
