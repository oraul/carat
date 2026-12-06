require_relative "../../domain/window"

module Carat
  module UseCases
    # Puts a reading view's cursor on a heading's row, at its first
    # non-blank cell, and the window's first row ABOVE rows above it, so
    # the two blank rows over the heading and the section under it show:
    # the window's first row is clamped at the first row of the text and at
    # the last first-shown row (Window#scroll_top_to), never left to
    # scrolloff.
    class LandOnHeading
      ABOVE = 2
      private_constant :ABOVE

      #: (Domain::Window, Integer) -> void
      def call(window, row)
        buffer = window.buffer
        line = buffer.line(row)
        col = line.length - line.lstrip.length
        col = 0 if col >= line.length
        window.cursor.move_to(row, col)
        window.scroll_top_to(row - ABOVE, buffer.line_count)
      end
    end
  end
end
