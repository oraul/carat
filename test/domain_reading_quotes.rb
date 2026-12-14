require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The quotes and callouts of the reading view (markdown-reading,
# requirements "The reading view draws quotes in dim with no bar" and "The
# reading view names a callout by its kind"): dim italic, 3 cells in per
# depth, no bar, and a kind word for a callout.
module DomainReadingQuotesTest
  D = Carat::Domain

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

  # The rows and the spans of a document at 40 cells, joined with " / ".
  #: (untyped) -> String # a table value is mixed
  def self.drawn(text)
    doc = page(text, "unicode", 40, true)
    "#{doc.texts.join("|")} / #{span_names(doc)}"
  end

  # The rows of a document in an icon set at width cells, joined with "|".
  #: (untyped, String, Integer) -> String # a table value is mixed
  def self.rows(text, set, width)
    page(text, set, width, true).texts.join("|")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_quotes")

    # Rows are [label, document, rows and spans].
    t.table([
      # markdown-reading, scenario "A quote has no bar".
      ["A quote has no bar: it starts 3 cells in, dim italic", "> a", "   a / 0:3+1 @markup.quote"],
      ["a quote inside a quote starts 3 cells further in", "> a\n> > b", "   a|      b / 0:3+1 @markup.quote 1:6+1 @markup.quote"],
      ["a quote at four depths starts 12 cells in", ">>>> x", "            x / 0:12+1 @markup.quote"],
      ["a quote's inline marks are drawn over its tone", "> **a** b", "   a b / 0:3+3 @markup.quote 0:3+1 @markup.strong"],
      ["a bare quote marker parts a quote's paragraphs by a blank row", "> a\n>\n> b", "   a||   b / 0:3+1 @markup.quote 2:3+1 @markup.quote"],
      ["a list inside a quote keeps its mark and starts inside the quote", "> - a", "   •  a / 0:3+4 @markup.quote 0:3+1 @markup.mark"],
      # markdown-reading, scenario "A callout names its kind".
      ["A callout names its kind: the tag goes, the word is dim, the text follows", "> [!NOTE]\n> Keep this.", "   Note Keep this. / 0:3+4 @markup.heading.minor"],
      ["a warning adds a triangle in the warning tone before its word", "> [!WARNING]\n> Take care.", "   ▲ Warning Take care. / 0:3+1 DiagnosticWarn 0:5+7 @markup.heading.minor"],
      ["a caution adds one too", "> [!CAUTION] Mind it", "   ▲ Caution Mind it / 0:3+1 DiagnosticWarn 0:5+7 @markup.heading.minor"],
      ["a tip, an important, and a lower-case tag take their words", "> [!TIP]\n\n> [!important] x\n\n> [!Note]", "   Tip||   Important x||   Note / 0:3+3 @markup.heading.minor 2:3+9 @markup.heading.minor 4:3+4 @markup.heading.minor"],
      # markdown-reading, scenario "An unknown callout tag stays text".
      ["An unknown callout tag stays text", "> [!OTHER] text", "   [!OTHER] text / 0:3+13 @markup.quote"],
      ["a tag after more text is text", "> see [!NOTE] x", "   see [!NOTE] x / 0:3+13 @markup.quote"],
      ["a tag outside a quote is text", "[!NOTE] x", "[!NOTE] x / "]
    ]) do |text|
      drawn(text)
    end

    # markdown-reading, scenario "A wrapped quote hangs at its text column".
    t.table([
      ["A wrapped quote hangs at its text column", "> " + "word " * 12, "   word word word word word|   word word word word word|   word word"],
      ["a wrapped nested quote hangs at its own column", ">> " + "word " * 12, "      word word word word|      word word word word|      word word word word"]
    ]) do |text|
      rows(text, "unicode", 30)
    end

    # markdown-reading, requirement "The reading view flows paragraphs and
    # quotes to the measure": the scenarios of a quote, as the reading
    # surface draws them at 60 columns.
    t.table([
      ["A two-line quote at 60 columns reads as one row indented 3 cells", "> A quote written\n> on two lines.", "   A quote written on two lines."],
      ["Two indented code lines in a quote keep their rows inside the quote's indent", ">     x = 1\n>     y = 2", "       x = 1|       y = 2"],
      ["A quote line mixing spaces and markers reads b indented 6 cells", " >  >  b", "      b"],
      ["the same line joins the quote row before it", "> > a\n >  >  b", "      a b"],
      ["quote lines of another depth stay apart, a text line after them a block of its own", "> a\n> > b\nc", "   a|      b||c"]
    ]) do |text|
      rows(text, "unicode", 60)
    end
    # markdown-reading, scenario "A flowed quote wider than the measure".
    flowed = rows("> The reading view flows the lines of a block quote\n> into one text, and wraps it at the measure of the\n> window, its indent starting every row.", "unicode", 60).split("|")
    t.assert_equal([3, true, true], [flowed.length, flowed.all? { |row| row.start_with?("   ") && !row.start_with?("    ") }, flowed.all? { |row| row.length <= 60 }], "A flowed quote wider than the measure starts every row at the quote's text column, none wider than 60 columns: #{flowed.join("|")}")

    # No bar at any depth, under either icon set.
    plain = page("> a\n> > b\n> > > c", "unicode", 40, true).texts.join("\n") + page("> a\n> > b\n> > > c", "ascii", 40, true).texts.join("\n")
    t.assert_equal([false, false], [plain.include?("│"), plain.include?("|")], "A quote has no bar: no row of the unicode or the ascii set holds one")
    t.assert_equal("   ! Warning x", rows("> [!WARNING] x", "ascii", 40), "a warning's triangle is ! under ascii")
    t.assert_equal(true, rows("> [!CAUTION] x\n\n> a", "ascii", 40).bytesize == rows("> [!CAUTION] x\n\n> a", "ascii", 40).length, "The ascii set draws plain characters in a callout and a quote")

    # The documentation floats keep their bars and read a callout tag as
    # text (hover-docs, "The documentation float shows markdown as rows").
    float = page("> a\n>> b\n\n> [!NOTE] x", "unicode", 40, false).texts.join("|")
    t.assert_equal("│ a|│ │ b||│ [!NOTE] x", float, "a documentation float keeps a bar per level and reads a callout tag as text")

    t.finish
  end
end

DomainReadingQuotesTest.main if __FILE__ == $0
