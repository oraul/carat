require_relative "../../domain/editor_state"
require_relative "../../domain/buffer"
require_relative "../../domain/buffer_list"
require_relative "../../domain/keymap"
require_relative "../../domain/markdown_text"
require_relative "../../domain/pacer"
require_relative "format_reading"
require_relative "../outcome"

module Carat
  module UseCases
    # <leader>dr: in a window showing a Markdown file (a path ending in .md
    # or .markdown, in any case), shows the file as reading text in a
    # scratch buffer owned by Buffer::READING_OWNER and titled
    # Buffer::READING_TITLE and the path: the rows and styles FormatDocs gives with the reading caps for the
    # reading surface of the window's width (DocsSurface.reading), its
    # fenced blocks drawn as bands only where the terminal shows more than
    # 16 colours and NO_COLOR is not set, loaded
    # in the window as PinHover loads its split, so the buffer list
    # releases it when no window shows it. At most MarkdownText::READING_RAW_LIMIT bytes of
    # the lines are gathered (MarkdownText.gather), a line crossing the
    # cap read only up to it. The view's cursor stands on the first row
    # drawn from the source's cursor line, or from the nearest line before
    # it that draws a row (a blank row is no row drawn from a line), and
    # the window's first shown row keeps the cursor on its screen row where
    # the view allows. Pressed in a reading view, it loads the file its
    # title names again, its cursor on the source line of the view's cursor
    # row, in the column the source cursor was left in when that row is
    # the first row drawn from that line and the source cursor was left on
    # it, else in column 0, the scroll kept as above. Any other buffer, or
    # a file closed meanwhile, is refused with a message. The view is
    # locked with the message it is given, so every edit of it is refused
    # (Buffer#locked) and given the reading keymap, which HandleKey consults
    # before the editor's keymap.
    class ToggleReading
      # @rbs @locked: String
      # @rbs @keymap: Domain::Keymap

      NOT_MARKDOWN = "Not a Markdown buffer"
      CLOSED = "The Markdown file is closed"
      private_constant :NOT_MARKDOWN, :CLOSED

      attr_reader :buffers #: Domain::BufferList
      attr_reader :format_reading #: FormatReading
      attr_reader :keymap #: Domain::Keymap

      #: (buffers: Domain::BufferList, format_reading: FormatReading, locked: String, keymap: Domain::Keymap) -> void
      def initialize(buffers:, format_reading:, locked:, keymap:)
        @buffers = buffers
        @format_reading = format_reading
        @locked = locked
        @keymap = keymap
      end

      #: (Domain::EditorState) -> Outcome
      def call(state)
        window = state.window
        source = window.buffer
        return back(window, source) if source.reading?
        path = source.path_text
        return Outcome.failure(NOT_MARKDOWN) unless markdown?(path)
        line = window.cursor.row
        offset = line - window.top
        text = Domain::MarkdownText.gather(source.lines, Domain::MarkdownText::READING_RAW_LIMIT)
        docs = @format_reading.call(state, text, window.width, Domain::Pacer::NONE)
        buffer = Domain::Buffer.from_docs(docs.texts, docs.styles)
        buffer.owner = Domain::Buffer::READING_OWNER
        buffer.outline = docs.outline
        buffer.levels = docs.levels
        buffer.sources = docs.sources
        buffer.figures = docs.figures
        buffer.links = docs.links
        buffer.built_width = window.width
        buffer.built_save = source.saved_change
        buffer.origin = source
        buffer.locked = @locked
        buffer.keymap = @keymap
        buffer.title = Domain::Buffer::READING_TITLE + path
        @buffers.load(buffer)
        row = docs.row_of_line(line)
        window.cursor.move_to(row, 0)
        window.scroll_top_to(row - offset, buffer.line_count)
        Outcome.none
      end

      private

      # Whether row is the first row of the view drawn from its source
      # line, blank rows left out.
      #: (Domain::Buffer, Integer) -> bool
      def first_of_line?(view, row)
        return false if view.line(row).empty?
        line = view.sources[row]
        before = 0
        while before < row
          return false if view.sources[before] == line && !view.line(before).empty?
          before += 1
        end
        true
      end

      # Loads the file a reading view's title names, refused when the list
      # no longer holds it, its cursor on the source line of the view's
      # cursor row.
      #: (Domain::Window, Domain::Buffer) -> Outcome
      def back(window, view)
        row = window.cursor.row
        offset = row - window.top
        line = row < view.sources.length ? view.sources[row] : 0
        first = first_of_line?(view, row)
        title = view.title
        path = title.byteslice(Domain::Buffer::READING_TITLE.bytesize, title.bytesize - Domain::Buffer::READING_TITLE.bytesize).to_s
        file = @buffers.for_path(path)
        return Outcome.failure(CLOSED) if file.nil?
        view.kept = false
        @buffers.load(file)
        line = file.line_count - 1 if line > file.line_count - 1
        col = 0
        left = file.last_cursor
        if first && left.row == line
          col = left.col
          max = file.line(line).length - 1
          col = max if col > max
          col = 0 if col < 0
        end
        window.cursor.move_to(line, col)
        window.scroll_top_to(line - offset, file.line_count)
        Outcome.none
      end

      # Whether the path names a Markdown file by its extension.
      #: (String) -> bool
      def markdown?(path)
        lower = Domain::Utf8.lower(path)
        lower.end_with?(".md") || lower.end_with?(".markdown")
      end
    end
  end
end
