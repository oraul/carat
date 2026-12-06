require_relative "../../domain/editor_state"
require_relative "../../domain/command"
require_relative "../outcome"
require_relative "../docs/jump_heading"
require_relative "../docs/show_outline"
require_relative "action_handler"
require_relative "action_table"

module Carat
  module UseCases
    # The heading keys of a reading view: ]] and [[ step to the next and the
    # previous heading by the count through JumpHeading (:next or :previous),
    # and gO opens the outline through ShowOutline (:outline).
    class ReadingNavHandler < ActionHandler
      # @rbs @jump_heading: JumpHeading
      # @rbs @show_outline: ShowOutline
      # @rbs @action: Symbol

      #: (jump_heading: JumpHeading, show_outline: ShowOutline, action: Symbol) -> void
      def initialize(jump_heading:, show_outline:, action:)
        super(kind: :action, repeat: false)
        @jump_heading = jump_heading
        @show_outline = show_outline
        @action = action
      end

      # @rbs state: Domain::EditorState
      # @rbs command: Domain::Command
      def call(state, command)
        return @jump_heading.call(state, command.count_or(1)) if @action == :next
        return @jump_heading.call(state, -command.count_or(1)) if @action == :previous
        @show_outline.call(state)
      end

      #: (ActionTable, jump_heading: JumpHeading, show_outline: ShowOutline) -> void
      def self.register(table, jump_heading:, show_outline:)
        table.register("docs.next_heading", ReadingNavHandler.new(jump_heading: jump_heading, show_outline: show_outline, action: :next), "Next heading")
        table.register("docs.prev_heading", ReadingNavHandler.new(jump_heading: jump_heading, show_outline: show_outline, action: :previous), "Previous heading")
        table.register("docs.outline", ReadingNavHandler.new(jump_heading: jump_heading, show_outline: show_outline, action: :outline), "Outline of the reading view")
      end
    end
  end
end
