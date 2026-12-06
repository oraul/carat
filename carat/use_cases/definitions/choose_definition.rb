require_relative "../../domain/editor_state"
require_relative "../../domain/definition_request"
require_relative "../outcome"
require_relative "../windows/close_float"
require_relative "../docs/land_on_heading"
require_relative "visit_target"

module Carat
  module UseCases
    # Enter in the pick list: closes it and goes to, or peeks at, the
    # target of the row under its cursor, as the ask asked; in the outline
    # of a reading view (DefinitionRequest#outline_rows), closes it and
    # lands the layout window on the heading of the row (LandOnHeading),
    # when that window still shows a reading view. Anywhere else it does
    # nothing.
    class ChooseDefinition
      attr_reader :definition #: Domain::DefinitionRequest
      attr_reader :close_float #: CloseFloat
      attr_reader :visit_target #: VisitTarget
      attr_reader :land_on_heading #: LandOnHeading

      #: (definition: Domain::DefinitionRequest, close_float: CloseFloat, visit_target: VisitTarget, land_on_heading: LandOnHeading) -> void
      def initialize(definition:, close_float:, visit_target:, land_on_heading:)
        @definition = definition
        @close_float = close_float
        @visit_target = visit_target
        @land_on_heading = land_on_heading
      end

      #: (Domain::EditorState) -> Outcome
      def call(state)
        definition = @definition
        id = definition.pick_id
        floats = state.tab.floats
        return Outcome.none unless id != 0 && floats.focused? && floats.focused.id == id
        row = floats.focused.cursor.row
        @close_float.call(state, id)
        definition.pick_id = 0
        return land(state, row) unless definition.outline_rows.empty?
        @visit_target.call(state, row)
      end

      private

      # Lands the layout window on the heading the outline's row names.
      #: (Domain::EditorState, Integer) -> Outcome
      def land(state, row)
        rows = @definition.outline_rows
        heading = row < rows.length ? rows[row] : -1
        @definition.outline_rows.clear
        window = state.tab.layout_window
        return Outcome.none unless heading >= 0 && window.buffer.reading? && heading < window.buffer.line_count
        @land_on_heading.call(window, heading)
        Outcome.none
      end
    end
  end
end
