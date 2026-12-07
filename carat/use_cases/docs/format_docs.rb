require_relative "../../domain/editor_state"
require_relative "../../domain/docs_text"
require_relative "../../domain/markdown_text"
require_relative "../../domain/pacer"
require_relative "../../domain/docs_surface"
require_relative "../../domain/filetype"
require_relative "../../domain/syntax_line"
require_relative "../plugins/plugin_syntax"

module Carat
  module UseCases
    # Documentation markdown as the rows a docs float shows, with their
    # markup spans (MarkdownText) and, when syntax is on, the tokens of
    # each fenced block whose language an enabled plugin tokenizes: each
    # code line without its indent, from the state the line
    # before it in the block ended in, its tokens moved past the indent
    # and drawn over the block's own group. A tokenizer that raises is
    # disabled by the plugin guard and the rest of its block stays plain
    # code. The lines are tokenized whole, then wrapped with their spans;
    # a table is drawn at the width as it is parsed. The pacer is lapped once
    # per source line read, per row tokenized, and per row wrapped, so a
    # caller may stop between two (Domain::Pacer::NONE never does).
    # The bullets, bars, and rules are those of option.icons, and the
    # caller names the caps: a file's reading view (ToggleReading) reads
    # up to MarkdownText::READING_RAW_LIMIT bytes into READING_ROW_LIMIT
    # rows, the documentation floats (ShowHover, ShowCompletionDocs)
    # RAW_LIMIT bytes into ROW_LIMIT rows; the surface (DocsSurface) says
    # which: the reading view asks for its fenced blocks as a band, the
    # floats keep them flush with the prose, marked by their fill.
    class FormatDocs
      attr_reader :syntax #: PluginSyntax

      #: (syntax: PluginSyntax) -> void
      def initialize(syntax:)
        @syntax = syntax
      end

      #: (Domain::EditorState, String, Integer, Integer, Domain::DocsSurface, Domain::Pacer) -> Domain::DocsText
      def call(state, text, raw_limit, row_limit, surface, pacer)
        set = state.options.icons
        doc = Domain::MarkdownText.parse_paced(text, set, raw_limit, row_limit, surface, pacer)
        highlight(doc, Domain::MarkdownText.code_indent(surface), pacer) if state.options.syntax_on
        Domain::MarkdownText.wrap_paced(doc, set, row_limit, surface, pacer)
      end

      private

      # Adds the tokens of every fenced row of a tokenized language (never a
      # diagram's, a mermaid fence), a short
      # fence name (rb) read as the type the filetype table gives it, and marks
      # its block as highlighted, which the reading surface draws with no
      # label.
      #: (Domain::DocsText, Integer, Domain::Pacer) -> void
      def highlight(doc, indent, pacer)
        entry = nil
        kind = ""
        block = 0
        start = 0
        row = 0
        while row < doc.count
          pacer.lap
          name = doc.syntax(row)
          if !name.empty? && doc.block(row) != block
            block = doc.block(row)
            kind = name
            entry = nil
            unless name == Domain::MarkdownText::DIAGRAM
              entry = @syntax.provider(kind)
              if entry.nil?
                kind = Domain::Filetype.from_extension(name)
                entry = kind.empty? ? nil : @syntax.provider(kind)
              end
            end
            start = 0
          end
          if !name.empty? && !entry.nil?
            line = doc.line(row)
            code = line.byteslice(indent, line.bytesize - indent).to_s
            finish = @syntax.tokenize(entry, kind, code, start)
            if finish == Domain::SyntaxLine::FAILED
              entry = nil
            else
              start = finish
              doc.mark_lit(block)
              add_tokens(doc, row, indent, @syntax.copied_tokens)
            end
          end
          row += 1
        end
      end

      # Adds the (start, length, group) triples to the row past its
      # indent.
      #: (Domain::DocsText, Integer, Integer, Array[Integer]) -> void
      def add_tokens(doc, row, indent, tokens)
        i = 0
        while i + 2 < tokens.length
          from = indent + tokens[i]
          doc.add_span(row, from, from + tokens[i + 1], tokens[i + 2])
          i += 3
        end
      end
    end
  end
end
