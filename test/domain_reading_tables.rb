require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The tables of the reading view (markdown-reading, requirements "The
# reading view draws tables with no frame" and "A table wider than the
# measure wraps its cells"): no frame, a dim header, one faint rule as
# wide as the table, columns 3 cells apart, each aligned as its separator
# cell says, and the marks of a cell kept.
module DomainReadingTablesTest
  D = Carat::Domain

  # A three-column table, one column of each alignment.
  TABLE = "| Name | Kind | Size |\n|:-----|:----:|-----:|\n| alpha | file | 12 |\n| be | directory | 3,400 |"
  # The same kind of table, wider than 60 columns.
  WIDE = "| Option | Default | Meaning |\n|:--|:-:|--:|\n| option.icons | unicode | the glyph set the borders, bullets, and bars are drawn from |\n| option.jumptab | keep | where a jump to a file with no tab opens it |"

  # The document of a text read in an icon set at width cells, on the
  # reading surface (a page with no margin, so the rows are the text's
  # own) or as a documentation float. A typed helper: a table value is
  # untyped, and an untyped argument widens the library method it reaches
  # for every test (docs/spinel-notes.md).
  #: (untyped, String, Integer, bool) -> Carat::Domain::DocsText # a table value is mixed
  def self.page(text, set, width, reading)
    cells = width.to_i
    surface = reading ? D::DocsSurface.new(page: true, band: true, measure: cells, margin: 0, figure: cells) : D::DocsSurface.float(cells)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, set.to_s, raw, limit, surface), set.to_s, limit, surface)
  end

  # The spans of a document, each as row:start+length name, joined with
  # spaces.
  #: (Carat::Domain::DocsText) -> String
  def self.span_names(doc)
    quads = doc.spans
    out = []
    i = 0
    while i + 3 < quads.length
      out << "#{quads[i]}:#{quads[i + 1]}+#{quads[i + 2]} #{D::Highlight.name_of(quads[i + 3])}"
      i += 4
    end
    out.join(" ")
  end

  # The rows and the spans of a document at 100 cells, joined with " / ".
  #: (untyped) -> String # a table value is mixed
  def self.drawn(text)
    doc = page(text, "unicode", 100, true)
    "#{doc.texts.join("|")} / #{span_names(doc)}"
  end

  # The rows of a document in an icon set at width cells, joined with "|".
  #: (String, String, Integer) -> String
  def self.rows(text, set, width)
    page(text, set, width, true).texts.join("|")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_tables")

    # markdown-reading, scenario "A three-column table at 100 columns".
    plain = ["Name      Kind       Size", "─" * 25, "alpha     file         12", "be      directory   3,400"].join("|")
    spans = "0:0+4 @markup.table.head 0:10+4 @markup.table.head 0:21+4 @markup.table.head 1:0+25 @markup.mark"

    # Rows are [label, document, rows and spans].
    t.table([
      ["A three-column table has no frame, a dim header, a faint rule as wide as the table, columns 3 cells apart, each aligned as its column says", TABLE, "#{plain} / #{spans}"],
      ["a cell keeps its code span, strong run, and link", "| a | b |\n|---|---|\n| `x` | **y** [z](u) |", "a    b|────────|x    y z / 0:0+1 @markup.table.head 0:5+1 @markup.table.head 1:0+8 @markup.mark 2:0+1 @markup.raise 2:5+1 @markup.strong 2:7+1 @markup.link.label"],
      ["a table with no body row keeps its header and its rule", "| Name | Kind |\n|---|---|", "Name   Kind|" + "─" * 11 + " / 0:0+4 @markup.table.head 0:7+4 @markup.table.head 1:0+11 @markup.mark"],
      ["a short row is padded, a long one cut", "a | b\n---|---\nx |\ny | z | extra", "a    b|───────|x|y    z / 0:0+1 @markup.table.head 0:5+1 @markup.table.head 1:0+7 @markup.mark"],
      ["a table after text keeps the text its own row, one blank row between them", "text\n| a |\n| - |\n| b |", "text||a|──|b / 2:0+1 @markup.table.head 3:0+2 @markup.mark"]
    ]) do |text|
      drawn(text)
    end

    # markdown-reading, scenario "A table under ascii".
    ascii = rows(TABLE, "ascii", 100)
    t.assert_equal(["Name      Kind       Size|" + "-" * 25 + "|alpha     file         12|be      directory   3,400", true], [ascii, ascii.bytesize == ascii.length], "a table under ascii has a plain rule and no box character")

    # markdown-reading, scenario "A three-column table wider than 60
    # columns": the Meaning column wraps at 33 cells, the widest first,
    # every row is 60 cells wide or less, and a blank row parts the two
    # rows, which wrap.
    wide = ["Option" + " " * 11 + "Default" + " " * 29 + "Meaning",
      "─" * 60,
      "option.icons" + " " * 5 + "unicode" + " " * 10 + "the glyph set the borders,",
      " " * 28 + "bullets, and bars are drawn from",
      "",
      "option.jumptab" + " " * 4 + "keep" + " " * 8 + "where a jump to a file with no",
      " " * 48 + "tab opens it"]
    drawn_wide = page(WIDE, "unicode", 60, true).texts
    t.assert_equal([wide.join("|"), true], [drawn_wide.join("|"), drawn_wide.all? { |row| row.length <= 60 }], "a three-column table wider than 60 columns wraps its widest column first, no row wider than 60:\n#{wide.join("\n")}")

    # The documentation floats keep their bordered tables (hover-docs,
    # "Documentation floats draw tables bordered").
    float = page(TABLE, "unicode", 100, false).texts
    t.assert_equal("┌───────┬───────────┬───────┐", float[0], "a documentation float still draws its table in borders")
    t.assert_equal("", span_names(page(TABLE, "unicode", 100, false)), "and with no span")

    t.finish
  end
end

DomainReadingTablesTest.main if __FILE__ == $0
