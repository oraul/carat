require_relative "decoded_line"
require_relative "float_window"
require_relative "line_cache"
require_relative "markdown_text"

module Carat
  module Domain
    # The rows of a wrapping float (a plugin's open_float with wrap): which
    # piece of which line each row of its window shows, built from the
    # window's top down, one row at a time, so a line whose rows pass the
    # bottom shows the rows that fit and a log of thousands of lines costs
    # no more than its window.
    #
    # Every line of such a float starts with LEAD cells, its mark column
    # (the plugin's mark or two spaces); the text is what follows. A line
    # wider than the window's text room, the width less LEAD, goes on
    # further rows: each is a piece of the text after the hang, the smaller
    # of the line's indent (its leading spaces), HANG_LIMIT, and half the
    # room, the piece then holding that much less, and the painter puts the
    # mark and a space in the mark column of each further row. A piece ends
    # after the last space or one of `, ( .` (MarkdownText.wrap_break?)
    # that follows some text and lies within the last WRAP_WINDOW cells of
    # its room, else on a character boundary at the room's end, so a wide
    # character is never split; the spaces after a break open no piece, and
    # nothing is cut sideways. The rule is the reading view's band rule.
    #
    # pieces is four integers a row: the line, the display column its piece
    # starts on (0 for the first piece, which holds the mark column), the
    # column after its last cell, and the hang. It is built again only when
    # piece_key, the integers it was built from, differs from the float's
    # now: the window's top, its size, the buffer's change counters and
    # line count, and the tabstop. The float's own pair is made at its first
    # build, the float holding the shared empty pair (FloatWindow::NO_PIECES)
    # until then, and nothing is allocated once the arrays have grown to the
    # window.
    module FloatWrap
      # The cells of the mark column at the start of every line.
      LEAD = 2
      HANG_LIMIT = MarkdownText::HANG_LIMIT
      WRAP_WINDOW = MarkdownText::WRAP_WINDOW
      # The mark of a further row, the hooked arrow, and its ASCII form.
      MARK = 0x21AA
      ASCII_MARK = 0x3E
      # The integers a row takes in pieces.
      STRIDE = 4

      # The pieces of the float's rows from its window's top, built again
      # when the float's key says they are stale.
      #: (FloatWindow, LineCache, Integer) -> Array[Integer]
      def self.pieces(float, cache, tabstop)
        return float.pieces if current?(float, tabstop)
        if float.piece_key.length == 0
          float.piece_key = Array.new(0, 0)
          float.pieces = Array.new(0, 0)
        end
        key = float.piece_key
        window = float.window
        buffer = window.buffer
        key.clear
        key << window.top
        key << window.width
        key << window.height
        key << buffer.changes
        key << buffer.closed_count
        key << buffer.line_count
        key << tabstop
        out = float.pieces
        out.clear
        room = window.width - LEAD
        room = 1 if room < 1
        limit = window.height * STRIDE
        line = window.top
        while out.length < limit && line < buffer.line_count
          add_line(out, cache.fetch(buffer.line(line), tabstop), line, room, limit)
          line += 1
        end
        out
      end

      # Whether the float's pieces were built from what the window and the
      # buffer hold now.
      #: (FloatWindow, Integer) -> bool
      def self.current?(float, tabstop)
        key = float.piece_key
        return false unless key.length == 7
        window = float.window
        buffer = window.buffer
        key[0] == window.top && key[1] == window.width && key[2] == window.height && key[3] == buffer.changes && key[4] == buffer.closed_count && key[5] == buffer.line_count && key[6] == tabstop
      end

      # Adds the rows of one line to out, up to limit integers: its first
      # piece from display column 0, holding the mark column, then each
      # further piece after the hang.
      #: (Array[Integer], DecodedLine, Integer, Integer, Integer) -> void
      def self.add_line(out, decoded, line, room, limit)
        size = decoded.size
        first_char = decoded.index_at(LEAD)
        blanks = first_char
        blanks += 1 while blanks < size && decoded.code(blanks) == 0x20
        hang = blanks - first_char
        hang = HANG_LIMIT if hang > HANG_LIMIT
        hang = room / 2 if hang > room / 2
        start = first_char
        first = true
        while out.length < limit
          cap = first ? room : room - hang
          cap = 1 if cap < 1
          base = decoded.col(start)
          stop = start
          seen = false
          broke = false
          kept = start
          while stop < size
            used = decoded.col(stop + 1) - base
            break if used > cap && stop > start
            code = decoded.code(stop)
            stop += 1
            seen = true if code != 0x20
            if seen && MarkdownText.wrap_break?(code) && used + WRAP_WINDOW > cap
              broke = true
              kept = stop
            end
          end
          if stop < size && broke
            stop = kept
          else
            broke = false
          end
          out << line
          out << (first ? 0 : base)
          out << decoded.col(stop)
          out << (first ? 0 : hang)
          return if stop >= size
          if broke
            stop += 1 while stop < size && decoded.code(stop) == 0x20
            return if stop >= size
          end
          start = stop
          first = false
        end
      end
    end
  end
end
