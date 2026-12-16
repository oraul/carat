require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The code band of the reading view (markdown-reading, requirement "The
# reading view draws fenced code as a padded band"): a raise band of one
# width whatever its widest row, hung up to 2 cells into the margin, the
# code at the prose column with 2 empty cells on its right, no frame, a
# label ending at the measure end of a block that is not highlighted, and
# the faint mark on the rows a long line wraps to.
module DomainReadingCodeTest
  D = Carat::Domain
  RAISE = "@markup.raise"
  LABEL = "@markup.raise.label"

  # The document of a text on a surface, parsed and wrapped; lit says which
  # fenced block a highlighter tokenized (0 for none). A typed helper: a
  # table value is untyped, and an untyped argument widens the library
  # method it reaches for every test (docs/spinel-notes.md).
  #: (String, String, Carat::Domain::DocsSurface, Integer) -> Carat::Domain::DocsText
  def self.doc_of(text, set, surface, lit)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    parsed = D::MarkdownText.parse(text, set, raw, limit, surface)
    parsed.mark_lit(lit) if lit > 0
    D::MarkdownText.wrap(parsed, set, limit, surface)
  end

  # The spans of a document, each as row:start+length name, joined with
  # spaces.
  #: (Carat::Domain::DocsText) -> String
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
  #: (Integer) -> Carat::Domain::DocsSurface
  def self.surface_of(cols)
    D::DocsSurface.reading(cols.to_i, true)
  end

  # A page with no margin whose measure is cells, so a band starts at 0
  # with its code, and is 2 cells wider than the measure.
  #: (Integer) -> Carat::Domain::DocsSurface
  def self.flat(cells)
    D::DocsSurface.new(page: true, band: true, measure: cells, margin: 0, figure: cells)
  end

  # A row of a band width cells wide: its lead (spaces, or the mark of a
  # wrapped row and a space), the code, spaces, and the label ending 2
  # cells before the edge, where the band's right inset begins, when there
  # is one.
  #: (String, String, Integer, String) -> String
  def self.band_row(lead, code, width, label)
    used = lead.length + code.length
    return lead + code + " " * (width - used) if label.empty?
    lead + code + " " * (width - used - label.length - 2) + label + "  "
  end

  # The band's first cell in a window cols wide: max(2, m - 2), m the
  # margin (80, 120, and 160 columns).
  #: (Integer) -> Integer
  def self.left_of(cols)
    return 2 if cols == 80
    cols == 120 ? 22 : 42
  end

  # The band's last cell in a window cols wide: min(W - 3, m + M + 1), M
  # the measure.
  #: (Integer) -> Integer
  def self.right_of(cols)
    return 77 if cols == 80
    cols == 120 ? 97 : 117
  end

  # The text of one unwrapped row of a band in a window cols wide: spaces
  # up to the band, 2 cells of inset, the code, and the label ending at
  # the measure end e = R - 2 (the band's last cell less 2), 2 cells of
  # inset after it; a row with no label is padded to the band's last cell.
  #: (Integer, String, String) -> String
  def self.band_text(cols, code, label)
    right = right_of(cols)
    row = " " * left_of(cols) + "  " + code
    return row + " " * (right + 1 - row.length) if label.empty?
    row + " " * (right - 1 - label.length - row.length) + label + "  "
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_code")

    # markdown-reading, scenario "A code band at 80 columns": the band
    # spans columns 2 to 77, the code starts at column 4 as the paragraph
    # does, the empty line is a row of the band, and nothing frames it.
    doc = doc_of("Para\n\n```text\nx = 1\n\nyy = 22\n```", "unicode", surface_of(80), 0)
    band = [band_row("  ", "x = 1", 76, "text"), band_row("", "", 76, ""), band_row("  ", "yy = 22", 76, "")]
    shown = ["    Para", ""] + ([band_row("", "", 76, "")] + band + [band_row("", "", 76, "")]).map { |row| "  " + row }
    t.assert_equal(shown, doc.texts, "a code band at 80 columns hangs 2 cells into the margin, its code at the prose column, the empty line inside it, a fill row above and below, no frame")
    t.assert_equal("2:2+76 #{RAISE} 3:2+76 #{RAISE} 3:72+4 #{LABEL} 4:2+76 #{RAISE} 5:2+76 #{RAISE} 6:2+76 #{RAISE}", span_names(doc), "and every row is drawn in the raise, the label in the label group, no raw block span")
    t.assert_equal("    Para", doc.texts[0], "the paragraph above stands at the prose column")

    # markdown-reading, scenario "A code line wider than the band" at 60
    # columns: the band spans columns 2 to 57 with its code from 4 to 55,
    # the line wraps at the code's last cell on a character boundary and
    # the continuation row starts with the mark of a wrapped row in the
    # band's first cell.
    doc = doc_of("```\n" + "a" * 80 + "\n```", "unicode", surface_of(60), 0)
    shown = ["  " + band_row("", "", 56, ""), "  " + band_row("  ", "a" * 52, 56, ""), "  " + band_row("↪ ", "a" * 28, 56, ""), "  " + band_row("", "", 56, "")]
    t.assert_equal(shown, doc.texts, "a code line wider than the band wraps at the code's last cell and the continuation row starts with the mark")
    t.assert_equal("0:2+56 #{RAISE} 1:2+56 #{RAISE} 2:2+56 #{RAISE} 2:2+1 #{LABEL} 3:2+56 #{RAISE}", span_names(doc), "the mark is drawn in the label group over the raise")

    # markdown-reading, scenario "A code band under ascii".
    doc = doc_of("```\n" + "a" * 80 + "\n```", "ascii", surface_of(60), 0)
    t.assert_equal(["  " + band_row("", "", 56, ""), "  " + band_row("  ", "a" * 52, 56, ""), "  " + band_row("> ", "a" * 28, 56, ""), "  " + band_row("", "", 56, "")], doc.texts, "a code band under ascii marks a wrapped row with > and holds no character above code point 127")

    # markdown-reading, scenario "A label names an unhighlighted block".
    doc = doc_of("```text\nx\n```\n\n```\ny\n```", "unicode", flat(20), 0)
    pad = band_row("", "", 22, "")
    shown = [pad, band_row("", "x", 22, "text"), pad, "", pad, band_row("", "y", 22, "code"), pad]
    t.assert_equal(shown, doc.texts, "a block fenced text and a block fenced with no name end their first rows with text and with code")
    t.assert_equal("0:0+22 #{RAISE} 1:0+22 #{RAISE} 1:16+4 #{LABEL} 2:0+22 #{RAISE} 4:0+22 #{RAISE} 5:0+22 #{RAISE} 5:16+4 #{LABEL} 6:0+22 #{RAISE}", span_names(doc), "each label is in the label group, ending 2 cells before the band's right edge")

    # markdown-reading, scenario "A highlighted block has no label": the
    # tokens a highlighter gave stay over the band.
    parsed = D::MarkdownText.parse("```ruby\nx = 1\n```", "unicode", D::MarkdownText::READING_RAW_LIMIT, D::MarkdownText::READING_ROW_LIMIT, flat(20))
    parsed.mark_lit(1)
    parsed.add_span(0, 2, 3, D::Highlight::SYNTAX_FIRST)
    lit = D::MarkdownText.wrap(parsed, "unicode", D::MarkdownText::READING_ROW_LIMIT, flat(20))
    t.assert_equal([band_row("", "", 22, ""), band_row("", "x = 1", 22, ""), band_row("", "", 22, "")], lit.texts, "a highlighted block has no label")
    t.assert_equal("0:0+22 #{RAISE} 1:0+22 #{RAISE} 1:0+1 #{D::Highlight.name_of(D::Highlight::SYNTAX_FIRST)} 2:0+22 #{RAISE}", span_names(lit), "its tokens keep their groups over the raise")

    # markdown-reading, scenario "The label gives way to a long first
    # line": 70 cells of a 72-cell measure leave no room for the label.
    doc = doc_of("```text\n" + "x" * 70 + "\n```", "unicode", surface_of(80), 0)
    t.assert_equal(["  " + band_row("", "", 76, ""), "  " + band_row("  ", "x" * 70, 76, ""), "  " + band_row("", "", 76, "")], doc.texts, "the label gives way to a long first line and the line is drawn whole")

    # markdown-reading, scenario "A code band at 80 columns" and "A code
    # band at 60, 100, and 160 columns": every band runs from L to R of
    # its window whatever its widest row, the code from the margin to the
    # measure end, 2 cells of inset on each side. The first block of the
    # edge-case document has a line of 141 cells, wider than every window.
    config = "config = Carat::Config.load(path: \"/etc/carat/caratrc\", strict: true, fallback: Carat::Config::DEFAULTS, on_error: ->(e) { warn(e.message) })"
    [80, 120, 160].each do |cols|
      left = left_of(cols)
      width = right_of(cols) - left + 1
      edge = right_of(cols) - 2
      where = "at #{cols} columns"
      doc = doc_of("```ruby\n" + config + "\n```", "unicode", surface_of(cols), 0)
      t.assert_equal(4, doc.count, "a block with a line of 141 cells wraps into two rows, between two fill rows #{where}")
      t.assert_equal("0:#{left}+#{width} #{RAISE} 1:#{left}+#{width} #{RAISE} 2:#{left}+#{width} #{RAISE} 2:#{left}+1 #{LABEL} 3:#{left}+#{width} #{RAISE}", span_names(doc), "a band whose widest row is wider than the window is as wide as any other, the band from #{left} to #{right_of(cols)}, #{where}")
      t.assert_equal(["  ", "  "], [doc.texts[1].byteslice(doc.texts[1].bytesize - 2, 2), doc.texts[2].byteslice(doc.texts[2].bytesize - 2, 2)], "a full row and a wrapped row leave the 2 cells after the measure end empty #{where}")
      t.assert_equal([left + width, left + width], [doc.texts[1].length, doc.texts[2].length], "no row of the band is wider than the band #{where}")
      t.assert_equal("  ", doc.texts[1].byteslice(left, 2), "the 2 cells in front of the code of the first row are empty #{where}")

      doc = doc_of("```sh\necho one\n```\n\n```json\n{\"theme\": \"carat-dark\"}\n```\n\n```\nplain text in a fence\nsecond line\n```", "unicode", surface_of(cols), 0)
      pad = band_text(cols, "", "")
      shown = [pad, band_text(cols, "echo one", "sh"), pad, "", pad, band_text(cols, "{\"theme\": \"carat-dark\"}", "json"), pad, "", pad, band_text(cols, "plain text in a fence", "code"), band_text(cols, "second line", ""), pad]
      t.assert_equal(shown, doc.texts, "a label ends at the measure end e = #{edge}, the band's last cell less 2, on the first row only #{where}")
      t.assert_equal("0:#{left}+#{width} #{RAISE} 1:#{left}+#{width} #{RAISE} 1:#{edge - 1}+2 #{LABEL} 2:#{left}+#{width} #{RAISE} 4:#{left}+#{width} #{RAISE} 5:#{left}+#{width} #{RAISE} 5:#{edge - 3}+4 #{LABEL} 6:#{left}+#{width} #{RAISE} 8:#{left}+#{width} #{RAISE} 9:#{left}+#{width} #{RAISE} 9:#{edge - 3}+4 #{LABEL} 10:#{left}+#{width} #{RAISE} 11:#{left}+#{width} #{RAISE}", span_names(doc), "the labels sh, json, and code are in the label group at the measure end #{where}")
    end

    # markdown-reading, scenario "The label gives way to a long first
    # line": the label needs 2 cells between the code and itself. At 80
    # columns a label of 4 cells starts at cell 72: a code of 66 cells,
    # ending at cell 69, leaves 2, a code of 67 leaves 1.
    doc = doc_of("```text\n" + "x" * 66 + "\n```\n\n```text\n" + "x" * 67 + "\n```", "unicode", surface_of(80), 0)
    pad = band_text(80, "", "")
    t.assert_equal([pad, band_text(80, "x" * 66, "text"), pad, "", pad, band_text(80, "x" * 67, ""), pad], doc.texts, "a label keeps 2 cells between itself and the code, and gives way to a code that leaves 1")

    # markdown-reading, requirement "The reading view draws fenced code as
    # a padded band": a fill row above and below, and the rows past row_limit stay out.
    doc = doc_of("a\n\n```\nb\n```\n\nc", "unicode", flat(30), 0)
    t.assert_equal(["a", "", band_row("", "", 32, ""), band_row("", "b", 32, "code"), band_row("", "", 32, ""), "", "c"], doc.texts, "a band has a fill row above and below it, a blank page row beyond each")

    # hover-docs: a float keeps its code flush with the prose and its raw
    # block span from column 0, with no band.
    float = D::MarkdownText.parse("```text\nx\n```", "unicode", D::MarkdownText::RAW_LIMIT, D::MarkdownText::ROW_LIMIT, D::DocsSurface.float(30))
    float = D::MarkdownText.wrap(float, "unicode", D::MarkdownText::ROW_LIMIT, D::DocsSurface.float(30))
    t.assert_equal(["x", "0:0+1 @markup.raw.block"], [float.texts.join("|"), span_names(float)], "a documentation float draws its code flush with its raw block span")

    t.finish
  end
end

DomainReadingCodeTest.main if __FILE__ == $0
