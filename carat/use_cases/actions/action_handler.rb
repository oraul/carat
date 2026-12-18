require_relative "../../domain/editor_state"
require_relative "../../domain/command"
require_relative "../outcome"

module Carat
  module UseCases
    # The input port of an action: what a key binding's action name runs.
    # A handler is registered in the ActionTable under one or more names;
    # the dispatcher finds it there and calls it with the state and the
    # command the grammar produced, and shows the Outcome it returns. kind
    # tells the command grammar how the action reads keys: :motion,
    # :find (a motion that reads a character), :operator (waits for a
    # motion), :text_object, :register (the register prefix), :char (an
    # action that reads a character), or :action (completes at once).
    # repeat says whether the action is a change the dot command repeats
    # when it changes the text or enters insert mode: operators, the
    # standalone edits, the insert commands, and the visual operators.
    # breaks_insert? says whether the action, run in insert mode, ends
    # the insert session's undo state and starts a new one, as a motion
    # does: false here, overridden by a handler that moves the cursor
    # without being a motion, as the scroll commands do. edits?(command)
    # says whether the command changes the text or enters insert mode,
    # which a locked buffer (a reading view) refuses before the handler
    # runs: false here, overridden by every handler that edits.
    class ActionHandler
      # @rbs @kind: Symbol
      # @rbs @repeat: bool

      #: (kind: Symbol, repeat: bool) -> void
      def initialize(kind:, repeat:)
        @kind = kind
        @repeat = repeat
      end

      # Whether the key grammar reads the action as the kind: :motion,
      # :find, :operator, :text_object, :register, :char, :search, or
      # :action.
      #: (Symbol) -> bool
      def reads_as?(kind)
        @kind == kind
      end

      # Whether the action is a change the dot command repeats.
      #: () -> bool
      def repeats?
        @repeat
      end

      # Whether the action breaks the insert session: false.
      #: () -> bool
      def breaks_insert?
        false
      end

      # Whether the command changes the text or enters insert mode: false.
      # @rbs command: Domain::Command
      def edits?(command)
        false
      end

      # Runs the action and returns the Outcome to report. The base answers a
      # failure rather than raising: a raising base joins its nil into the
      # return of every handler, which widens the outcome every caller reports.
      # @rbs state: Domain::EditorState
      # @rbs command: Domain::Command
      def call(state, command)
        Outcome.failure("ActionHandler#call: not implemented")
      end
    end
  end
end
