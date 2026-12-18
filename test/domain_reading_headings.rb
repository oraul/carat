require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The headings of the reading view (markdown-reading, requirements "The
# reading view draws headings in their style" and "The reading view parts
# headings by blank rows"): tone and space, no marks.
module DomainReadingHeadingsTest
  D = Carat::Domain

  # The document of a text read as the reading view reads it at width
  # cells with no margin, so the rows are the text's own. A typed helper:
  # a table value is untyped, and an untyped argument widens the library
  # method it reaches for every test (docs/spinel-notes.md).
  #: (untyped, Integer) -> Carat::Domain::DocsText # a table value is mixed
  def self.page(text, width)
    cells = width.to_i
    surface = D::DocsSurface.new(page: true, band: true, measure: cells, margin: 0, figure: cells)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, "unicode", raw, limit, surface), "unicode", limit, surface)
  end

  # The rows of a document at width cells, joined with "|".
  #: (untyped, Integer) -> String # a table value is mixed
  def self.rows(text, width)
    page(text, width).texts.join("|")
  end

  # The spans of a document at width cells, each as row:start+length
  # name, joined with spaces.
  #: (untyped, Integer) -> String # a table value is mixed
  def self.spans(text, width)
    span_names(page(text, width))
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

  # The rows and the spans of a document at 40 cells, joined with " / ".
  #: (untyped) -> String # a table value is mixed
  def self.drawn(text)
    "#{rows(text, 40)} / #{spans(text, 40)}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_headings")

    # Rows are [label, document, rows and spans].
    t.table([
      # markdown-reading, scenario "The first level one heading is the title".
      ["The first level one heading is the title, one blank row below it", "# Guide\nText", "Guide||Text / 0:0+5 @markup.heading.title"],
      ["a later level one heading takes the heading tone, two blank rows above it", "# Guide\n\ntext\n\n# Other\n\nmore", "Guide||text|||Other||more / 0:0+5 @markup.heading.title 5:0+5 @markup.heading"],
      ["a level two heading too, with its two rows above kept from a paragraph with no blank row", "a\n## B\nc", "a|||B||c / 3:0+1 @markup.heading"],
      # markdown-reading, scenario "Blank rows around a heading".
      ["Blank rows around a heading: two above and one below a level two, one above and none below a level three", "a\n\n## B\n\nc\n\n### D\ne\n\nf", "a|||B||c||D|e||f / 3:0+1 @markup.heading 7:0+1 @markup.heading"],
      ["a level three heading has one blank row above even with none in the source", "a\n### C\nd", "a||C|d / 2:0+1 @markup.heading"],
      # markdown-reading, scenario "Minor headings take their tone".
      ["Minor headings take their tone, level three in the heading tone and levels four to six in the minor", "### C\n\n#### D\n\n##### E\n\n###### F", "C||D||E||F / 0:0+1 @markup.heading 2:0+1 @markup.heading.minor 4:0+1 @markup.heading.minor 6:0+1 @markup.heading.minor"],
      ["a heading draws no marker at any level", "# a\n\n## b\n\n### c\n\n#### d\n\n##### e\n\n###### f", "a|||b||c||d||e||f / 0:0+1 @markup.heading.title 3:0+1 @markup.heading 5:0+1 @markup.heading 7:0+1 @markup.heading.minor 9:0+1 @markup.heading.minor 11:0+1 @markup.heading.minor"],
      ["a blank run of four rows before a level two heading reads as two", "a\n\n\n\n\n## B", "a|||B / 3:0+1 @markup.heading"],
      ["every other gap stays one row", "a\n\n\n\n\nb", "a||b / "],
      ["a level two heading after the title keeps two rows, the title's one below read into them", "# A\n## B", "A|||B / 0:0+1 @markup.heading.title 3:0+1 @markup.heading"],
      ["the first level one heading is the title wherever it comes, one blank row above it, and a later one has two", "text\n\n# A\n\n# B", "text||A|||B / 2:0+1 @markup.heading.title 5:0+1 @markup.heading"],
      ["a heading's inline marks are drawn over its tone", "# Use *map*", "Use map / 0:0+7 @markup.heading.title 0:4+3 @markup.italic"],
      ["a heading with a pipe is still a heading", "## a | b", "a | b / 0:0+5 @markup.heading"]
    ]) do |text|
      drawn(text)
    end

    # markdown-reading, scenario "A heading in the reading view".
    t.assert_equal("Title / 0:0+5 @markup.heading", drawn("## Title"), "A heading in the reading view reads its text in @markup.heading, no marker")

    # markdown-reading, scenario "A heading wraps under its first word":
    # at 20 cells a long heading wraps at the measure and each row starts
    # at the left edge, on a page with a margin too.
    long = rows("## " + "word " * 8, 20).split("|")
    t.assert_equal([2, true, true], [long.length, long.all? { |row| row.length <= 20 && !row.start_with?(" ") }, long.all? { |row| !row.include?("#") }], "A heading wraps under its first word: it wraps at 20 cells, every row at the left edge and none holding a marker")
    placed = D::MarkdownText.wrap(D::MarkdownText.parse("## Title", "unicode", D::MarkdownText::READING_RAW_LIMIT, D::MarkdownText::READING_ROW_LIMIT, D::DocsSurface.reading(80, true)), "unicode", D::MarkdownText::READING_ROW_LIMIT, D::DocsSurface.reading(80, true))
    t.assert_equal("    Title", placed.line(0), "a heading starts at the page's margin, never hanging into it")

    # The floats keep their heading: its group for every level and no
    # blank rows (hover-docs, "The documentation float shows markdown as
    # rows").
    float = D::MarkdownText.wrap(D::MarkdownText.parse("a\n# T\n#### M\nb", "unicode", D::MarkdownText::RAW_LIMIT, D::MarkdownText::ROW_LIMIT, D::DocsSurface.float(40)), "unicode", D::MarkdownText::ROW_LIMIT, D::DocsSurface.float(40))
    t.assert_equal("a|T|M|b / 1:0+1 @markup.heading 2:0+1 @markup.heading", "#{float.texts.join("|")} / #{span_names(float)}", "a documentation float keeps one heading group at every level and no blank rows")

    t.finish
  end
end

DomainReadingHeadingsTest.main if __FILE__ == $0
