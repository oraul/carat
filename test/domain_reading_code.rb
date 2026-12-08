require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The code band of the reading view (markdown-reading, requirement "The
# reading view draws fenced code as a band"): a raise band hung up to 2
# cells into the margin, the code at the prose column, no frame and no padding
# row, a label at the top right of a block that is not highlighted, and the
# faint mark on the rows a long line wraps to.
module DomainReadingCodeTest
  D = Carat::Domain
  RAISE = "@markup.raise"
  LABEL = "@markup.raise.label"

  # The document of a text on a surface, parsed and wrapped; lit says which
  # fenced block a highlighter tokenized (0 for none). A typed helper: a
  # table value is untyped, and an untyped argument widens the library
  # method it reaches for every test (docs/spinel-notes.md).
  def self.doc_of(text, set, surface, lit)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    parsed = D::MarkdownText.parse(text, set, raw, limit, surface)
    parsed.mark_lit(lit) if lit > 0
    D::MarkdownText.wrap(parsed, set, limit, surface)
  end

  # The spans of a document, each as row:start+length name, joined with
  # spaces.
  def self.span_names(doc)
    quads = doc.spans
    out = []
    i = 0
    while i + 3 < quads.length
      out << "#{quads[i]}:#{quads[i + 1]}+#{quads[i + 2]} #{D::Highlight.name_of(D::Highlight.base(quads[i + 3]))}"
      i += 4
    end
    out.join(" ")
  end

  # The reading surface of a window cols wide.
  def self.surface_of(cols)
    D::DocsSurface.reading(cols.to_i, true)
  end

  # A page with no margin whose measure is cells, so a band starts at 0
  # with its code, and is 2 cells wider than the measure.
  def self.flat(cells)
    D::DocsSurface.new(page: true, band: true, measure: cells, margin: 0, figure: cells)
  end

  # A row of a band width cells wide: its lead (spaces, or the mark of a
  # wrapped row and a space), the code, spaces, and the label ending one
  # cell before the edge when there is one.
  def self.band_row(lead, code, width, label)
    used = lead.length + code.length
    return lead + code + " " * (width - used) if label.empty?
    lead + code + " " * (width - used - label.length - 1) + label + " "
  end

  def self.main
    t = Carat::Testing.new("domain_reading_code")

    # markdown-reading, scenario "A code band at 80 columns": the band
    # spans columns 2 to 77, the code starts at column 4 as the paragraph
    # does, the empty line is a row of the band, and nothing frames it.
    doc = doc_of("Para\n\n```text\nx = 1\n\nyy = 22\n```", "unicode", surface_of(80), 0)
    band = [band_row("  ", "x = 1", 76, "text"), band_row("", "", 76, ""), band_row("  ", "yy = 22", 76, "")]
    shown = ["    Para", ""] + band.map { |row| "  " + row }
    t.assert_equal(shown, doc.texts, "a code band at 80 columns hangs 2 cells into the margin, its code at the prose column, the empty line inside it, no frame or padding row")
    t.assert_equal("2:2+76 #{RAISE} 2:73+4 #{LABEL} 3:2+76 #{RAISE} 4:2+76 #{RAISE}", span_names(doc), "and every row is drawn in the raise, the label in the label group, no raw block span")
    t.assert_equal("    Para", doc.texts[0], "the paragraph above stands at the prose column")

    # markdown-reading, scenario "A code line wider than the band" at 60
    # columns: the band spans columns 2 to 57, the line wraps at the
    # measure on a character boundary and the continuation row starts with
    # the mark of a wrapped row, which takes the first 2 cells of the
    # code's room since the band starts at the margin.
    doc = doc_of("```\n" + "a" * 80 + "\n```", "unicode", surface_of(60), 0)
    shown = ["  " + band_row("", "a" * 56, 56, ""), "  " + band_row("↪ ", "a" * 24, 56, "")]
    t.assert_equal(shown, doc.texts, "a code line wider than the band wraps at the measure and the continuation row starts with the mark")
    t.assert_equal("0:2+56 #{RAISE} 1:2+56 #{RAISE} 1:2+1 #{LABEL}", span_names(doc), "the mark is drawn in the label group over the raise")

    # markdown-reading, scenario "A code band under ascii".
    doc = doc_of("```\n" + "a" * 80 + "\n```", "ascii", surface_of(60), 0)
    t.assert_equal(["  " + band_row("", "a" * 56, 56, ""), "  " + band_row("> ", "a" * 24, 56, "")], doc.texts, "a code band under ascii marks a wrapped row with > and holds no character above code point 127")

    # markdown-reading, scenario "A label names an unhighlighted block".
    doc = doc_of("```text\nx\n```\n\n```\ny\n```", "unicode", flat(20), 0)
    shown = [band_row("", "x", 22, "text"), "", band_row("", "y", 22, "code")]
    t.assert_equal(shown, doc.texts, "a block fenced text and a block fenced with no name end their first rows with text and with code")
    t.assert_equal("0:0+22 #{RAISE} 0:17+4 #{LABEL} 2:0+22 #{RAISE} 2:17+4 #{LABEL}", span_names(doc), "each label is in the label group, one cell before the band's right edge")

    # markdown-reading, scenario "A highlighted block has no label": the
    # tokens a highlighter gave stay over the band.
    parsed = D::MarkdownText.parse("```ruby\nx = 1\n```", "unicode", D::MarkdownText::READING_RAW_LIMIT, D::MarkdownText::READING_ROW_LIMIT, flat(20))
    parsed.mark_lit(1)
    parsed.add_span(0, 2, 3, D::Highlight::SYNTAX_FIRST)
    lit = D::MarkdownText.wrap(parsed, "unicode", D::MarkdownText::READING_ROW_LIMIT, flat(20))
    t.assert_equal([band_row("", "x = 1", 22, "")], lit.texts, "a highlighted block has no label")
    t.assert_equal("0:0+22 #{RAISE} 0:0+1 #{D::Highlight.name_of(D::Highlight::SYNTAX_FIRST)}", span_names(lit), "its tokens keep their groups over the raise")

    # markdown-reading, scenario "The label gives way to a long first
    # line": 70 cells of a 72-cell measure leave no room for the label.
    doc = doc_of("```text\n" + "x" * 70 + "\n```", "unicode", surface_of(80), 0)
    t.assert_equal(["  " + band_row("  ", "x" * 70, 76, "")], doc.texts, "the label gives way to a long first line and the line is drawn whole")

    # markdown-reading, requirement "The reading view draws fenced code as
    # a band": no row above or below, and the rows past row_limit stay out.
    doc = doc_of("a\n\n```\nb\n```\n\nc", "unicode", flat(30), 0)
    t.assert_equal(["a", "", band_row("", "b", 32, "code"), "", "c"], doc.texts, "a band has no padding row above or below it")

    # hover-docs: a float keeps its code flush with the prose and its raw
    # block span from column 0, with no band.
    float = D::MarkdownText.parse("```text\nx\n```", "unicode", D::MarkdownText::RAW_LIMIT, D::MarkdownText::ROW_LIMIT, D::DocsSurface.float(30))
    float = D::MarkdownText.wrap(float, "unicode", D::MarkdownText::ROW_LIMIT, D::DocsSurface.float(30))
    t.assert_equal(["x", "0:0+1 @markup.raw.block"], [float.texts.join("|"), span_names(float)], "a documentation float draws its code flush with its raw block span")

    t.finish
  end
end

DomainReadingCodeTest.main if __FILE__ == $0
