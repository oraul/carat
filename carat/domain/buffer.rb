require_relative "position"
require_relative "range"
require_relative "reading_links"
require_relative "log_head"
require_relative "panel_head"
require_relative "log_page"
require_relative "markdown_text"
require_relative "line_splice"
require_relative "change_record"
require_relative "transaction"
require_relative "undo_tree"
require_relative "sign_layer"
require_relative "global_marks"
require_relative "folds"
require_relative "buffer_feed"
require_relative "filetype"
require_relative "syntax_cache"
require_relative "syntax_lines"
require_relative "diagnostic_list"
require_relative "text_lines"
require_relative "diagnostic"
require_relative "keymap"

module Carat
  module Domain
    # The text of one file as an array of line strings without newlines,
    # plus path and line_ending. Every edit goes through the five
    # primitives insert, delete, replace, set_lines, and reload, which all
    # end in one private splice: it changes the line array in place through
    # LineSplice, counts one change in changes, and hands a ChangeRecord to
    # the open Transaction, or wraps it in a transaction of its own when
    # none is open. Nothing outside this file assigns or mutates lines; the
    # lint test enforces it. Lines are never mutated in place: every
    # primitive stores new strings, so records share them safely.
    #
    # modified is derived: the change counter differs from saved_change,
    # the counter at the last load, reload, or save. id is the stable
    # number the buffer list gives the buffer when it first enters it (0
    # until then). transaction is the open transaction, last_transaction
    # the last one closed with records, and closed_count how many have
    # closed: the hook the undo change consumes.
    #
    # A scratch buffer, one a plugin owns, has an owner (the plugin name,
    # empty for a file buffer), a title shown in place of the path, and a
    # keymap of its own that wins over the mode's keymap while the cursor
    # is in its window. Signs are kept per plugin in sign_layers, sorted by
    # the plugin's priority, each with one mark per line that the splice
    # moves with inserted and deleted lines. feed is the editor's buffer
    # feed while the buffer is listed (nil before): renames and closed
    # transactions are recorded there for the plugin host.
    #
    # filetype is detected from the path, or a shebang on the first line,
    # when the buffer is made and when it is renamed ("" for none); syntax
    # is the name that chooses the tokenizer, set with the filetype and
    # changed alone by :set syntax; syntax_cache keeps what the tokenizer
    # said, and every splice moves it with the rows, as it moves
    # global_marks, the lines a running :global marked. last_cursor is
    # where the cursor was when a window last stopped showing the buffer,
    # where the next window to show it puts its cursor. diagnostics is the list a
    # language server last published for the file, drawn as the signs of
    # the DIAGNOSTIC_OWNER layer, and diagnostic_marks holds one mark per
    # line (none while the list is empty), 0 or the 1-based index of the
    # line's most severe diagnostic, moved with the lines as the signs
    # are. styles holds a documentation buffer's SyntaxLine per row (none
    # for any other buffer), each kept for its row's string. readonly
    # marks a file buffer that is never written, as a definition target
    # outside the project opens (SaveFile refuses it with E45). listed is
    # Neovim's 'buflisted': false for a buffer a jump left, which stays
    # loaded with its number but has no tab until it is opened again.
    # fold_lists holds the folds of the windows with folds over the
    # buffer, which every splice moves with its lines; marked_folds and
    # marked_fold_copies pair each of them with a copy taken by
    # transaction_mark, which revert_to puts back. marked_row is the one
    # row of a plugin scratch buffer drawn as the current entry (-1 for
    # none), cleared whenever the plugin replaces the lines. outline is a
    # reading view's headings, one string per row (a heading's text on its
    # row, "" on any other; NO_OUTLINE for every other buffer), which the winbar
    # reads the section from, and levels the level of the heading each row
    # starts (0 for any other row; NO_LEVELS for every other buffer), which
    # the heading keys and the winbar's title read. sources is a reading
    # view's source line per row (NO_SOURCES for every other buffer), which the toggle back to the
    # file reads the cursor's line from, and figures whether each row is a
    # figure's, a table's or a code band's (NO_FIGURES for every other
    # buffer), which the row ruler reads. locked is the message shown when an
    # edit of the buffer is refused, "" for a buffer that may be edited (a
    # reading view is locked), and refused says that splice refused an edit
    # since the last command reported it, built_width the width of the window a
    # reading view was formatted for (0 for every other buffer), built_save the
    # source's saved_change when it was formatted, and origin the source buffer
    # (nil for every other buffer): the rebuild compares the first two with the
    # width its window has now and the source's write. links is a reading
    # view's links, with their targets and places (NO_LINKS for every other
    # buffer), which the link keys and the status bar read, and kept says a
    # scratch buffer stays in the buffer list when no window shows it (a view
    # a link was followed from, which <C-o> comes back to). opened_in is the
    # working directory the file was opened in ("" when no open named one),
    # which the recent files resolve its path against. tabbed says a scratch
    # buffer has a tab in the tab row, as a container's logs have (false for
    # every other buffer). head is what the head row of a log tab says
    # (NO_HEAD, which draws none, for every other buffer). page is a log's
    # source lines and the rows they wrap into (NO_PAGE for every other
    # buffer). panel is what the head row of a plugin's list panel says
    # besides its title (NO_PANEL, which draws none, for every other
    # buffer). A Struct record:
    # mutable, with a reader and a writer per member.
    class Buffer < Struct.new(:lines, :path, :line_ending, :saved_change, :owner, :title, :keymap, :sign_layers, :changes, :id, :transaction, :last_transaction, :closed_count, :feed, :undo, :filetype, :syntax, :syntax_cache, :global_marks, :last_cursor, :diagnostics, :diagnostic_marks, :styles, :readonly, :listed, :fold_lists, :marked_folds, :marked_fold_copies, :marked_row, :outline, :levels, :sources, :figures, :locked, :refused, :built_width, :built_save, :origin, :links, :kept, :opened_in, :tabbed, :head, :page, :panel, keyword_init: true)
      # @rbs @lines: Array[String]
      # @rbs @path: String?
      # @rbs @line_ending: String
      # @rbs @saved_change: Integer
      # @rbs @owner: String
      # @rbs @title: String
      # @rbs @keymap: Keymap?
      # @rbs @sign_layers: Array[untyped] # a list of program objects behind a typed reader
      # @rbs @changes: Integer
      # @rbs @id: Integer
      # @rbs @transaction: Transaction?
      # @rbs @last_transaction: Transaction?
      # @rbs @closed_count: Integer
      # @rbs @feed: BufferFeed?
      # @rbs @undo: UndoTree
      # @rbs @filetype: String
      # @rbs @syntax: String
      # @rbs @syntax_cache: SyntaxCache
      # @rbs @global_marks: GlobalMarks
      # @rbs @last_cursor: Position
      # @rbs @diagnostics: DiagnosticList
      # @rbs @diagnostic_marks: Array[Integer]
      # @rbs @styles: SyntaxLines
      # @rbs @readonly: bool
      # @rbs @listed: bool
      # @rbs @fold_lists: Array[untyped] # a list of program objects behind a typed reader
      # @rbs @marked_folds: Array[untyped] # a list of program objects behind a typed reader
      # @rbs @marked_fold_copies: Array[untyped] # a list of program objects behind a typed reader
      # @rbs @marked_row: Integer
      # @rbs @outline: Array[String]
      # @rbs @levels: Array[Integer]
      # @rbs @sources: Array[Integer]
      # @rbs @figures: Array[bool]
      # @rbs @locked: String
      # @rbs @refused: bool
      # @rbs @built_width: Integer
      # @rbs @built_save: Integer
      # @rbs @origin: Buffer?
      # @rbs @links: ReadingLinks
      # @rbs @kept: bool
      # @rbs @opened_in: String
      # @rbs @tabbed: bool
      # @rbs @head: LogHead
      # @rbs @page: LogPage
      # @rbs @panel: PanelHead

      # Every member is stored through its writer after super(), so the
      # empty sign list takes the pinned type: Spinel's keyword super of a
      # keyword_init record requires every member, and an empty literal
      # passed through it is typed Array[Integer].
      #: (lines: Array[String], path: String?, line_ending: String) -> void
      def initialize(lines:, path:, line_ending:)
        lines << "" if lines.empty?
        super()
        self.lines = lines
        self.path = path
        self.line_ending = line_ending
        self.saved_change = 0
        self.owner = ""
        self.title = ""
        self.keymap = nil
        self.sign_layers = []
        self.changes = 0
        self.id = 0
        self.transaction = nil
        self.last_transaction = nil
        self.closed_count = 0
        self.feed = nil
        self.undo = UndoTree.new
        type = Filetype.detect(path, lines[0])
        self.filetype = type
        self.syntax = type
        self.syntax_cache = SyntaxCache.new
        self.global_marks = GlobalMarks.new
        self.last_cursor = Position.new(row: 0, col: 0)
        self.diagnostics = DiagnosticList.new
        self.diagnostic_marks = []
        self.styles = SyntaxLines::NONE
        self.readonly = false
        self.listed = true
        self.fold_lists = []
        self.marked_folds = []
        self.marked_fold_copies = []
        self.marked_row = -1
        self.outline = NO_OUTLINE
        self.levels = NO_LEVELS
        self.sources = NO_SOURCES
        self.figures = NO_FIGURES
        self.locked = ""
        self.refused = false
        self.built_width = 0
        self.built_save = 0
        self.origin = nil
        self.links = NO_LINKS
        self.kept = false
        self.opened_in = ""
        self.tabbed = false
        self.head = NO_HEAD
        self.page = NO_PAGE
        self.panel = NO_PANEL
      end

      # Has splice move folds, a window's, with every edit; once only.
      #: (Folds) -> void
      def track_folds(folds)
        i = 0
        while i < fold_lists.length
          return nil if fold_list_at(i).equal?(folds)
          i += 1
        end
        fold_lists.push(folds)
        nil
      end

      # Stops moving folds, as a window with no fold left or showing
      # another buffer asks.
      #: (Folds) -> void
      def untrack_folds(folds)
        i = 0
        while i < fold_lists.length
          if fold_list_at(i).equal?(folds)
            fold_lists.delete_at(i)
            return
          end
          i += 1
        end
      end

      # Whether the buffer carries the styles of documentation rows.
      #: () -> bool
      def styled?
        !styles.empty?
      end

      # The tokens a documentation row is drawn with: its style when the
      # row still holds the very string the style was made for, so an
      # edited or moved row is drawn plain, else SyntaxLine::NONE.
      #: (Integer, String) -> SyntaxLine
      def style_at(row, line)
        return SyntaxLine::NONE if row >= styles.count
        entry = styles.at(row)
        entry.text.equal?(line) ? entry : SyntaxLine::NONE
      end

      # Whether an edit changed the text since the last load, reload, or
      # save. Editing the text back does not clear it.
      #: () -> bool
      def modified?
        changes != saved_change
      end

      # The text now is the saved text: called by a write to the buffer's
      # own path and by reload.
      #: () -> void
      def mark_saved
        self.saved_change = changes
        undo.mark_saved(transaction_size > 0)
      end

      # No saved text matches the buffer any more, as when its file was
      # deleted: -1 is a number the change counter never reaches.
      #: () -> void
      def mark_unsaved
        self.saved_change = -1
        undo.mark_unsaved
      end

      # After undo or redo: the buffer is unmodified when the text shows
      # the state of the last write again.
      #: () -> void
      def settle_saved
        self.saved_change = changes if undo.at_saved?
      end

      # Whether a plugin owns the buffer: it is never written and never
      # counts as unsaved work.
      #: () -> bool
      def scratch?
        !owner.empty?
      end

      # Whether the buffer holds unsaved work: an edit changed it since
      # the last load, reload, or save, and it is no scratch buffer. The
      # one rule of the quit, write, switch, and jump checks.
      #: () -> bool
      def unsaved?
        modified? && !scratch?
      end

      # Whether a window showing the buffer is an editing window, the one a
      # side window opens files in: a file buffer or a tabbed scratch buffer.
      #: () -> bool
      def editing?
        !scratch? || tabbed
      end

      # Whether the buffer has no tab in the tab row: a scratch buffer or
      # one a jump left unlisted; a scratch buffer marked tabbed has one.
      #: () -> bool
      def tabless?
        !listed || (scratch? && !tabbed)
      end

      # The name the status bar and the winbar show: the path, the scratch
      # title, or nil for an unnamed file buffer.
      #: () -> String?
      def display_name
        return path unless path.nil?
        title.empty? ? nil : title
      end

      # The path, or "" for a buffer without one.
      #: () -> String
      def path_text
        current = path
        current.nil? ? "" : current
      end

      # Gives the buffer a new path and records the rename in the feed,
      # with the old path, when the buffer is listed.
      #: (String) -> void
      def rename(new_path)
        old = path_text
        self.path = new_path
        detect_filetype
        sink = feed
        sink.note("rename", id, new_path, old) unless sink.nil? || old == new_path
      end

      # Detects the filetype from the path and the first line again and
      # sets the syntax with it.
      #: () -> void
      def detect_filetype
        type = Filetype.detect(path, line(0))
        self.filetype = type
        self.syntax = type
      end

      # The byte where the last segment of the path starts, where
      # PluginApi::Paths.basename cuts it: 0 without a path or a slash, and
      # for the root, whose name is "/" itself. An index, not the name, so
      # the buffer tabs allocate nothing for it every frame.
      #: () -> Integer
      def name_start
        current = path
        return 0 if current.nil? || current == "/"
        slash = current.byterindex("/")
        slash.nil? ? 0 : slash + 1
      end

      # The owner of a reading view (ToggleReading), and the start of its
      # title, which the file's path follows.
      READING_OWNER = "reading"
      READING_TITLE = "[reading] "
      # The outline of every buffer that is no reading view: one row with
      # no heading, shared, so a buffer costs no array for it.
      NO_OUTLINE = [""]
      # The heading levels of every buffer that is no reading view, shared
      # as NO_OUTLINE is.
      NO_LEVELS = [0]
      # The source lines of every buffer that is no reading view, shared as
      # NO_OUTLINE is.
      NO_SOURCES = [0]
      # The figure flags of every buffer that is no reading view, shared.
      NO_FIGURES = [false]
      # The links of every buffer that is no reading view, shared.
      NO_LINKS = ReadingLinks.new
      # The head of every buffer that is no log, shared, which draws no
      # head row and is never changed.
      NO_HEAD = LogHead.new(kind: "", state: "", follow: "")
      # The page of every buffer that is no log, shared, which holds no
      # source line and is never changed.
      NO_PAGE = LogPage.new(width: 0)
      # The head of every buffer that is no list panel, shared, which draws
      # no panel head and is never changed.
      NO_PANEL = PanelHead.new

      # Whether the buffer refuses every edit: it holds the message that
      # says so.
      #: () -> bool
      def locked?
        !locked.empty?
      end

      # Whether the buffer is a reading view of a Markdown file.
      #: () -> bool
      def reading?
        owner == READING_OWNER
      end

      # Whether a search in the buffer shows the match count `[n/N]`: a
      # reading view and a container's log view (a buffer with a head row).
      #: () -> bool
      def counted?
        return true if reading?
        head.shown?
      end

      # Gives a reading view the text of a new build in place: its rows,
      # styles, outline, levels, sources, figures, and links, formatted for a window
      # of the width given. No edit of the lines is made (the lock stays), so no
      # change is recorded; the change count moves, so what reads it sees a
      # new text, and the view stays unmodified.
      #: (DocsText, Integer, Integer) -> void
      def show_docs(docs, width, saved)
        self.lines = docs.texts
        self.styles = docs.styles
        self.outline = docs.outline
        self.levels = docs.levels
        self.sources = docs.sources
        self.figures = docs.figures
        self.links = docs.links
        self.built_width = width
        self.built_save = saved
        self.changes = changes + 1
        self.saved_change = changes
      end

      # Gives a log's page its rows wrapped for a new width in place: the
      # lines are the rows, no edit is made (so no change is recorded, and
      # the lock stays), the syntax cache is dropped, and the change count
      # moves, so what reads it sees a new text; the buffer stays
      # unmodified. The rows are the page's (LogPage#rebuild).
      #: (Array[String]) -> void
      def show_rows(rows)
        rows << "" if rows.empty?
        self.lines = rows
        syntax_cache.drop
        self.changes = changes + 1
        self.saved_change = changes
      end

      # The source line the row ruler spans when the cursor is on row: the
      # row's own, for a reading view's non-blank figure row, else -1. The
      # rows of the view's figure with that source line are the ruler.
      #: (Integer) -> Integer
      def ruler_line(row)
        return -1 unless reading? && row >= 0 && row < figures.length && row < sources.length && figures[row] && !line(row).empty?
        sources[row]
      end

      # The first column of a reading view's row a match may start in: past
      # the blanks that begin the row (its margin) and, on a figure's row, a
      # wrapped code row's mark and the space after it.
      #: (String, bool) -> Integer
      def self.lo_edge(text, figure)
        size = text.bytesize
        blanks = 0
        blanks += 1 while blanks < size && text.getbyte(blanks) == 32
        return blanks unless figure
        return blanks + 2 if text.getbyte(blanks) == MarkdownText::ASCII_WRAP_MARK.getbyte(0) && text.getbyte(blanks + 1) == 32
        wide = MarkdownText::WRAP_MARK.bytesize
        return blanks + 2 if text.byteslice(blanks, wide) == MarkdownText::WRAP_MARK && text.getbyte(blanks + wide) == 32
        blanks
      end

      # Whether a row of a reading view, whose text is given, draws no
      # text: nothing but blanks (a fill row of a band, a blank row of the
      # page), so no match may start in it and a search passes it without a
      # scan. False in every other buffer.
      #: (Integer, String) -> bool
      def blank_row?(row, text)
        return false unless reading?
        figure = row < figures.length && figures[row]
        Buffer.lo_edge(text, figure) >= Buffer.hi_edge(text)
      end

      # The column a match of a reading view's row may not start at or
      # after: where the blanks that end the row (its padding) begin.
      #: (String) -> Integer
      def self.hi_edge(text)
        size = text.bytesize
        blanks = 0
        blanks += 1 while blanks < size && text.getbyte(size - 1 - blanks) == 32
        text.length - blanks
      end

      # Whether a match starting at col of the text of a row lies in what
      # the row draws: always in a buffer that is not a reading view, else
      # from lo_edge up to hi_edge.
      #: (Integer, String, Integer) -> bool
      def drawn?(row, text, col)
        return true unless reading?
        figure = row < figures.length && figures[row]
        col >= Buffer.lo_edge(text, figure) && col < Buffer.hi_edge(text)
      end

      # The byte of a reading view's title where the viewed file's name
      # starts: past READING_TITLE and the path's last slash. An index, not
      # the name, so the winbar allocates nothing for it every frame.
      #: () -> Integer
      def reading_name_start
        from = READING_TITLE.bytesize
        slash = title.byterindex("/")
        slash.nil? || slash < from ? from : slash + 1
      end

      # The byte where the folder holding the file starts, as the buffer
      # tabs name it before a name another tab shares: the segment before
      # the last slash, its own slash at name_start - 1; the root's slash
      # alone for a file in the root. name_start when there is no folder
      # (no path, no slash, or the root itself), so an empty span. An
      # index, not the name, so the tabs allocate nothing for it.
      #: () -> Integer
      def parent_start
        current = path
        start = name_start
        return start if current.nil? || start == 0
        i = start - 2
        i -= 1 while i >= 0 && current.getbyte(i) != 47
        i + 1
      end

      # Sets the filetype and the syntax with it, as :set filetype does.
      #: (String) -> void
      def assign_filetype(type)
        self.filetype = type
        self.syntax = type
      end

      # ------------------------------------------------------------- signs

      # The sign layer of the diagnostics: a dot no plugin name has, and a
      # priority below every plugin's position, so it wins on a shared row.
      DIAGNOSTIC_OWNER = "lsp.diagnostics"
      DIAGNOSTIC_PRIORITY = -1

      # Whether any sign is placed on the buffer.
      #: () -> bool
      def signs?
        !sign_layers.empty?
      end

      #: (Integer) -> SignLayer
      def layer_at(i)
        sign_layers[i]
      end

      # Places the glyph, drawn in the highlight group, on the row in the
      # owner's layer, which is made, in priority order, when the owner has
      # none yet. The row must be inside the buffer.
      #: (String, Integer, Integer, String, Integer) -> void
      def place_sign(owner, priority, row, glyph, group)
        i = 0
        while i < sign_layers.length
          layer = layer_at(i)
          if layer.owner == owner
            layer.place(row, glyph, group)
            return
          end
          i += 1
        end
        fresh = SignLayer.new(owner: owner, priority: priority, line_count: lines.length)
        fresh.place(row, glyph, group)
        at = 0
        at += 1 while at < sign_layers.length && layer_at(at).priority <= priority
        sign_layers.insert(at, fresh)
        nil
      end

      # Removes the owner's signs and returns how many rows they marked.
      #: (String) -> Integer
      def clear_signs(owner)
        i = 0
        while i < sign_layers.length
          layer = layer_at(i)
          if layer.owner == owner
            count = layer.count
            sign_layers.delete_at(i)
            return count
          end
          i += 1
        end
        0
      end

      # Shows a language server's diagnostics for the file: keeps the list,
      # marks each row inside the buffer with its most severe diagnostic
      # (the lowest severity number, the first on a tie), and places that
      # one's glyph, glyphs[severity - 1], as the row's diagnostic sign,
      # drawn in the group of its severity.
      #: (DiagnosticList, Array[String]) -> void
      def set_diagnostics(list, glyphs)
        clear_diagnostics
        return if list.empty?
        marks = []
        n = lines.length
        i = 0
        while i < n
          marks << 0
          i += 1
        end
        k = 0
        while k < list.count
          diagnostic = list.at(k)
          row = diagnostic.row
          if row < n
            mark = marks[row]
            marks[row] = k + 1 if mark == 0 || diagnostic.severity < list.at(mark - 1).severity
          end
          k += 1
        end
        self.diagnostics = list
        self.diagnostic_marks = marks
        row = 0
        while row < n
          mark = marks[row]
          if mark > 0
            severity = list.at(mark - 1).severity
            place_sign(DIAGNOSTIC_OWNER, DIAGNOSTIC_PRIORITY, row, glyphs[severity - 1], Highlight.diagnostic_group(severity))
          end
          row += 1
        end
        nil
      end

      # Shows no diagnostics: the list, the marks, and their signs go.
      #: () -> void
      def clear_diagnostics
        self.diagnostics = DiagnosticList.new
        self.diagnostic_marks = []
        clear_signs(DIAGNOSTIC_OWNER)
        nil
      end

      # The diagnostic shown on the row, nil for none.
      #: (Integer) -> Diagnostic?
      def diagnostic_at(row)
        marks = diagnostic_marks
        return nil if row < 0 || row >= marks.length
        mark = marks[row]
        return nil if mark == 0
        diagnostics.at(mark - 1)
      end

      # The glyph shown on the row: the mark of the layer with the highest
      # priority that marks it, "" for none.
      #: (Integer) -> String
      def sign_at(row)
        i = shown_layer_index(row)
        return "" if i < 0
        layer_at(i).glyph_at(row)
      end

      # The highlight group of the sign shown on the row, the same layer
      # sign_at reads, Highlight::SIGN_COLUMN for none.
      #: (Integer) -> Integer
      def sign_group_at(row)
        i = shown_layer_index(row)
        return Highlight::SIGN_COLUMN if i < 0
        layer_at(i).group_at(row)
      end

      # The index of the layer whose sign shows on the row: the first, so
      # the highest priority, that marks it, -1 for none. The presenter reads
      # the glyph and the group from this one layer, one scan per row.
      #: (Integer) -> Integer
      def shown_layer_index(row)
        i = 0
        while i < sign_layers.length
          return i unless layer_at(i).glyph_at(row).empty?
          i += 1
        end
        -1
      end

      # Splits file text into lines. The line ending is "\r\n" when the first
      # terminator is one, "\n" otherwise; a trailing terminator does not
      # produce an extra empty line. The text is split by bytes, so a byte
      # that is not UTF-8 stays in its line as it was read and is written
      # back unchanged.
      #: (String, String?) -> Buffer
      def self.from_text(text, path)
        first = text.byteindex("\n")
        crlf = !first.nil? && first > 0 && text.getbyte(first - 1) == 13
        lines = TextLines.split(text, crlf)
        lines.pop if lines.length > 1 && lines.last == ""
        lines = [""] if lines.empty?
        ending = "\n"
        ending = "\r\n" if crlf
        new(lines: lines, path: path, line_ending: ending)
      end

      # A buffer of documentation rows with their styles, no path and
      # "\n" for a line ending: the hover float, the completion
      # documentation float, the pinned split, and the reading view.
      #: (Array[String], SyntaxLines) -> Buffer
      def self.from_docs(rows, styles)
        buffer = new(lines: rows, path: nil, line_ending: "\n")
        buffer.styles = styles
        buffer
      end

      # The file text: every line followed by the line ending.
      #: () -> String
      def to_text
        lines.join(line_ending) + line_ending
      end

      #: () -> Integer
      def line_count
        lines.length
      end

      # The line at row, or an empty string outside the buffer.
      #: (Integer) -> String
      def line(row)
        l = lines[row]
        l.nil? ? "" : l
      end

      #: () -> Integer
      def byte_count
        to_text.bytesize
      end

      # The text of a charwise range, with "\n" between lines.
      #: (Range) -> String
      def text_of(range)
        r = range.normalized
        from = r.from
        to = r.to
        if from.row == to.row
          current = line(from.row)
          a = clamp_col(current, from.col)
          b = clamp_col(current, to.col)
          return b > a ? current[a, b - a] : ""
        end
        first = line(from.row)
        parts = [tail_of(first, clamp_col(first, from.col))]
        row = from.row + 1
        while row < to.row
          parts << line(row)
          row += 1
        end
        last = line(to.row)
        parts << last[0, clamp_col(last, to.col)]
        parts.join("\n")
      end

      # Copies of the lines from row from to row to, both inclusive.
      #: (Integer, Integer) -> Array[String]
      def lines_of(from, to)
        result = []
        row = from
        while row <= to
          result << line(row)
          row += 1
        end
        result
      end

      # The column of the first character of row that is not a space or a
      # tab, or the last column when the line is blank.
      #: (Integer) -> Integer
      def first_nonblank(row)
        text = line(row)
        i = blanks(text)
        i >= text.length ? (text.length > 0 ? text.length - 1 : 0) : i
      end

      # The leading spaces and tabs of row.
      #: (Integer) -> String
      def indent_of(row)
        text = line(row)
        text[0, blanks(text)]
      end

      # Inserts text at pos; newlines in text split the line.
      #: (Position, String) -> void
      def insert(pos, text)
        return if text.empty?
        current = line(pos.row)
        col = clamp_col(current, pos.col)
        unless text.include?("\n")
          # One new string, a copy of the line with the text in it, rather
          # than a head, a tail, and their join: typing makes one string a
          # key. The stored line itself is never changed.
          fresh = current.dup
          fresh.insert(col, text)
          splice(pos.row, pos.row + 1, [fresh])
          return
        end
        splice(pos.row, pos.row + 1, joined(current[0, col], text, tail_of(current, col)))
      end

      # Deletes a charwise range; a range spanning lines joins the remaining
      # head of the first line to the remaining tail of the last.
      #: (Range) -> void
      def delete(range)
        r = range.normalized
        from = r.from
        to = r.to
        first = line(from.row)
        last = line(to.row)
        start = clamp_col(first, from.col)
        stop = clamp_col(last, to.col)
        if from.row == to.row && start < stop
          # A copy of the line with the characters taken out, one string.
          fresh = first.dup
          fresh[start, stop - start] = ""
          splice(from.row, to.row + 1, [fresh])
          return
        end
        head = first[0, start]
        tail = tail_of(last, stop)
        splice(from.row, to.row + 1, [head + tail])
      end

      # Replaces a charwise range with text in one step: one change, the
      # same text as deleting the range and inserting at its start.
      #: (Range, String) -> void
      def replace(range, text)
        r = range.normalized
        from = r.from
        to = r.to
        first = line(from.row)
        last = line(to.row)
        head = first[0, clamp_col(first, from.col)]
        tail = tail_of(last, clamp_col(last, to.col))
        splice(from.row, to.row + 1, joined(head, text, tail))
      end

      # Replaces the rows from..to (exclusive) with new_lines, keeping at
      # least one line in the buffer. The buffer takes new_lines over: the
      # caller passes an array built for the call and does not change it
      # afterwards.
      #: (Integer, Integer, Array[String]) -> void
      def set_lines(from, to, new_lines)
        splice(from, to, new_lines)
      end

      # Replaces the whole text with new_lines, as reading the file again
      # does: one change, after which the buffer is unmodified.
      #: (Array[String]) -> void
      def reload(new_lines)
        splice(0, lines.length, new_lines)
        mark_saved
      end

      # ------------------------------------------------------ transactions

      # Opens a transaction with the cursor position before the edits and
      # returns true, or returns false when one is already open: the caller
      # then joins it and must not close it.
      #: (Position) -> bool
      def begin_transaction(before)
        return false unless transaction.nil?
        self.transaction = Transaction.new(buffer_id: id, before: before)
        true
      end

      # Closes the open transaction with the cursor position after the
      # edits. One without records is dropped and not counted.
      #: (Position) -> void
      def commit_transaction(after)
        open = transaction
        return if open.nil?
        self.transaction = nil
        close(open, after) unless open.empty?
      end

      #: () -> bool
      def transaction_open?
        !transaction.nil?
      end

      # The number of records in the open transaction, 0 when none is open.
      #: () -> Integer
      def transaction_size
        open = transaction
        open.nil? ? 0 : open.size
      end

      # The number of edits the open transaction has taken, merged records
      # included, 0 when none is open: a command joining it changed the
      # text when the number grew.
      #: () -> Integer
      def transaction_edits
        open = transaction
        open.nil? ? 0 : open.edits
      end

      # Moves the cursor position before the open transaction to where an
      # operator starts, while it has no record yet: Vim records the
      # cursor of an undo state at its first change, after an operator
      # put the cursor at the start of what it works on.
      #: (Position) -> void
      def start_at(at)
        open = transaction
        open.before = at if !open.nil? && open.empty?
      end

      # Seals the open transaction's records against merging and returns
      # their count, 0 when none is open: the mark revert_to returns to.
      # Keeps a copy of every tracked fold list for revert_to.
      #: () -> Integer
      def transaction_mark
        mark_folds
        open = transaction
        open.nil? ? 0 : open.seal
      end

      # Closes any open transaction and opens one for an undo or a redo,
      # which observers see as a change but which becomes no undo state.
      #: (Position) -> void
      def begin_history(at)
        commit_transaction(at)
        begin_transaction(at)
        open = transaction
        open.history = true unless open.nil?
        nil
      end

      # Undoes the records of a state, last first, through the splice.
      #: (Transaction) -> void
      def revert(done)
        i = done.size - 1
        while i >= 0
          change = done.record_at(i)
          splice(change.row, change.row + change.inserted.length, change.removed)
          i -= 1
        end
      end

      # Applies the records of a state again, first first, through the
      # splice.
      #: (Transaction) -> void
      def reapply(done)
        i = 0
        while i < done.size
          change = done.record_at(i)
          splice(change.row, change.row + change.removed.length, change.inserted)
          i += 1
        end
      end

      # Undoes the records of the open transaction after the first count,
      # last first, without recording anything: the lines, the change
      # counter, the signs, and the marks of a running global return to
      # how they were, as splice moves them forward, and the folds to the
      # copies transaction_mark kept, a fold the records shrank or dropped
      # included. The plugin host uses it, with the mark, when applying a
      # validated edit request still fails.
      #: (Integer) -> void
      def revert_to(count)
        open = transaction
        return nil if open.nil?
        i = open.size - 1
        while i >= count
          change = open.record_at(i)
          gone = change.inserted.length
          LineSplice.apply(lines, change.row, change.row + gone, change.removed)
          shift_signs(change.row, gone, change.removed.length)
          syntax_cache.shift(change.row, gone, change.removed.length)
          global_marks.shift(change.row, gone, change.removed.length)
          self.changes = changes - 1
          i -= 1
        end
        open.truncate(count)
        restore_folds
        nil
      end

      private

      # The number of spaces and tabs text starts with, counted by bytes,
      # which is exact because both are one byte and every character
      # before them is one of them.
      #: (String) -> Integer
      def blanks(text)
        bytes = text.bytesize
        i = 0
        while i < bytes
          b = text.getbyte(i).to_i
          break unless b == 32 || b == 9
          i += 1
        end
        i
      end

      # The one place the line array changes. A locked buffer is left as it
      # is and marked refused. Clamps the rows into the
      # buffer, keeps at least one line, applies the splice in place,
      # counts the change, and records it. The record keeps new_lines
      # itself rather than a copy: every caller builds the array for the
      # call and never touches it afterwards.
      #: (Integer, Integer, Array[String]) -> void
      def splice(from, to, new_lines)
        if locked?
          self.refused = true
          return
        end
        count = lines.length
        a = from < 0 ? 0 : from
        a = count if a > count
        b = to > count ? count : to
        b = a if b < a
        inserted = new_lines
        inserted = [""] if inserted.empty? && a == 0 && b == count
        removed = lines[a, b - a]
        LineSplice.apply(lines, a, b, inserted)
        shift_signs(a, b - a, inserted.length)
        syntax_cache.shift(a, b - a, inserted.length)
        global_marks.shift(a, b - a, inserted.length)
        shift_folds(a, b - a, inserted.length) unless fold_lists.empty?
        self.changes = changes + 1
        record(ChangeRecord.new(buffer_id: id, row: a, removed: removed, inserted: inserted))
      end

      # Adds the record to the open transaction, or closes it in a
      # transaction of its own when none is open.
      #: (ChangeRecord) -> void
      def record(change)
        open = transaction
        unless open.nil?
          open.add(change, cause)
          return
        end
        at = Position.new(row: change.row, col: 0)
        single = Transaction.new(buffer_id: id, before: at)
        single.add(change, cause)
        close(single, at)
      end

      # The plugin whose call is running, "" for none or an unlisted
      # buffer.
      #: () -> String
      def cause
        sink = feed
        sink.nil? ? "" : sink.cause
      end

      # Keeps the closed transaction as the last one and, unless it is an
      # undo or a redo or the buffer a scratch buffer, as an undo state, and
      # records its span in the feed as a change.
      #: (Transaction, Position) -> void
      def close(done, after)
        done.after = after
        self.last_transaction = done
        self.closed_count = closed_count + 1
        sink = feed
        unless done.history || scratch?
          if sink.nil?
            undo.push(done, 0.0, BufferFeed::UNDOLEVELS)
          else
            undo.push(done, sink.now, sink.undolevels)
          end
        end
        return if sink.nil?
        span = done.span
        notice = BufferNotice.new(kind: "change", buffer_id: id, path: path_text, detail: "", cause: done.cause)
        notice.row = span[0]
        notice.removed = span[1]
        notice.inserted = span[2]
        sink.push(notice)
      end

      # The fold record at i of fold_lists, a boxed array as sign_layers.
      #: (Integer) -> Folds
      def fold_list_at(i)
        fold_lists[i]
      end

      # Copies every tracked fold list beside the list itself, replacing
      # the copies of an earlier mark.
      #: () -> void
      def mark_folds
        marked_folds.clear
        marked_fold_copies.clear
        i = 0
        while i < fold_lists.length
          kept = Folds.new
          kept.copy_from(fold_list_at(i))
          marked_folds.push(fold_list_at(i))
          marked_fold_copies.push(kept)
          i += 1
        end
      end

      # Puts the copies of the last mark back into their fold lists and
      # forgets them.
      #: () -> void
      def restore_folds
        i = 0
        while i < marked_folds.length
          marked_fold_at(i).copy_from(marked_fold_copy_at(i))
          i += 1
        end
        marked_folds.clear
        marked_fold_copies.clear
        nil
      end

      # The fold list at i of marked_folds, a boxed array as fold_lists.
      #: (Integer) -> Folds
      def marked_fold_at(i)
        marked_folds[i]
      end

      # The copy at i of marked_fold_copies.
      #: (Integer) -> Folds
      def marked_fold_copy_at(i)
        marked_fold_copies[i]
      end

      # Moves the folds of every window that tracks the buffer.
      #: (Integer, Integer, Integer) -> void
      def shift_folds(row, removed, inserted)
        i = 0
        while i < fold_lists.length
          fold_list_at(i).shift(row, removed, inserted)
          i += 1
        end
      end

      # Moves every sign layer, and the diagnostic marks, by an edit at row
      # that replaced removed rows with inserted ones.
      #: (Integer, Integer, Integer) -> void
      def shift_signs(row, removed, inserted)
        i = 0
        while i < sign_layers.length
          LineSplice.shift_marks(layer_at(i).marks, row, removed, inserted)
          i += 1
        end
        LineSplice.shift_marks(diagnostic_marks, row, removed, inserted) unless diagnostic_marks.empty?
      end

      # head, then text, then tail, split into lines at each newline of
      # text.
      #: (String, String, String) -> Array[String]
      def joined(head, text, tail)
        parts = TextLines.split(text, false)
        return [head + text + tail] if parts.length <= 1
        result = [head + parts[0]]
        i = 1
        while i < parts.length - 1
          result << parts[i]
          i += 1
        end
        result << parts[parts.length - 1] + tail
        result
      end

      #: (String, Integer) -> Integer
      def clamp_col(text, col)
        return 0 if col < 0
        col > text.length ? text.length : col
      end

      #: (String, Integer) -> String
      def tail_of(text, col)
        col >= text.length ? "" : text[col, text.length - col]
      end
    end
  end
end
