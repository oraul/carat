require_relative "../../domain/editor_state"
require_relative "../../domain/command"
require_relative "../outcome"
require_relative "../docs/request_hover"
require_relative "../docs/pin_hover"
require_relative "../docs/toggle_reading"
require_relative "action_handler"
require_relative "action_table"

module Carat
  module UseCases
    # K, <leader>dp, and <leader>dr: the hover documentation through
    # RequestHover, its float pinned into a split through PinHover, and a
    # Markdown file's reading view through ToggleReading, chosen by
    # action (:hover, :pin, or :reading); and the keys of a reading view
    # that open the source in insert mode (:edit_before, :edit_after, or
    # :edit_below), answering "Not implemented" until they have their use
    # case.
    class DocsHandler < ActionHandler
      # @rbs @request_hover: RequestHover
      # @rbs @pin_hover: PinHover
      # @rbs @toggle_reading: ToggleReading
      # @rbs @action: Symbol

      #: (request_hover: RequestHover, pin_hover: PinHover, toggle_reading: ToggleReading, action: Symbol) -> void
      def initialize(request_hover:, pin_hover:, toggle_reading:, action:)
        super(kind: :action, repeat: false)
        @request_hover = request_hover
        @pin_hover = pin_hover
        @toggle_reading = toggle_reading
        @action = action
      end

      # @rbs state: Domain::EditorState
      # @rbs command: Domain::Command
      def call(state, command)
        return @pin_hover.call(state) if @action == :pin
        return @toggle_reading.call(state) if @action == :reading
        return Outcome.success("Not implemented: #{command.action}") if @action == :edit_before || @action == :edit_after || @action == :edit_below
        @request_hover.call(state)
      end

      #: (ActionTable, request_hover: RequestHover, pin_hover: PinHover, toggle_reading: ToggleReading) -> void
      def self.register(table, request_hover:, pin_hover:, toggle_reading:)
        table.register("docs.hover", DocsHandler.new(request_hover: request_hover, pin_hover: pin_hover, toggle_reading: toggle_reading, action: :hover), "Documentation under the cursor")
        table.register("docs.pin", DocsHandler.new(request_hover: request_hover, pin_hover: pin_hover, toggle_reading: toggle_reading, action: :pin), "Pin the documentation float")
        table.register("docs.toggle_reading", DocsHandler.new(request_hover: request_hover, pin_hover: pin_hover, toggle_reading: toggle_reading, action: :reading), "Toggle the Markdown reading view")
        table.register("docs.edit_source", DocsHandler.new(request_hover: request_hover, pin_hover: pin_hover, toggle_reading: toggle_reading, action: :edit_before), "Edit the source before the cursor")
        table.register("docs.edit_source_after", DocsHandler.new(request_hover: request_hover, pin_hover: pin_hover, toggle_reading: toggle_reading, action: :edit_after), "Edit the source after the cursor")
        table.register("docs.edit_source_below", DocsHandler.new(request_hover: request_hover, pin_hover: pin_hover, toggle_reading: toggle_reading, action: :edit_below), "Edit the source on a new line below")
      end
    end
  end
end
