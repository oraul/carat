require_relative "../../domain/editor_state"
require_relative "../../domain/command"
require_relative "../../domain/buffer"
require_relative "../../domain/buffer_list"
require_relative "../../domain/markdown_text"
require_relative "../../domain/docs_surface"
require_relative "../../domain/color_depth"
require_relative "../../ports/terminal_port"
require_relative "../outcome"
require_relative "format_docs"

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
    # cap read only up to it. Pressed in a reading view, it loads the file
    # its title names again, its cursor where it was left. Any other
    # buffer, or a file closed meanwhile, is refused with a message.
    class ToggleReading
      NOT_MARKDOWN = "Not a Markdown buffer"
      CLOSED = "The Markdown file is closed"
      private_constant :NOT_MARKDOWN, :CLOSED

      attr_reader :buffers #: Domain::BufferList
      attr_reader :format_docs #: FormatDocs
      attr_reader :terminal #: Ports::TerminalPort

      #: (buffers: Domain::BufferList, format_docs: FormatDocs, terminal: Ports::TerminalPort) -> void
      def initialize(buffers:, format_docs:, terminal:)
        @buffers = buffers
        @format_docs = format_docs
        @terminal = terminal
      end

      #: (Domain::EditorState, Domain::Command) -> Outcome
      def call(state, command)
        window = state.window
        source = window.buffer
        return back(source) if source.reading?
        path = source.path_text
        return Outcome.failure(NOT_MARKDOWN) unless markdown?(path)
        text = Domain::MarkdownText.gather(source.lines, Domain::MarkdownText::READING_RAW_LIMIT)
        band = !@terminal.no_color? && @terminal.colors > Domain::ColorDepth::COLORS_16
        docs = @format_docs.call(state, text, Domain::MarkdownText::READING_RAW_LIMIT, Domain::MarkdownText::READING_ROW_LIMIT, Domain::DocsSurface.reading(window.width, band))
        buffer = Domain::Buffer.from_docs(docs.texts, docs.styles)
        buffer.owner = Domain::Buffer::READING_OWNER
        buffer.outline = docs.outline
        buffer.title = Domain::Buffer::READING_TITLE + path
        @buffers.load(buffer)
        Outcome.none
      end

      private

      # Loads the file a reading view's title names, refused when the list
      # no longer holds it.
      #: (Domain::Buffer) -> Outcome
      def back(view)
        title = view.title
        path = title.byteslice(Domain::Buffer::READING_TITLE.bytesize, title.bytesize - Domain::Buffer::READING_TITLE.bytesize).to_s
        file = @buffers.for_path(path)
        return Outcome.failure(CLOSED) if file.nil?
        @buffers.load(file)
        Outcome.none
      end

      # Whether the path names a Markdown file by its extension.
      #: (String) -> bool
      def markdown?(path)
        lower = path.downcase
        lower.end_with?(".md") || lower.end_with?(".markdown")
      end
    end
  end
end
