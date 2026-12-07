require_relative "../../domain/editor_state"
require_relative "../../domain/mode"
require_relative "../../domain/palette"
require_relative "../../domain/fuzzy_match"
require_relative "../../domain/display_width"
require_relative "../../domain/buffer"
require_relative "../../domain/syntax_line"
require_relative "../../domain/highlight"
require_relative "../../domain/window"
require_relative "../../domain/float_spec"
require_relative "../../domain/float_window"
require_relative "../windows/open_float"
require_relative "../windows/close_float"

module Carat
  module UseCases
    # Keeps the command palette's float in step after each key while the
    # palette follows: once the mode left the command line (Enter, Esc)
    # the palette closes with its float; otherwise a changed text filters
    # the entries again through FuzzyMatch (the better of the name's and
    # the description's score, a leading ":" of the text dropped, equal
    # scores in the table's order, every entry for an empty text) and
    # selects the first, and a changed text or selection reopens the
    # float: a bordered menu titled "Commands" and the counts of the
    # matches and of the entries (the finder's form, "Commands 12/87"),
    # near the top of the editor, its first row the query, the prompt
    # Palette::PROMPT and the typed text, where the cursor stands while
    # the command line stays blank, then the rows around the selection, each the description, its readable
    # label, then the dotted name, left out when the label would get under
    # LABEL_MIN cells, and the key on the right, left out when the label
    # would get under KEY_WIDTH cells, in columns measured in cells, a
    # text cut to its column ending in CUT (CUT_ASCII under
    # option.icons ascii), the name in PmenuExtra and the matched
    # characters of the field that ranked the entry in PmenuMatch (their
    # Sel forms on the selected row), "No match" when nothing matches.
    # The float is one column narrower and one row shorter than its place,
    # which holds the depth step the painter draws under it (STEP).
    # Every row stands on the anatomy of the list floats (design section
    # 9): the pad cell the painter keeps, then INSET cells (SPACE) kept
    # for the selected row's bar, which the painter draws in the first of
    # them (the float is barred), then the columns, so the text starts
    # where the query's typed text does; a text area under MIN_INSET cells
    # keeps its cells for the label, and its float is not barred.
    class FollowPalette
      Z = 960
      MAX_ROWS = 14
      MAX_WIDTH = 89
      NAME_WIDTH = 30
      KEY_WIDTH = 12
      LABEL_MIN = 20
      CUT = "\u2026"
      CUT_ASCII = ">"
      TITLE = "Commands"
      QUERY_ROWS = 1
      EMPTY = "No match"
      SPACE = "  "
      STEP = 1
      INSET = 2
      MIN_INSET = 8
      private_constant :SPACE, :STEP, :INSET, :MIN_INSET, :Z, :MAX_ROWS, :MAX_WIDTH, :NAME_WIDTH, :KEY_WIDTH, :LABEL_MIN, :CUT, :CUT_ASCII, :TITLE, :QUERY_ROWS, :EMPTY

      # @rbs @palette: Domain::Palette
      # @rbs @open_float: OpenFloat
      # @rbs @close_float: CloseFloat

      #: (palette: Domain::Palette, open_float: OpenFloat, close_float: CloseFloat) -> void
      def initialize(palette:, open_float:, close_float:)
        @palette = palette
        @open_float = open_float
        @close_float = close_float
      end

      #: (Domain::EditorState) -> void
      def call(state)
        palette = @palette
        unless palette.active && state.mode == Domain::Mode::CMDLINE
          palette.active = false
          close(state)
          return
        end
        text = state.cmdline
        filter(text) if palette.shown_selected < 0 || text != palette.query
        return if palette.float_id != 0 && palette.shown_query == text && palette.shown_selected == palette.selected
        close(state)
        show(state)
      end

      private

      #: (Domain::EditorState) -> void
      def close(state)
        palette = @palette
        return if palette.float_id == 0
        @close_float.call(state, palette.float_id)
        palette.float_id = 0
      end

      # Filters the entries for the text, best first, keeping which field
      # ranked each, and selects the first.
      #: (String) -> void
      def filter(text)
        palette = @palette
        query = bare(text)
        names = palette.names
        descriptions = palette.descriptions
        matches = []
        fields = []
        scores = []
        i = 0
        while i < names.length
          score = 0
          field = 0
          unless query.empty?
            a = Domain::FuzzyMatch.score(query, bare(names[i]))
            b = Domain::FuzzyMatch.score(query, descriptions[i])
            score = a >= b ? a : b
            field = a >= b ? 0 : 1
          end
          if score >= 0
            at = scores.length
            at -= 1 while at > 0 && scores[at - 1] < score
            scores.insert(at, score)
            matches.insert(at, i)
            fields.insert(at, field)
          end
          i += 1
        end
        palette.matches = matches
        palette.fields = fields
        palette.query = text
        palette.selected = 0
      end

      # The text without its leading colons.
      #: (String) -> String
      def bare(text)
        out = text
        out = out.byteslice(1, out.bytesize - 1).to_s while out.start_with?(":")
        out
      end

      #: (Domain::EditorState) -> void
      def show(state)
        palette = @palette
        room = state.screen_rows - 6
        return if room < QUERY_ROWS + 1 || state.screen_cols < 8
        width = Domain::FloatWindow.text_room(state.screen_cols, state.options.winborder) - STEP
        width = MAX_WIDTH if width > MAX_WIDTH
        matches = palette.matches
        list = matches.length
        list = MAX_ROWS if list > MAX_ROWS
        list = room - QUERY_ROWS if list > room - QUERY_ROWS
        list = 1 if list < 1
        top = palette.selected - list + 1
        top = 0 if top < 0
        cut = state.options.icons == "ascii" ? CUT_ASCII : CUT
        lines = rows(top, list, width, cut)
        styled = matches.empty? ? Domain::SyntaxLines::NONE : styles(top, lines, width)
        query = query_row(state.cmdline, width)
        lines.insert(0, query)
        styled.insert_first(Domain::SyntaxLine.new(text: query, start: 0, tokens: Array.new(0, 0), end_state: 0)) unless matches.empty?
        height = lines.length
        title = "#{TITLE} #{matches.length}/#{palette.names.length}"
        spec = Domain::FloatSpec.new(anchor: "editor", row: 2, col: 0, height: height, width: width, border: true, title: title, z: Z)
        buffer = Domain::Buffer.new(lines: lines, path: nil, line_ending: "\n")
        buffer.owner = Domain::Palette::OWNER
        buffer.styles = styled unless matches.empty?
        float = Domain::FloatWindow.new(window: Domain::Window.new(buffer: buffer), spec: spec)
        float.centered = true
        float.modal = true
        float.barred = inset_of(width) > 0
        float.selected = matches.empty? ? -1 : palette.selected - top + QUERY_ROWS
        return unless @open_float.call(state, float, false).ok
        palette.float_id = float.id
        palette.shown_query = palette.query
        palette.shown_selected = palette.selected
      end

      # The query row: the prompt and the typed text, cut to the width.
      #: (String, Integer) -> String
      def query_row(text, width)
        Domain::DisplayWidth.cut(Domain::Palette::PROMPT + text, width)
      end

      # The rows of the matches from top, the description, the name and the
      # key when each has room, the key on the right, in columns cut to the
      # width, a cut marked with cut.
      #: (Integer, Integer, Integer, String) -> Array[String]
      def rows(top, height, width, cut)
        palette = @palette
        matches = palette.matches
        lines = []
        inset = inset_of(width)
        if matches.empty?
          lines << (inset > 0 ? SPACE + EMPTY : EMPTY)
          return lines
        end
        room = label_room(width) - inset
        named = named?(width)
        keyed = keyed?(width)
        r = top
        while r < top + height && r < matches.length
          entry = matches[r]
          lead = inset > 0 ? SPACE : ""
          line = lead + pad(palette.descriptions[entry], room, cut)
          line << pad(palette.names[entry], NAME_WIDTH, cut) if named
          line << pad(palette.keys[entry], KEY_WIDTH, cut) if keyed
          lines << Domain::DisplayWidth.cut(line, width)
          r += 1
        end
        lines
      end

      # A style per row of the lines, the matches from top: the runs of
      # the matched characters of the description in PmenuMatch when it
      # ranked the entry, then, when the name shows, its column in
      # PmenuExtra and the runs of its matched characters when it ranked
      # the entry, their Sel forms on the selected row. A cut mark is never
      # marked.
      #: (Integer, Array[String], Integer) -> Domain::SyntaxLines
      def styles(top, lines, width)
        palette = @palette
        query = bare(palette.query)
        inset = inset_of(width)
        room = label_room(width) - inset
        named = named?(width)
        out = Domain::SyntaxLines.new
        i = 0
        while i < lines.length
          r = top + i
          entry = palette.matches[r]
          selected = r == palette.selected
          name = palette.names[entry]
          description = palette.descriptions[entry]
          field = palette.fields[r]
          tokens = Array.new(0, 0)
          mark(tokens, query, description, 0, inset, char_count(description, kept_bytes(description, room)), selected) if field == 1
          if named
            # The name's column starts at the row's first character past
            # the label's cells and ends at the key's; counted on the row,
            # so nothing is built again.
            line = lines[i]
            from = char_count(line, Domain::DisplayWidth.bytes_within(line, inset + room))
            tokens << from
            tokens << char_count(line, Domain::DisplayWidth.bytes_within(line, inset + room + NAME_WIDTH)) - from
            tokens << (selected ? Domain::Highlight::POPUP_MENU_EXTRA_SELECTED : Domain::Highlight::POPUP_MENU_EXTRA)
            mark(tokens, query, name, name.start_with?(":") ? 1 : 0, from, char_count(name, kept_bytes(name, NAME_WIDTH)), selected) if field == 0
          end
          out.add(Domain::SyntaxLine.new(text: lines[i], start: 0, tokens: tokens, end_state: 0))
          i += 1
        end
        out
      end

      # The cells before the columns of a row of a text area of width
      # cells: INSET, none under MIN_INSET.
      #: (Integer) -> Integer
      def inset_of(width)
        width >= MIN_INSET ? INSET : 0
      end

      # Whether the name has its column: the label keeps LABEL_MIN cells
      # beside it and the key.
      #: (Integer) -> bool
      def named?(width)
        width - NAME_WIDTH - KEY_WIDTH >= LABEL_MIN
      end

      # Whether the key has its column: the label keeps at least as many
      # cells beside it, so a row shows its label at every width.
      #: (Integer) -> bool
      def keyed?(width)
        width - KEY_WIDTH >= KEY_WIDTH
      end

      # The cells of the label's column: what the name and the key leave,
      # what the key leaves when the name is left out, or the whole width
      # when the key is left out too.
      #: (Integer) -> Integer
      def label_room(width)
        return width - NAME_WIDTH - KEY_WIDTH if named?(width)
        keyed?(width) ? width - KEY_WIDTH : width
      end

      # Adds a token per run of the characters of text the query matched,
      # counted in whole characters, from skip bytes on, below limit
      # characters, at column from of the row, in PmenuMatch or on the
      # selected row PmenuMatchSel.
      #: (Array[Integer], String, String, Integer, Integer, Integer, bool) -> void
      def mark(tokens, query, text, skip, from, limit, selected)
        return if query.empty?
        field = skip > 0 ? text.byteslice(skip, text.bytesize - skip).to_s : text
        found = Domain::FuzzyMatch.positions(query, field)
        group = selected ? Domain::Highlight::POPUP_MENU_MATCH_SELECTED : Domain::Highlight::POPUP_MENU_MATCH
        i = 0
        while i < found.length
          # A run is consecutive matched bytes; it is drawn from the
          # character holding its first byte to the one holding its last.
          at = char_count(text, found[i] + skip + 1) - 1
          break if at >= limit
          run = 1
          run += 1 while i + run < found.length && found[i + run] == found[i] + run
          stop = char_count(text, found[i + run - 1] + skip + 1)
          stop = limit if stop > limit
          tokens << from + at
          tokens << stop - at
          tokens << group
          i += run
        end
      end

      # The characters in the first bytes of text: the bytes that start one.
      #: (String, Integer) -> Integer
      def char_count(text, bytes)
        count = 0
        i = 0
        while i < bytes
          count += 1 if (text.getbyte(i).to_i & 0xC0) != 0x80
          i += 1
        end
        count
      end

      # The bytes of text a column of width cells shows: all of them when
      # it fits in a cell less, else up to a character boundary that
      # leaves a cell for the cut mark and one for the space after it.
      #: (String, Integer) -> Integer
      def kept_bytes(text, width)
        return text.bytesize if Domain::DisplayWidth.text_width(text, 0) < width
        Domain::DisplayWidth.bytes_within(text, width < 3 ? width - 1 : width - 2)
      end

      # The text in a column of width cells: what it shows, cut followed
      # by the mark, then padded with spaces to the width, so at least one
      # space follows it, in one step: the spaces the cells lack added by
      # character count. One new string, a cut adding its slice.
      #: (String, Integer, String) -> String
      def pad(text, width, cut)
        cell = text
        size = kept_bytes(text, width)
        if size < text.bytesize
          cell = text.byteslice(0, size).to_s
          cell << cut if width >= 3
        end
        used = Domain::DisplayWidth.text_width(cell, 0)
        cell.ljust(used < width ? cell.length + width - used : cell.length)
      end
    end
  end
end
