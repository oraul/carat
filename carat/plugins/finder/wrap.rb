require_relative "../../plugin_api"
require_relative "safe_text"

module Carat
  module Plugins
    module Finder
      # The rows a preview line takes in the host's wrapping float: the
      # host breaks a line wider than the preview's text room on further
      # rows (FloatOptions#wrap), and the grep preview, which centres its
      # hit's first row, has to know how many rows the lines around the hit
      # take. This counts them by the host's own rule, which a plugin cannot
      # reach: a row holds at most room cells, a further row room less the
      # hang, min(the indent, HANG_LIMIT, room / 2); a row ends after the
      # last space or one of `, ( .` that follows some text and lies within
      # its last WINDOW cells, else on a character boundary at the room's
      # end; the spaces after a break open no row.
      module Wrap
        HANG_LIMIT = 24
        WINDOW = 16

        # The rows of the safe text from its character index from on, room
        # cells wide: 1 for an empty text or room under 1. Plain ASCII is
        # read by bytes and allocates nothing.
        #: (String, Integer, Integer) -> Integer
        def self.rows(text, from, room)
          return 1 if room < 1
          plain = SafeText.plain?(text)
          size = text.length
          size = text.bytesize if plain
          return 1 if from >= size
          return 1 if plain && size - from <= room
          blanks = from
          blanks += 1 while blanks < size && code_at(text, blanks, plain) == 0x20
          hang = blanks - from
          hang = HANG_LIMIT if hang > HANG_LIMIT
          hang = room / 2 if hang > room / 2
          rows = 0
          start = from
          first = true
          while true
            rows += 1
            cap = first ? room : room - hang
            cap = 1 if cap < 1
            used = 0
            stop = start
            seen = false
            broke = false
            kept = start
            while stop < size
              code = code_at(text, stop, plain)
              cells = SafeText.char_cells(code)
              break if used + cells > cap && stop > start
              used += cells
              stop += 1
              seen = true if code != 0x20
              if seen && break?(code) && used + WINDOW > cap
                broke = true
                kept = stop
              end
            end
            if stop < size && broke
              stop = kept
            else
              broke = false
            end
            return rows if stop >= size
            stop += 1 while broke && stop < size && code_at(text, stop, plain) == 0x20
            return rows if stop >= size
            start = stop
            first = false
          end
          rows
        end

        # The code point at the character index.
        #: (String, Integer, bool) -> Integer
        def self.code_at(text, i, plain)
          return text.getbyte(i).to_i if plain
          text[i, 1].to_s.ord
        end

        # Whether a character ends a row after itself: a space, a comma, an
        # opening parenthesis, or a full stop.
        #: (Integer) -> bool
        def self.break?(code)
          code == 0x20 || code == 0x2C || code == 0x28 || code == 0x2E
        end
      end
    end
  end
end
