require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The footnotes of the reading view (markdown-reading, requirement "The
# reading view draws footnotes as superscripts and collects the notes"):
# a reference is a superscript number by the order of the first use of its
# name, and the notes collect at the end of the page under a rule.
module DomainReadingFootnotesTest
  D = Carat::Domain

  # The document of a text in an icon set on a page with no margin whose
  # measure is cells, or on a float. A typed helper: a table value is
  # untyped, and an untyped argument widens the library method it reaches
  # for every test (docs/spinel-notes.md).
  #: (String, String, Integer, bool) -> Carat::Domain::DocsText
  def self.page(text, set, cells, reading)
    surface = reading ? D::DocsSurface.new(page: true, band: true, measure: cells, margin: 0, figure: cells) : D::DocsSurface.float(cells)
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

  # The rows and spans of a text on the reading page, 40 cells wide,
  # joined with " / ".
  #: (String, String) -> String
  def self.drawn(text, set)
    doc = page(text, set, 40, true)
    "#{doc.texts.join("|")} / #{span_names(doc)}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_footnotes")
    rule = " " * 17 + "──────"

    # markdown-reading, scenario "A footnote reference is a superscript":
    # numbered by the order of the first use of each name.
    minor = "@markup.heading.minor"
    t.assert_equal("One¹ and two² and one again¹. / 0:3+1 #{minor} 0:12+1 #{minor} 0:27+1 #{minor}", drawn("One[^b] and two[^a] and one again[^b].", "unicode"), "a footnote reference is a superscript number in @markup.heading.minor, numbered by the order of the first use of its name")
    ten = +""
    i = 0
    while i < 9
      ten << "0:#{i}+1 #{minor} "
      i += 1
    end
    ten << "0:9+2 #{minor}"
    t.assert_equal("¹²³⁴⁵⁶⁷⁸⁹¹⁰ / #{ten}", drawn("[^a][^b][^c][^d][^e][^f][^g][^h][^i][^j]", "unicode"), "the tenth name is the digits one and zero")

    # markdown-reading, scenario "The notes collect under a rule": they are
    # not drawn where they stand.
    notes = drawn("One[^b] and two[^a].\n\n[^a]: Second.\n[^b]: First.\n\nTail.", "unicode")
    t.assert_equal("One¹ and two².||Tail.||#{rule}|¹ First.|² Second. / 0:3+1 #{minor} 0:12+1 #{minor} 4:17+6 @markup.mark 5:0+8 #{minor} 6:0+9 #{minor}", notes, "the notes collect at the end under a blank row and a rule, each as its number and text in @markup.heading.minor")

    # markdown-reading, scenario "A reference with no note".
    t.assert_equal("x¹ / 0:1+1 #{minor}", drawn("x[^z]", "unicode"), "a reference with no note is drawn as a superscript and no note row follows")
    t.assert_equal("a||#{rule}|¹ Orphan. / 2:17+6 @markup.mark 3:0+9 #{minor}", drawn("a\n\n[^q]: Orphan.", "unicode"), "a note no reference names follows the others")

    # A long note hangs under its text.
    long = page("a[^a]\n\n[^a]: one two three four five six seven", "unicode", 20, true).texts
    t.assert_equal(["a¹", "", " " * 7 + "──────", "¹ one two three", "  four five six", "  seven"], long, "a long note wraps at the measure and hangs under its text")

    # A table cell shares the numbering of its page.
    t.assert_equal("x¹||a|──|c¹", page("x[^t]\n\n| a |\n|---|\n| c[^t] |", "unicode", 40, true).texts.join("|"), "a table cell's reference is numbered with the page's")

    # markdown-reading, scenario "The ascii set draws plain characters".
    ascii = drawn("a[^n]\n\n[^n]: Note.", "ascii")
    t.assert_equal(["a^1||#{" " * 17}------|^1 Note.", true], [ascii.split(" / ")[0].to_s, ascii.bytesize == ascii.length], "under ascii a reference is ^ and its number and the page holds no character above code point 127")

    # A float keeps a reference as the text it was.
    float = page("a[^1]\n\n[^1]: note", "unicode", 40, false)
    t.assert_equal(["a[^1]", "", "[^1]: note"], float.texts, "a documentation float draws a footnote reference and its note as text")

    t.finish
  end
end

DomainReadingFootnotesTest.main if __FILE__ == $0
