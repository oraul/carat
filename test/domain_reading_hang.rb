require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The hang of a wrapped row (markdown-reading, requirement "The reading
# view flows paragraphs and quotes to the measure"): the cells a
# continuation row starts with come from the kind of row parse read, never
# from how its text looks, and DocsText#append_to_last joins a flowing
# line to its row.
module DomainReadingHangTest
  D = Carat::Domain

  # The rows of a text in an icon set at width cells, as a documentation
  # float draws them, joined with "/". A typed helper: a table value is
  # untyped, and an untyped argument widens the library method it reaches
  # for every test (docs/spinel-notes.md).
  #: (untyped, untyped, Integer) -> String # a table value is mixed
  def self.float(text, set, width)
    cells = width.to_i
    surface = D::DocsSurface.float(cells)
    raw = D::MarkdownText::RAW_LIMIT
    limit = D::MarkdownText::ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, set.to_s, raw, limit, surface), set.to_s, limit, surface).texts.join("/")
  end

  # The same on the reading surface, a page with no margin, at width
  # cells.
  #: (untyped, untyped, Integer) -> String # a table value is mixed
  def self.reading(text, set, width)
    cells = width.to_i
    surface = D::DocsSurface.new(page: true, band: true, measure: cells, margin: 0, figure: cells)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, set.to_s, raw, limit, surface), set.to_s, limit, surface).texts.join("/")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_hang")
    words = "word " * 12
    eight = "word " * 8

    # Rows are [label, [text, set], rows joined with "/"], at 20 cells.
    t.table([
      # The text of a plain row that looks like a prefix is text: no bar
      # or bullet hangs under it.
      ["a plain row starting with a pipe and a space gets no bar under the ascii set", ["| " + words, "ascii"], "| word word word/word word word word/word word word word/word"],
      ["a plain row starting with a bar glyph gets no bar", ["│ " + words, "unicode"], "│ word word word/word word word word/word word word word/word"],
      ["a plain row starting with a bullet glyph gets no indent", ["• " + words, "unicode"], "• word word word/word word word word/word word word word/word"],
      # The prefix a row was read with hangs.
      ["a bullet hangs as two spaces under its text", ["- " + eight, "unicode"], "• word word word/  word word word/  word word"],
      ["a bullet under the ascii set hangs as two spaces too", ["- " + eight, "ascii"], "* word word word/  word word word/  word word"],
      ["a quote repeats its bars", ["> " + words, "unicode"], "│ word word word/│ word word word/│ word word word/│ word word word"],
      ["a quote under the ascii set repeats its bars", ["> " + words, "ascii"], "| word word word/| word word word/| word word word/| word word word"],
      ["a bullet in a quote repeats the bar and hangs under its text", ["> - " + eight, "unicode"], "│ • word word word/│   word word word/│   word word"],
      ["a nested bullet keeps its indent", ["- a\n  - " + eight, "unicode"], "• a/  • word word word/    word word word/    word word"],
      ["fenced code starts every piece at its own column", ["```\n" + "x" * 30 + "\n```", "unicode"], "x" * 20 + "/" + "x" * 10]
    ]) do |input|
      float(input[0], input[1], 20)
    end

    # The reading surface keeps its hangs: a numbered item under its text,
    # a quote at its text column, a bullet under its text.
    t.table([
      ["a numbered item hangs under its text", ["1. " + eight, "unicode"], "1. word word word/   word word word/   word word"],
      ["a quote hangs at its text column", ["> " + eight, "unicode"], "   word word word/   word word word/   word word"],
      ["a task item hangs under its text", ["- [ ] " + eight, "unicode"], "○  word word word/   word word word/   word word"],
      ["a plain row starting with a pipe and a space has no hang on the reading surface", ["| " + words, "ascii"], "| word word word/word word word word/word word word word/word"]
    ]) do |input|
      reading(input[0], input[1], 20)
    end

    # DocsText#append_to_last joins a flowing line to the last row.
    doc = D::DocsText.new
    doc.add_row(+"a", "", 0)
    doc.append_to_last(" b")
    doc.append_to_last(" c")
    t.assert_equal(["a b c", 1], [doc.line(0), doc.count], "append_to_last grows the last row")

    # A paragraph of 5,000 short lines flows into one row, joined by
    # single spaces, as quickly as one of two lines.
    flowed = D::MarkdownText.parse("ab\n" * 5000, "unicode", D::MarkdownText::READING_RAW_LIMIT, D::MarkdownText::READING_ROW_LIMIT, D::DocsSurface.float(40))
    t.assert_equal([1, 14_999, "ab ab ab", "ab ab ab"], [flowed.count, flowed.line(0).length, flowed.line(0)[0, 8], flowed.line(0)[14_991, 8]], "5,000 lines of one paragraph are one row of 14,999 characters")
    quoted = D::MarkdownText.parse("> a\n> b\n> c", "unicode", D::MarkdownText::RAW_LIMIT, D::MarkdownText::ROW_LIMIT, D::DocsSurface.float(40))
    t.assert_equal(["│ a b c", 1], [quoted.line(0), quoted.count], "a flowing quote keeps its bar and joins its lines")

    t.finish
  end
end

DomainReadingHangTest.main if __FILE__ == $0
