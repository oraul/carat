require_relative "../../domain/editor_state"
require_relative "../../domain/command"
require_relative "../outcome"
require_relative "../docs/request_hover"
require_relative "../docs/pin_hover"
require_relative "../docs/toggle_reading"
require_relative "../docs/edit_reading_source"
require_relative "action_handler"
require_relative "action_table"

module Carat
  module UseCases
    # K, <leader>dp, and <leader>dr: the hover documentation through
    # RequestHover, its float pinned into a split through PinHover, and a
    # Markdown file's reading view through ToggleReading, chosen by
    # action (:hover, :pin, or :reading); and the keys of a reading view
    # that open the source in insert mode through EditReadingSource
    # (:edit_before, :edit_after, or :edit_below).
    class DocsHandler < ActionHandler
      # @rbs @request_hover: RequestHover
      # @rbs @pin_hover: PinHover
      # @rbs @toggle_reading: ToggleReading
      # @rbs @edit_reading_source: EditReadingSource
      # @rbs @action: Symbol

      #: (request_hover: RequestHover, pin_hover: PinHover, toggle_reading: ToggleReading, edit_reading_source: EditReadingSource, action: Symbol) -> void
      def initialize(request_hover:, pin_hover:, toggle_reading:, edit_reading_source:, action:)
        super(kind: :action, repeat: false)
        @request_hover = request_hover
        @pin_hover = pin_hover
        @toggle_reading = toggle_reading
        @edit_reading_source = edit_reading_source
        @action = action
      end

      # @rbs state: Domain::EditorState
      # @rbs command: Domain::Command
      def call(state, command)
        return @pin_hover.call(state) if @action == :pin
        return @toggle_reading.call(state) if @action == :reading
        return @edit_reading_source.call(state, :before) if @action == :edit_before
        return @edit_reading_source.call(state, :after) if @action == :edit_after
        return @edit_reading_source.call(state, :below) if @action == :edit_below
        @request_hover.call(state)
      end

      #: (ActionTable, request_hover: RequestHover, pin_hover: PinHover, toggle_reading: ToggleReading, edit_reading_source: EditReadingSource) -> void
      def self.register(table, request_hover:, pin_hover:, toggle_reading:, edit_reading_source:)
        table.register("docs.hover", DocsHandler.new(request_hover: request_hover, pin_hover: pin_hover, toggle_reading: toggle_reading, edit_reading_source: edit_reading_source, action: :hover), "Documentation under the cursor")
        table.register("docs.pin", DocsHandler.new(request_hover: request_hover, pin_hover: pin_hover, toggle_reading: toggle_reading, edit_reading_source: edit_reading_source, action: :pin), "Pin the documentation float")
        table.register("docs.toggle_reading", DocsHandler.new(request_hover: request_hover, pin_hover: pin_hover, toggle_reading: toggle_reading, edit_reading_source: edit_reading_source, action: :reading), "Toggle the Markdown reading view")
        table.register("docs.edit_source", DocsHandler.new(request_hover: request_hover, pin_hover: pin_hover, toggle_reading: toggle_reading, edit_reading_source: edit_reading_source, action: :edit_before), "Edit the source here")
        table.register("docs.edit_source_after", DocsHandler.new(request_hover: request_hover, pin_hover: pin_hover, toggle_reading: toggle_reading, edit_reading_source: edit_reading_source, action: :edit_after), "Edit the source after here")
        table.register("docs.edit_source_below", DocsHandler.new(request_hover: request_hover, pin_hover: pin_hover, toggle_reading: toggle_reading, edit_reading_source: edit_reading_source, action: :edit_below), "Edit the source on a new line")
      end
    end
  end
end
