require_relative "../domain/frame"
require_relative "../domain/highlight"
require_relative "../domain/window"
require_relative "../domain/symbol_request"
require_relative "../domain/messages"
require_relative "../domain/display_width"
require_relative "../domain/utf8"

module Carat
  module Adapters
    # Paints a file window's winbar, the row above its text: one space,
    # the buffer's path (the scratch title or [No Name]), and, when the
    # shared SymbolRequest holds that buffer's symbols, SEPARATOR (or
    # ASCII_SEPARATOR under option.icons ascii) and the
    # name of each symbol spanning the window's cursor row in the order
    # held, outermost first, then a space; all in the quiet TabLine except
    # the last name of the current window's, the innermost symbol or else
    # the path, bold in TabLineName, no accent fill, the rest of the row in
    # TabLineFill, cut at the window's right edge. Every string written is
    # already stored, so a winbar costs no object per frame.
    #
    # The winbar of a reading view is drawn on the page's background: one
    # space, the viewed file's name (the last part of the path in the
    # buffer's title) in the text color, the separator in the faint tone,
    # and the section, the text of the nearest heading at or above the
    # window's cursor row (Buffer#outline), in the dim tone; with no heading
    # there, the view's title, its first level-one heading (Buffer#levels),
    # and with no title the name alone. A section wider than the room left
    # is cut from the left: an ellipsis (ELLIPSIS, or ELLIPSIS_ASCII when
    # ascii) and the end of the text that fits, the blanks it starts with
    # dropped, in the same tone. The tones
    # are the markup groups of those roles.
    class Winbar
      SEPARATOR = " › "
      ASCII_SEPARATOR = " > "
      ELLIPSIS = "…"
      ELLIPSIS_ASCII = "..."
      # The tones of a reading view's winbar: the text color, faint, dim.
      READING_NAME = Domain::Highlight::MARKUP_HEADING
      READING_MARK = Domain::Highlight::MARKUP_MARK
      READING_SECTION = Domain::Highlight::MARKUP_MINOR

      attr_reader :symbols #: Domain::SymbolRequest

      #: (symbols: Domain::SymbolRequest) -> void
      def initialize(symbols:)
        @symbols = symbols
      end

      # Paints the winbar of the window on the frame row, the symbols
      # joined by ASCII_SEPARATOR when ascii.
      #: (Domain::Frame, Domain::Window, Integer, bool, bool) -> void
      def paint(frame, window, row, current, ascii)
        x = window.col
        limit = x + window.width
        return paint_reading(frame, window, row, ascii) if window.buffer.reading?
        frame.blank(row, x, limit)
        frame.fill(row, x, limit, Domain::Highlight::TAB_LINE_FILL)
        quiet = Domain::Highlight::TAB_LINE
        accent = Domain::Highlight::TAB_LINE_NAME
        buffer = window.buffer
        name = buffer.display_name
        ask = @symbols
        shown = ask.held?(buffer.id)
        cursor_row = window.cursor.row
        # The index of the innermost symbol spanning the cursor row.
        focus = -1
        if shown
          i = 0
          while i < ask.count
            focus = i if ask.spans?(i, cursor_row)
            i += 1
          end
        end
        c = frame.put_within(row, x, " ", quiet, limit)
        c = frame.put_within(row, c, name.nil? ? Domain::Messages::NO_NAME : name, current && focus < 0 ? accent : quiet, limit)
        if shown
          separator = ascii ? ASCII_SEPARATOR : SEPARATOR
          i = 0
          while i < ask.count && c < limit
            if ask.spans?(i, cursor_row)
              c = frame.put_within(row, c, separator, quiet, limit)
              c = frame.put_within(row, c, ask.name_at(i), current && i == focus ? accent : quiet, limit)
            end
            i += 1
          end
        end
        frame.put_within(row, c, " ", quiet, limit)
      end

      private

      # Paints the winbar of a reading view on the frame row.
      #: (Domain::Frame, Domain::Window, Integer, bool) -> void
      def paint_reading(frame, window, row, ascii)
        x = window.col
        limit = x + window.width
        buffer = window.buffer
        frame.blank(row, x, limit)
        frame.fill(row, x, limit, Domain::Highlight::NORMAL)
        title = buffer.title
        c = frame.put_from(row, x + 1, title, buffer.reading_name_start, READING_NAME, limit)
        found = section_row(buffer.outline, window.cursor.row)
        found = title_row(buffer.levels, buffer.outline) if found < 0
        return if found < 0
        c = frame.put_within(row, c, ascii ? ASCII_SEPARATOR : SEPARATOR, READING_MARK, limit)
        section = buffer.outline[found]
        if Domain::DisplayWidth.text_width(section, 0) <= limit - c
          frame.put_within(row, c, section, READING_SECTION, limit)
        else
          c = frame.put_within(row, c, ascii ? ELLIPSIS_ASCII : ELLIPSIS, READING_SECTION, limit)
          from = tail_start(section, limit - c)
          from += 1 while from < section.bytesize && section.getbyte(from) == 32
          frame.put_from(row, c, section, from, READING_SECTION, limit)
        end
      end

      # The row of the view's title, its first heading of level one, -1 for
      # none.
      #: (Array[Integer], Array[String]) -> Integer
      def title_row(levels, outline)
        i = 0
        while i < levels.length && i < outline.length
          return i if levels[i] == 1
          i += 1
        end
        -1
      end

      # The byte where the end of the text starts that takes at most room
      # cells.
      #: (String, Integer) -> Integer
      def tail_start(text, room)
        bytes = text.bytesize
        from = 0
        while from < bytes && Domain::DisplayWidth.text_width(text, from) > room
          raw = text.getbyte(from).to_i
          from += raw < 0x80 ? 1 : Domain::Utf8.size_at(text, from, bytes)
        end
        from
      end

      # The row of the nearest heading at or above row in the outline, -1
      # for none.
      #: (Array[String], Integer) -> Integer
      def section_row(outline, row)
        i = row < outline.length ? row : outline.length - 1
        i -= 1 while i >= 0 && outline[i].empty?
        i
      end
    end
  end
end
