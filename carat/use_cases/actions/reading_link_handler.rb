require_relative "../../domain/editor_state"
require_relative "../../domain/command"
require_relative "../outcome"
require_relative "../docs/step_link"
require_relative "../docs/follow_link"
require_relative "action_handler"
require_relative "action_table"

module Carat
  module UseCases
    # The link keys of a reading view: ]l and [l step to the next and the
    # previous link by the count through StepLink (:next or :previous), and
    # <CR> and gd follow the link under the cursor through FollowLink
    # (:follow).
    class ReadingLinkHandler < ActionHandler
      # @rbs @step_link: StepLink
      # @rbs @follow_link: FollowLink
      # @rbs @action: Symbol

      #: (step_link: StepLink, follow_link: FollowLink, action: Symbol) -> void
      def initialize(step_link:, follow_link:, action:)
        super(kind: :action, repeat: false)
        @step_link = step_link
        @follow_link = follow_link
        @action = action
      end

      # @rbs state: Domain::EditorState
      # @rbs command: Domain::Command
      def call(state, command)
        return @step_link.call(state, command.count_or(1)) if @action == :next
        return @step_link.call(state, -command.count_or(1)) if @action == :previous
        @follow_link.call(state)
      end

      #: (ActionTable, step_link: StepLink, follow_link: FollowLink) -> void
      def self.register(table, step_link:, follow_link:)
        table.register("docs.next_link", ReadingLinkHandler.new(step_link: step_link, follow_link: follow_link, action: :next), "Next link")
        table.register("docs.prev_link", ReadingLinkHandler.new(step_link: step_link, follow_link: follow_link, action: :previous), "Previous link")
        table.register("docs.follow_link", ReadingLinkHandler.new(step_link: step_link, follow_link: follow_link, action: :follow), "Follow the link under the cursor")
      end
    end
  end
end
