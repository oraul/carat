require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The records of a table that cannot fit (markdown-reading, requirement
# "A table that cannot fit is drawn as records"; hover-docs, scenario "A
# table the float cannot fit"): each body row a record of dim headers and
# values, never scrolling and never falling back to the source lines.
module DomainReadingRecordsTest
  D = Carat::Domain

  # A three-column table with two body rows.
  TABLE = "| Name | Kind | Size |\n|:-----|:----:|-----:|\n| alpha | file | 12 |\n| be | directory | 3,400 |"

  # The document of a text read in an icon set at width cells, on the
  # reading surface (a page with no margin, so the rows are the text's
  # own) or as a documentation float. A typed helper: a table value is
  # untyped, and an untyped argument widens the library method it reaches
  # for every test (docs/spinel-notes.md).
  #: (untyped, String, untyped, bool) -> Carat::Domain::DocsText # a table value is mixed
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

  # The rows and the spans of a document of an input [text, width] on the
  # reading surface, joined with " / ".
  #: (untyped) -> String # a table value is mixed
  def self.reading(input)
    doc = page(input[0], "unicode", input[1], true)
    "#{doc.texts.join("|")} / #{span_names(doc)}"
  end

  # The rows of a document of an input [text, width] as a documentation
  # float draws it, joined with "|".
  #: (untyped) -> String # a table value is mixed
  def self.float(input)
    page(input[0], "unicode", input[1], false).texts.join("|")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_records")

    # markdown-reading, scenario "A table that cannot fit": at 11 cells
    # the three columns of 2 and the gaps of 3 need 12. Rows are [label,
    # [document, width], rows and spans].
    records = "Name  alpha|Kind  file|Size  12||Name  be|Kind  direc|      tory|Size  3,400"
    marks = "0:0+4 @markup.heading.minor 1:0+4 @markup.heading.minor 2:0+4 @markup.heading.minor 4:0+4 @markup.heading.minor 5:0+4 @markup.heading.minor 7:0+4 @markup.heading.minor"
    t.table([
      ["A table that cannot fit is a record per body row, a dim header and a value a row, one blank row between records, a long value wrapped at the value column", [TABLE, 11], "#{records} / #{marks}"],
      ["a wrapped value hangs at the value column, a long word cut", ["| k | v |\n|---|---|\n| a | one two three |", 6], "k  a|v  one|   two|   thr|   ee / 0:0+1 @markup.heading.minor 1:0+1 @markup.heading.minor"],
      ["a cell keeps its marks in a record", ["| k | v |\n|---|---|\n| `x` | **y** |", 6], "k  x|v  y / 0:0+1 @markup.heading.minor 0:3+1 @markup.raise 1:0+1 @markup.heading.minor 1:3+1 @markup.strong"],
      ["a table with no body row shows its headers, a row each", ["| a | b |\n|---|---|", 3], "a|b / 0:0+1 @markup.heading.minor 1:0+1 @markup.heading.minor"],
      ["a record's empty value leaves its header alone on its row", ["| a | b | c |\n|---|---|---|\n| x | y |", 11], "a  x|b  y|c / 0:0+1 @markup.heading.minor 1:0+1 @markup.heading.minor 2:0+1 @markup.heading.minor"],
      ["the values start at the widest header plus 2 cells", ["| id | description | c | d |\n|---|---|---|---|\n| 1 | first | x | y |", 16], "id" + " " * 11 + "1|description  fir|" + " " * 13 + "st|c" + " " * 12 + "x|d" + " " * 12 + "y / 0:0+2 @markup.heading.minor 1:0+11 @markup.heading.minor 3:0+1 @markup.heading.minor 4:0+1 @markup.heading.minor"],
      # markdown-reading, scenario "A narrow table right after text".
      ["a narrow table right after text leaves the text its own row, one blank row between them", ["text\n| a | b | c |\n|---|---|---|\n| alpha | bc | d |", 11], "text||a  alpha|b  bc|c  d / 2:0+1 @markup.heading.minor 3:0+1 @markup.heading.minor 4:0+1 @markup.heading.minor"],
      # markdown-reading, requirement "A table ends where another block
      # starts": the records end at the line that opens a block.
      ["a line after the records is its own row, one blank row after them", ["| a | b | c |\n|---|---|---|\n| x | y | z |\nafter", 11], "a  x|b  y|c  z||after / 0:0+1 @markup.heading.minor 1:0+1 @markup.heading.minor 2:0+1 @markup.heading.minor"],
      ["a list item with a pipe after the records ends them", ["| a | b | c |\n|---|---|---|\n| x | y | z |\n- i | j", 11], "a  x|b  y|c  z||•  i | j / 0:0+1 @markup.heading.minor 1:0+1 @markup.heading.minor 2:0+1 @markup.heading.minor 4:0+1 @markup.mark"]
    ]) do |input|
      reading(input)
    end

    # The page never scrolls sideways and never shows its source: no row is
    # wider than the width, no row holds a pipe or a frame.
    narrow = page(TABLE, "unicode", 11, true).texts
    t.assert_equal([true, false], [narrow.all? { |row| row.length <= 11 }, narrow.join.include?("|") || narrow.join.include?("│")], "a table that cannot fit never shows a pipe or a frame and no row is wider than the window")
    tiny = page(TABLE, "unicode", 3, true).texts
    t.assert_equal(true, tiny.all? { |row| row.length <= 3 }, "a table in a window of 3 cells still draws within it")
    plain = page(TABLE, "ascii", 11, true).texts.join("")
    t.assert_equal(true, plain.bytesize == plain.length, "the records of the ascii set hold only ASCII")

    # hover-docs, scenario "A table the float cannot fit": at 15 cells the
    # bordered frame needs 16.
    t.table([
      ["A table the float cannot fit is drawn as records of a header and a value", ["| a | b | c |\n|---|---|---|\n| alpha | bc | d |", 15], "a  alpha|b  bc|c  d"],
      ["the header of a narrow table alone shows as rows", ["| a | b | c |\n|---|---|---|", 15], "a|b|c"],
      ["a narrow table's header does not join the text before it", ["text\n| a | b | c |\n|---|---|---|\n| alpha | bc | d |\ntext", 15], "text|a  alpha|b  bc|c  d|text"],
      ["a table the float can fit keeps its borders", ["| a | b |\n|---|---|\n| x | y |", 15], "┌────┬────┐|│ a  │ b  │|├────┼────┤|│ x  │ y  │|└────┴────┘"]
    ]) do |input|
      float(input)
    end

    t.finish
  end
end

DomainReadingRecordsTest.main if __FILE__ == $0
