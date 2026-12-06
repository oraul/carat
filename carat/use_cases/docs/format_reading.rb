require_relative "../../domain/editor_state"
require_relative "../../domain/docs_text"
require_relative "../../domain/markdown_text"
require_relative "../../domain/docs_surface"
require_relative "../../domain/color_depth"
require_relative "../../domain/pacer"
require_relative "../../ports/terminal_port"
require_relative "format_docs"

module Carat
  module UseCases
    # The rows and styles of the reading view of a Markdown text for a
    # window of a width: FormatDocs with the reading caps
    # (MarkdownText::READING_RAW_LIMIT bytes into READING_ROW_LIMIT rows) on
    # the reading surface of that width (DocsSurface.reading), its fenced
    # blocks drawn as bands only where the terminal shows more than 16
    # colours and NO_COLOR is not set. ToggleReading builds the view with
    # it, and the rebuild (ReadingTask) builds it again with it, its pacer
    # parking the task between slices (ToggleReading gives Pacer::NONE).
    class FormatReading
      attr_reader :format_docs #: FormatDocs
      attr_reader :terminal #: Ports::TerminalPort

      #: (format_docs: FormatDocs, terminal: Ports::TerminalPort) -> void
      def initialize(format_docs:, terminal:)
        @format_docs = format_docs
        @terminal = terminal
      end

      #: (Domain::EditorState, String, Integer, Domain::Pacer) -> Domain::DocsText
      def call(state, text, width, pacer)
        band = !@terminal.no_color? && @terminal.colors > Domain::ColorDepth::COLORS_16
        @format_docs.call(state, text, Domain::MarkdownText::READING_RAW_LIMIT, Domain::MarkdownText::READING_ROW_LIMIT, Domain::DocsSurface.reading(width, band), pacer)
      end
    end
  end
end
