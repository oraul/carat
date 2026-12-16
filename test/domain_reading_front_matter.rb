require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The front matter of the reading view (markdown-reading, requirement "The
# reading view draws front matter as one dim row"): one dim row with the
# count of its lines, its title standing in for a missing level-one
# heading, and an unclosed block read as text.
module DomainReadingFrontMatterTest
  D = Carat::Domain
  MINOR = "@markup.heading.minor"
  TITLE = "@markup.heading.title"

  # The document of a text in an icon set on a page with no margin whose
  # measure is 40 cells, or on a float. A typed helper: a table value is
  # untyped, and an untyped argument widens the library method it reaches
  # for every test (docs/spinel-notes.md).
  #: (String, String, bool) -> Carat::Domain::DocsText
  def self.page(text, set, reading)
    surface = reading ? D::DocsSurface.new(page: true, band: true, measure: 40, margin: 0, figure: 40) : D::DocsSurface.float(40)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text, set, raw, limit, surface), set, limit, surface)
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

  # The rows and spans of a text on the reading page, joined with " / ".
  #: (String, String) -> String
  def self.drawn(text, set)
    doc = page(text, set, true)
    "#{doc.texts.join("|")} / #{span_names(doc)}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_front_matter")

    # markdown-reading, scenario "Front matter is one dim row".
    row = "⋯ front matter · 2 lines"
    t.assert_equal("#{row}||Guide||Body. / 0:0+24 #{MINOR} 2:0+5 #{TITLE}", drawn("---\ntitle: Guide\ntags: a\n---\nBody.", "unicode"), "front matter is one row of its count in @markup.heading.minor, its source lines not drawn")

    # markdown-reading, scenario "A title stands in for a missing heading".
    t.assert_equal("#{row}||Real||text / 0:0+24 #{MINOR} 2:0+4 #{TITLE}", drawn("---\ntitle: Guide\ntags: a\n---\n# Real\ntext", "unicode"), "the title row is not drawn when the file holds a level-one heading, which is the title")
    t.assert_equal("#{row}||Body. / 0:0+24 #{MINOR}", drawn("---\nname: x\ntags: a\n---\nBody.", "unicode"), "front matter with no title key adds no title row")
    fenced = page("---\ntitle: T\n---\n```\n# not a heading\n```\nx", "unicode", true).texts
    t.assert_equal(["⋯ front matter · 1 line", "", "T"], [fenced[0].to_s, fenced[1].to_s, fenced[2].to_s], "a level-one marker inside a fence is no heading, so the title stands in")
    t.assert_equal("⋯ front matter · 0 lines||Body. / 0:0+24 #{MINOR}", drawn("---\n---\nBody.", "unicode"), "an empty front matter counts no lines")

    # The title's quotes are dropped, the closing line may be three dots.
    t.assert_equal("⋯ front matter · 1 line||Guide: A||x / 0:0+23 #{MINOR} 2:0+8 #{TITLE}", drawn("---  \ntitle: \"Guide: A\"\n...\nx", "unicode"), "a quoted title loses its quotes and three dots close the block")
    t.assert_equal("⋯ front matter · 1 line||It's||x / 0:0+23 #{MINOR} 2:0+4 #{TITLE}", drawn("---\ntitle: 'It's'\n---\nx", "unicode"), "single quotes are dropped from both ends")

    # markdown-reading, scenario "The ascii set draws plain characters".
    ascii = drawn("---\ntitle: Guide\n---\nBody.", "ascii")
    t.assert_equal(["... front matter - 1 line||Guide||Body. / 0:0+25 #{MINOR} 2:0+5 #{TITLE}", true], [ascii, ascii.bytesize == ascii.length], "under ascii the row reads three dots and a hyphen and holds no character above code point 127")

    # markdown-reading, scenario "Unclosed front matter reads as text".
    rule = " " * 17 + "──────"
    t.assert_equal("#{rule}||title: x Body. / 0:17+6 @markup.mark", drawn("---\ntitle: x\nBody.", "unicode"), "an unclosed front matter is a thematic break and text")
    t.assert_equal(false, drawn("text\n---\na: 1\n---\nBody.", "unicode").include?("front matter"), "a block that does not start on line 1 is no front matter")

    # A float keeps the lines as they were.
    t.assert_equal(false, page("---\ntitle: x\n---\nBody.", "unicode", false).texts.join("|").include?("front matter"), "a documentation float draws no front matter row")

    t.finish
  end
end

DomainReadingFrontMatterTest.main if __FILE__ == $0
