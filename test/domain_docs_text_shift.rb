require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The move of a reading page's rows (markdown-reading, "The reading view
# wraps at a centred measure"): DocsText#shift_rows moves every row right
# by its own count of cells and its spans with it in one pass over the
# spans, so MarkdownText.place does not scan every span once per row.
module DomainDocsTextShiftTest
  D = Carat::Domain
  H = Carat::Domain::Highlight

  # The spans of a document, each as row:start+length, joined with spaces.
  #: (Carat::Domain::DocsText) -> String
  def self.span_list(doc)
    quads = doc.spans
    out = []
    i = 0
    while i + 3 < quads.length
      out << "#{quads[i]}:#{quads[i + 1]}+#{quads[i + 2]}"
      i += 4
    end
    out.join(" ")
  end

  # Three rows and an empty one, with spans on rows 0, 2, and 3 out of
  # row order, as a later span painted over an earlier row's.
  #: () -> Carat::Domain::DocsText
  def self.sample_docs
    doc = D::DocsText.new
    doc.add_row("ab", "", 0)
    doc.add_row("", "", 0)
    doc.add_row("cd", "", 0)
    doc.add_row("ef", "", 0)
    doc.add_span(0, 0, 1, H::MARKUP_STRONG)
    doc.add_span(2, 1, 2, H::MARKUP_ITALIC)
    doc.add_span(3, 0, 2, H::MARKUP_STRONG)
    doc.add_span(0, 1, 2, H::MARKUP_ITALIC)
    doc
  end

  # A reading page of a text at an 80-cell window, its band drawn.
  #: (String) -> Carat::Domain::DocsText
  def self.page(text)
    surface = D::DocsSurface.reading(80, true)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text, "unicode", raw, limit, surface), "unicode", limit, surface)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_docs_text_shift")

    doc = sample_docs
    starts = Array.new(doc.count, 0)
    starts[0] = 4
    starts[1] = 4
    starts[3] = 2
    doc.shift_rows(starts)
    t.assert_equal(["    ab", "", "cd", "  ef"], doc.texts, "each non-empty row starts with its own count of spaces, an empty row stays empty")
    t.assert_equal("0:4+1 2:1+1 3:2+2 0:5+1", span_list(doc), "each span moves with its row, in the order it paints, a row of 0 staying")

    none = sample_docs
    none.shift_rows(Array.new(none.count, 0))
    t.assert_equal(["ab", "", "cd", "ef"], none.texts, "a row of 0 cells keeps its text")
    t.assert_equal("0:0+1 2:1+1 3:0+2 0:1+1", span_list(none), "and its spans")

    # The whole page: a prose row at the margin and a figure run centred,
    # their spans moved with them.
    drawn = page("Some **bold** text.\n\n| a | b |\n|---|---|\n| c | d |")
    margin = D::DocsSurface.reading(80, true).margin
    t.assert_equal(" " * margin + "Some bold text.", drawn.line(0), "a prose row starts at the margin")
    t.assert_equal([margin + 5, 4, H::MARKUP_STRONG], drawn.tokens_of(0), "its strong span moves with it")
    t.assert_true(drawn.line(2).start_with?(" " * margin), "a table row starts at least at the margin")

    t.finish
  end
end

DomainDocsTextShiftTest.main if __FILE__ == $0
