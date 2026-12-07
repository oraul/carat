require_relative "../domain/editor_state"
require_relative "../domain/buffer"
require_relative "../domain/frame"
require_relative "../domain/highlight"
require_relative "../domain/display_width"
require_relative "../domain/icons"
require_relative "../domain/messages"
require_relative "../domain/mode"
require_relative "../domain/plugin_ui"
require_relative "../domain/reading_links"
require_relative "../domain/status_slots"

module Carat
  module Adapters
    # Paints the one status bar across a frame row, as Neovim's
    # laststatus=3, for the current window: the mode pill, the file with
    # the modified icon, the git branch, and the diagnostics counts at the
    # left; the plugins' segments, the progress of long work (its label, a
    # dim ellipsis, and one spinner cell, once the work has run a moment),
    # the lsp slot, the file type, the position, and the percent at the
    # right end. The pill is PILL_CELLS cells for every mode, its name
    # left-aligned from column 1, and the file stands at column 11, after
    # PILL_GAP empty cells. Each other segment is its text with a space on
    # each side, and one more cell before it where an independent group
    # starts (GAP), so the bar has no separator glyphs: two cells between
    # the position and the percent, three between the other groups. The
    # bar shows seven kinds of segment: the pill, the file, the branch,
    # the counts, the server, the file type only when no server names it,
    # and the position; the percent only as NN%, never as All, Top, or
    # Bot; and no encoding, carat reading only utf-8. A window that holds
    # no file (a scratch list, the explorer) shows the pill, its name, and
    # the branch. The file name and the position lead in StatusLine, bold; the
    # folder before the name, the branch, the plugins' segments, the
    # progress label, the server's name, the file type, and
    # the percent step back in StatusLineDim, the quiet PANEL_DIM text, so
    # the bold runs are the file and the position. The pill of normal
    # mode is a quiet fill, a strong one meaning another mode. The
    # server's state is shown by its name, an ellipsis while it starts,
    # and the error glyph before the name of a crash, with no dot, and
    # the command a crash or an untrusted directory names after it. An
    # empty slot (branch, diagnostics, lsp, file type, a plugin without
    # a segment) takes no cells but keeps its place in the order.
    #
    # The bar of a reading view has no file, file type, or
    # position: after the pill it holds READING_TEXT in the quiet
    # StatusLineDim at column 11, and at the right end the
    # percent (All, Top, Bot, or NN%), also quiet, with its cell of
    # padding; the other segments keep their places. With its cursor on a
    # link, the target of the link follows reading, dim, as an independent
    # group of the lowest priority, cut at LINK_CELLS cells with the set's
    # ellipsis; the bar keeps the text it cut for the link it last showed.
    #
    # When the segments are wider than the row, the one of lowest
    # priority is dropped, the later one on a tie, until the rest fit;
    # the mode and the file are never dropped but cut at the edge. The
    # widths are counted from the texts and digits and the pieces written
    # straight into the frame, the entries kept in integer arrays that
    # are refilled each time, so a bar costs no object per frame.
    class StatusBar
      MODE = 0
      FILE = 1
      BRANCH = 2
      DIAGNOSTICS = 3
      PLUGIN = 4
      LSP = 5
      FILETYPE = 6
      POSITION = 7
      PERCENT = 8
      PROGRESS = 9
      READING = 10
      LINK = 11

      # The priority of each kind by its number; a plugin's segment has
      # its own.
      PRIORITIES = [100, 90, 40, 70, 0, 60, 30, 80, 50, 35, 90, 25]

      # The cells of the mode pill, whatever the mode: a space, the name
      # left-aligned, and the fill to the ninth cell.
      PILL_CELLS = 9
      # The cells between the pill and the file, or the reading label, so
      # that it stands at column 11.
      PILL_GAP = 2
      # What the bar of a reading view says in place of the file.
      READING_TEXT = "reading"
      # The most cells of a link's target the bar shows.
      LINK_CELLS = 48
      # The cells before a segment that starts an independent group: with
      # the segment's own padding, three cells between groups.
      GAP = 1
      # The spinner's frames, one cell each: braille dots, four a second,
      # and the ASCII set under option.icons ascii and NO_COLOR.
      SPINNER = ["⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏"]
      SPINNER_ASCII = ["|", "/", "-", "\\"]
      # The ellipsis after the progress label, and its ASCII form.
      ELLIPSIS = "…"
      ELLIPSIS_ASCII = "..."

      attr_reader :plugin_ui #: Domain::PluginUi
      attr_reader :slots #: Domain::StatusSlots
      attr_reader :plain #: bool

      # @rbs @kinds: Array[Integer]
      # @rbs @widths: Array[Integer]
      # @rbs @priorities: Array[Integer]
      # @rbs @shown: Array[Integer]
      # @rbs @plugin_index: Array[Integer]
      # @rbs @link_text: String
      # @rbs @link_links: Domain::ReadingLinks
      # @rbs @link_index: Integer
      # @rbs @link_ascii: bool
      # @rbs @link_cache: String

      #: (plugin_ui: Domain::PluginUi, slots: Domain::StatusSlots) -> void
      def initialize(plugin_ui:, slots:)
        @plugin_ui = plugin_ui
        @slots = slots
        @plain = false
        @kinds = []
        @widths = []
        @priorities = []
        @shown = []
        @plugin_index = []
        @link_text = ""
        @link_links = Domain::Buffer::NO_LINKS
        @link_index = -1
        @link_ascii = false
        @link_cache = ""
      end

      # Paints the bar on row of a frame cols wide for the state's current
      # window.
      #: (Domain::Frame, Integer, Integer, Domain::EditorState) -> void
      def paint(frame, row, cols, state)
        collect(state)
        fit(cols)
        frame.blank(row, 0, cols)
        frame.fill(row, 0, cols, Domain::Highlight::STATUS)
        x = 0
        right = 0
        i = 0
        while i < @kinds.length
          if @shown[i] == 1
            if left?(@kinds[i])
              x = paint_entry(frame, row, x, cols, i, state)
            else
              right += @widths[i]
            end
          end
          i += 1
        end
        x = cols - right if cols - right > x
        i = 0
        while i < @kinds.length
          x = paint_entry(frame, row, x, cols, i, state) if @shown[i] == 1 && !left?(@kinds[i])
          i += 1
        end
      end

      # Draws the progress with ASCII glyphs and no color when plain, as
      # NO_COLOR asks.
      #: (bool) -> void
      def plain=(value)
        @plain = value
      end

      # The pill text of a mode.
      #: (Symbol) -> String
      def self.mode_name(mode)
        return "INSERT" if mode == Domain::Mode::INSERT
        return "VISUAL" if mode == Domain::Mode::VISUAL
        return "V-LINE" if mode == Domain::Mode::VISUAL_LINE
        return "V-BLOCK" if mode == Domain::Mode::VISUAL_BLOCK
        return "REPLACE" if mode == Domain::Mode::REPLACE
        return "PENDING" if mode == Domain::Mode::OPERATOR_PENDING
        return "COMMAND" if mode == Domain::Mode::CMDLINE
        "NORMAL"
      end

      # The pill group of a mode.
      #: (Symbol) -> Integer
      def self.mode_group(mode)
        return Domain::Highlight::STATUS_MODE_INSERT if mode == Domain::Mode::INSERT
        return Domain::Highlight::STATUS_MODE_VISUAL if Domain::Mode.visual?(mode)
        return Domain::Highlight::STATUS_MODE_REPLACE if mode == Domain::Mode::REPLACE
        return Domain::Highlight::STATUS_MODE_COMMAND if mode == Domain::Mode::CMDLINE
        Domain::Highlight::STATUS_MODE_NORMAL
      end

      # The group of the lsp slot's hint in a state: a crash is an error,
      # every other state quiet; the slot's own marks are the state's name,
      # glyph, and ellipsis, not a color.
      #: (Symbol) -> Integer
      def self.lsp_group(lsp_state)
        return Domain::Highlight::STATUS_LSP_ERROR if lsp_state == :crashed
        Domain::Highlight::STATUS_DIM
      end

      private

      # Fills the entries in order with each present segment's width and
      # priority, all shown.
      #: (Domain::EditorState) -> void
      def collect(state)
        @kinds.clear
        @widths.clear
        @priorities.clear
        @shown.clear
        @plugin_index.clear
        window = state.window
        buffer = window.buffer
        set = state.options.icons
        slots = @slots
        reading = buffer.reading?
        scratch = buffer.scratch? && !reading
        add(MODE, PILL_CELLS, -1)
        if reading
          add(READING, PILL_GAP + READING_TEXT.length + 1, -1)
          @link_text = link_text(buffer, window.cursor, set)
          add(LINK, text_width(@link_text) + 2, -1) unless @link_text.empty?
        else
          file = PILL_GAP + text_width(file_name(buffer)) + 1
          file += 1 + text_width(Domain::Icons.glyph("modified", set)) if buffer.modified?
          add(FILE, file, -1)
        end
        add(BRANCH, text_width(Domain::Icons.glyph("git", set)) + text_width(slots.branch) + 3, -1) unless slots.branch.empty?
        add(DIAGNOSTICS, diagnostics_width(set), -1) if slots.diagnostics? && !scratch
        ui = @plugin_ui
        k = 0
        while k < ui.owners.length
          add(PLUGIN, text_width(ui.text_at(k)) + 2, k)
          k += 1
        end
        add(PROGRESS, progress_width(state), -1) if slots.progress_shown?
        add(LSP, lsp_width(set), -1) if slots.lsp? && !scratch
        add(FILETYPE, text_width(buffer.filetype) + 2, -1) unless reading || scratch || slots.lsp? || buffer.filetype.empty?
        cursor = window.cursor
        add(POSITION, Domain::Frame.digits(cursor.row + 1) + Domain::Frame.digits(cursor.col + 1) + 3, -1) unless reading || scratch
        percent = percent_of(window)
        add(PERCENT, (percent >= 0 ? Domain::Frame.digits(percent) + 1 : 3) + 2, -1) if !scratch && (reading || percent >= 0)
      end

      #: (Integer, Integer, Integer) -> void
      def add(kind, width, plugin)
        @kinds << kind
        @widths << (gap?(kind) ? width + GAP : width)
        @priorities << (plugin >= 0 ? @plugin_ui.priorities[plugin] : PRIORITIES[kind])
        @shown << 1
        @plugin_index << plugin
      end

      # Whether the segment of the kind is drawn from the left, in order
      # after the pill: the file or the reading label, the branch, and the
      # diagnostics; every other one is packed against the right end.
      #: (Integer) -> bool
      def left?(kind)
        kind <= DIAGNOSTICS || kind == READING || kind == LINK
      end

      # Whether a segment of the kind starts an independent group, so a
      # cell of gap goes before it: every one but the pill, which the file
      # follows two cells after, and the percent, which follows the
      # position two cells after.
      #: (Integer) -> bool
      def gap?(kind)
        kind != MODE && kind != FILE && kind != PERCENT && kind != READING
      end

      # Drops the entry of lowest priority, the later one on a tie, while
      # the shown ones are wider than cols; never the mode or the file.
      #: (Integer) -> void
      def fit(cols)
        total = 0
        i = 0
        while i < @widths.length
          total += @widths[i]
          i += 1
        end
        while total > cols
          lowest = -1
          i = 0
          while i < @kinds.length
            if @shown[i] == 1 && @kinds[i] > FILE
              lowest = i if lowest < 0 || @priorities[i] <= @priorities[lowest]
            end
            i += 1
          end
          return if lowest < 0
          @shown[lowest] = 0
          total -= @widths[lowest]
        end
      end

      # Paints entry i from column x, cut at limit, and returns the column
      # after it.
      #: (Domain::Frame, Integer, Integer, Integer, Integer, Domain::EditorState) -> Integer
      def paint_entry(frame, row, x, limit, i, state)
        hl = Domain::Highlight::STATUS
        kind = @kinds[i]
        window = state.window
        buffer = window.buffer
        set = state.options.icons
        slots = @slots
        x = frame.put_within(row, x, " ", hl, limit) if gap?(kind)
        if kind == MODE
          hl = StatusBar.mode_group(state.mode)
          x = frame.put_within(row, x, " ", hl, limit)
          name = StatusBar.mode_name(state.mode)
          x = frame.put_within(row, x, name, hl, limit)
          fill = PILL_CELLS - 1 - name.length
          while fill > 0
            x = frame.put_within(row, x, " ", hl, limit)
            fill -= 1
          end
          return x
        elsif kind == FILE
          x = put_pill_gap(frame, row, x, limit, hl)
          x = paint_file_name(frame, row, x, limit, buffer, hl)
          if buffer.modified?
            x = frame.put_within(row, x, " ", hl, limit)
            x = frame.put_within(row, x, Domain::Icons.glyph("modified", set), hl, limit)
          end
        elsif kind == READING
          x = put_pill_gap(frame, row, x, limit, hl)
          hl = Domain::Highlight::STATUS_DIM
          x = frame.put_within(row, x, READING_TEXT, hl, limit)
        elsif kind == LINK
          hl = Domain::Highlight::STATUS_DIM
          x = frame.put_within(row, x, " ", hl, limit)
          x = frame.put_within(row, x, @link_text, hl, limit)
        elsif kind == BRANCH
          hl = Domain::Highlight::STATUS_DIM
          x = frame.put_within(row, x, " ", hl, limit)
          x = frame.put_within(row, x, Domain::Icons.glyph("git", set), hl, limit)
          x = frame.put_within(row, x, " ", hl, limit)
          x = frame.put_within(row, x, slots.branch, hl, limit)
        elsif kind == DIAGNOSTICS
          x = paint_count(frame, row, x, limit, slots.errors, "error", Domain::Highlight::STATUS_DIAGNOSTIC_ERROR, set)
          x = paint_count(frame, row, x, limit, slots.warnings, "warning", Domain::Highlight::STATUS_DIAGNOSTIC_WARN, set)
          x = paint_count(frame, row, x, limit, slots.infos, "info", Domain::Highlight::STATUS_DIAGNOSTIC_INFO, set)
          x = paint_count(frame, row, x, limit, slots.hints, "hint", Domain::Highlight::STATUS_DIAGNOSTIC_HINT, set)
          hl = last_count_group
        elsif kind == PLUGIN
          hl = Domain::Highlight::STATUS_DIM
          x = frame.put_within(row, x, " ", hl, limit)
          x = frame.put_within(row, x, @plugin_ui.text_at(@plugin_index[i]), hl, limit)
        elsif kind == PROGRESS
          x = frame.put_within(row, x, " ", hl, limit)
          x = frame.put_within(row, x, slots.progress_label, @plain ? hl : Domain::Highlight::STATUS_DIM, limit)
          x = paint_spinner(frame, row, x, limit, set == "ascii" || @plain, state.options.reducedmotion)
        elsif kind == LSP
          x = paint_lsp(frame, row, x, limit, set)
          hl = StatusBar.lsp_group(slots.lsp_state)
        elsif kind == FILETYPE
          hl = Domain::Highlight::STATUS_DIM
          x = frame.put_within(row, x, " ", hl, limit)
          x = frame.put_within(row, x, buffer.filetype, hl, limit)
        elsif kind == POSITION
          cursor = window.cursor
          x = frame.put_within(row, x, " ", hl, limit)
          x = frame.put_digits_within(row, x, cursor.row + 1, hl, limit)
          x = frame.put_within(row, x, ":", hl, limit)
          x = frame.put_digits_within(row, x, cursor.col + 1, hl, limit)
        else
          hl = Domain::Highlight::STATUS_DIM
          x = frame.put_within(row, x, " ", hl, limit)
          percent = percent_of(window)
          if percent >= 0
            x = frame.put_digits_within(row, x, percent, hl, limit)
            x = frame.put_within(row, x, "%", hl, limit)
          else
            x = frame.put_within(row, x, percent_word(window), hl, limit)
          end
        end
        frame.put_within(row, x, " ", hl, limit)
      end

      # The PILL_GAP empty cells after the pill, from x in hl.
      #: (Domain::Frame, Integer, Integer, Integer, Integer) -> Integer
      def put_pill_gap(frame, row, x, limit, hl)
        n = PILL_GAP
        while n > 0
          x = frame.put_within(row, x, " ", hl, limit)
          n -= 1
        end
        x
      end

      # The target of the link the cursor is on, cut to LINK_CELLS cells
      # with the set's ellipsis, "" when it is on none or on a footnote's
      # mark. The text cut for the last link is kept, so a frame on the
      # same link allocates nothing.
      #: (Domain::Buffer, Domain::Cursor, String) -> String
      def link_text(buffer, cursor, set)
        links = buffer.links
        at = links.at(cursor.row, cursor.col)
        return "" if at < 0 || links.kind(at) != 0
        ascii = set == "ascii"
        return @link_cache if links.equal?(@link_links) && at == @link_index && ascii == @link_ascii
        target = links.target(at)
        ellipsis = ascii ? ELLIPSIS_ASCII : ELLIPSIS
        cut = target
        cut = Domain::DisplayWidth.cut(target, LINK_CELLS - ellipsis.length) + ellipsis if text_width(target) > LINK_CELLS
        @link_links = links
        @link_index = at
        @link_ascii = ascii
        @link_cache = cut
        cut
      end

      # The file name from x: the folder before its last segment in
      # StatusLineDim, the name in hl; returns the column after it. The
      # name is written whole and the folder's cells recolored, so no
      # string is cut.
      #: (Domain::Frame, Integer, Integer, Integer, Domain::Buffer, Integer) -> Integer
      def paint_file_name(frame, row, x, limit, buffer, hl)
        name = file_name(buffer)
        stop = frame.put_within(row, x, name, hl, limit)
        start = buffer.name_start
        return stop if start == 0
        folder = Domain::DisplayWidth.text_width(name, 0) - Domain::DisplayWidth.text_width(name, start)
        c = 0
        while c < folder && x + c < stop
          frame.set_hl(row, x + c, Domain::Highlight::STATUS_DIM)
          c += 1
        end
        stop
      end

      # The lsp slot from x: a space, for a crash the error glyph and a
      # space, the server's name, for a start a space and an ellipsis, and
      # for a crash or an untrusted directory a space and the command it
      # names; all in StatusLineDim but a crash's, which is in the error
      # group, bold red. Returns the column after it, the closing space
      # left to the caller.
      #: (Domain::Frame, Integer, Integer, Integer, String) -> Integer
      def paint_lsp(frame, row, x, limit, set)
        slots = @slots
        state = slots.lsp_state
        hl = StatusBar.lsp_group(state)
        x = frame.put_within(row, x, " ", Domain::Highlight::STATUS_DIM, limit)
        if state == :crashed
          x = frame.put_within(row, x, Domain::Icons.glyph("error", set), hl, limit)
          x = frame.put_within(row, x, " ", hl, limit)
        end
        x = frame.put_within(row, x, slots.lsp_name, hl, limit)
        if starting?(state)
          x = frame.put_within(row, x, " ", Domain::Highlight::STATUS_DIM, limit)
          x = frame.put_within(row, x, set == "ascii" ? ELLIPSIS_ASCII : ELLIPSIS, Domain::Highlight::STATUS_DIM, limit)
        end
        hint = Domain::StatusSlots.hint(state)
        unless hint.empty?
          x = frame.put_within(row, x, " ", hl, limit)
          x = frame.put_within(row, x, hint, hl, limit)
        end
        x
      end

      # Whether the server is on its way up: starting or indexing.
      #: (Symbol) -> bool
      def starting?(state)
        state == :starting || state == :indexing
      end

      # The cells of the lsp slot: a space, the name, a space, and a space
      # more with the set's ellipsis while starting, the error glyph and a
      # space before the name after a crash, the state's hint after a
      # space when it has one, and a space.
      #: (String) -> Integer
      def lsp_width(set)
        slots = @slots
        state = slots.lsp_state
        width = text_width(slots.lsp_name) + 2
        width += text_width(Domain::Icons.glyph("error", set)) + 1 if state == :crashed
        width += 1 + text_width(set == "ascii" ? ELLIPSIS_ASCII : ELLIPSIS) if starting?(state)
        hint = Domain::StatusSlots.hint(state)
        width += 1 + text_width(hint) unless hint.empty?
        width
      end

      # The cells of the progress segment: a space, its label, the ellipsis,
      # a space, the spinner cell, and a space.
      #: (Domain::EditorState) -> Integer
      def progress_width(state)
        ascii = @plain || state.options.icons == "ascii"
        text_width(@slots.progress_label) + text_width(ascii ? ELLIPSIS_ASCII : ELLIPSIS) + 4
      end

      # The ellipsis, dim, and after a space the spinner cell from x: the
      # frame of the clock's time, frame 0 when steady (reduced motion);
      # plain draws both in StatusLine. Returns the column after it.
      #: (Domain::Frame, Integer, Integer, Integer, bool, bool) -> Integer
      def paint_spinner(frame, row, x, limit, ascii, steady)
        quiet = @plain ? Domain::Highlight::STATUS : Domain::Highlight::STATUS_DIM
        x = frame.put_within(row, x, ascii ? ELLIPSIS_ASCII : ELLIPSIS, quiet, limit)
        x = frame.put_within(row, x, " ", Domain::Highlight::STATUS, limit)
        tick = @slots.progress_frame(steady)
        glyphs = ascii ? SPINNER_ASCII : SPINNER
        group = @plain ? Domain::Highlight::STATUS : Domain::Highlight::STATUS_LSP_STARTING
        frame.put_within(row, x, glyphs[(tick < 0 ? 0 : tick) % glyphs.length], group, limit)
      end

      # One diagnostics count above zero as a space, its icon, a space, and
      # the number, in its group; nothing for zero.
      #: (Domain::Frame, Integer, Integer, Integer, Integer, String, Integer, String) -> Integer
      def paint_count(frame, row, x, limit, count, icon, hl, set)
        return x if count <= 0
        x = frame.put_within(row, x, " ", hl, limit)
        x = frame.put_within(row, x, Domain::Icons.glyph(icon, set), hl, limit)
        x = frame.put_within(row, x, " ", hl, limit)
        frame.put_digits_within(row, x, count, hl, limit)
      end

      # The group of the last count above zero, which the diagnostics
      # segment's closing space takes.
      #: () -> Integer
      def last_count_group
        slots = @slots
        return Domain::Highlight::STATUS_DIAGNOSTIC_HINT if slots.hints > 0
        return Domain::Highlight::STATUS_DIAGNOSTIC_INFO if slots.infos > 0
        return Domain::Highlight::STATUS_DIAGNOSTIC_WARN if slots.warnings > 0
        Domain::Highlight::STATUS_DIAGNOSTIC_ERROR
      end

      #: (String) -> Integer
      def diagnostics_width(set)
        slots = @slots
        count_width(slots.errors, "error", set) + count_width(slots.warnings, "warning", set) + count_width(slots.infos, "info", set) + count_width(slots.hints, "hint", set) + 1
      end

      #: (Integer, String, String) -> Integer
      def count_width(count, icon, set)
        return 0 if count <= 0
        text_width(Domain::Icons.glyph(icon, set)) + Domain::Frame.digits(count) + 2
      end

      # The path, the scratch title, or [No Name].
      #: (Domain::Buffer) -> String
      def file_name(buffer)
        name = buffer.display_name
        name.nil? ? Domain::Messages::NO_NAME : name
      end

      #: (String) -> Integer
      def text_width(text)
        Domain::DisplayWidth.text_width(text, 0)
      end

      # The window's place in its buffer as a percentage of the rows above
      # it, -1 when the word All, Top, or Bot says it.
      #: (Domain::Window) -> Integer
      def percent_of(window)
        count = window.buffer.line_count
        top = window.top
        height = window.height
        return -1 if count <= height || top == 0 || top + height >= count
        top * 100 / (count - height)
      end

      #: (Domain::Window) -> String
      def percent_word(window)
        count = window.buffer.line_count
        return "All" if count <= window.height
        window.top == 0 ? "Top" : "Bot"
      end
    end
  end
end
