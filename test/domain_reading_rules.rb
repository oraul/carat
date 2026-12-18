require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The thematic break and the image of the reading view (markdown-reading,
# requirements "The reading view draws a thematic break as a centred rule"
# and "The reading view draws an image as the word image and its alt
# text"): a centred 6-cell rule with a blank row on each side, and the
# word image before the alt text.
module DomainReadingRulesTest
  D = Carat::Domain

  # The document of a text in an icon set on a surface. A typed helper: a
  # table value is untyped, and an untyped argument widens the library
  # method it reaches for every test (docs/spinel-notes.md).
  #: (String, String, Carat::Domain::DocsSurface) -> Carat::Domain::DocsText
  def self.page(text, set, surface)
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

  # The rows and spans of a text on the reading page of an 80-column
  # window, joined with " / ".
  #: (String, String) -> String
  def self.drawn(text, set)
    doc = page(text, set, D::DocsSurface.reading(80, true))
    "#{doc.texts.join("|")} / #{span_names(doc)}"
  end

  # The same on a page with no margin whose measure is 40 cells.
  #: (String) -> String
  def self.flat(text)
    doc = page(text, "unicode", D::DocsSurface.new(page: true, band: true, measure: 40, margin: 0, figure: 40))
    "#{doc.texts.join("|")} / #{span_names(doc)}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_rules")

    # markdown-reading, scenario "A thematic break is a centred rule": the
    # rule stands in columns 37 to 42 of an 80-column window, the middle of
    # the window being 40.
    lead = " " * 37
    t.assert_equal("    Para||#{lead}──────||    next / 2:37+6 @markup.mark", drawn("Para\n\n---\n\nnext", "unicode"), "a thematic break is a centred rule of 6 cells in @markup.mark with a blank row on each side")
    t.assert_equal("    a||#{lead}──────||    b / 2:37+6 @markup.mark", drawn("a\n***\nb", "unicode"), "a rule with no blank line around it in the source still has one on each side")
    t.assert_equal("#{lead}------ / 0:37+6 @markup.mark", drawn("___", "ascii"), "a rule under ascii is six hyphens")
    t.assert_equal(["    a", "", lead + "──────"], page("a\n\n- - -", "unicode", D::DocsSurface.reading(80, true)).texts, "a spaced rule is a rule, not a list")

    # hover-docs: a float keeps its 20-cell rule.
    float = page("a\n\n---\n\nb", "unicode", D::DocsSurface.float(40))
    t.assert_equal(["a", "", "─" * 20, "", "b"], float.texts, "a documentation float keeps its rule as it was")
    t.assert_equal("", span_names(float), "with no span")

    # markdown-reading, scenario "An image shows its alt text".
    t.assert_equal("image  The graph / 0:0+5 @markup.mark 0:7+9 @markup.quote", flat("![The graph](g.png)"), "an image is the word image in @markup.mark and its alt text in @markup.quote, its path never shown")
    t.assert_equal("see image  a now / 0:4+5 @markup.mark 0:11+1 @markup.quote", flat("see ![a](b.png) now"), "an image inside a sentence keeps the words around it")
    t.assert_equal("image / 0:0+5 @markup.mark", flat("![](b.png)"), "an image with no alt text is the word image alone")
    t.assert_equal("a link / 0:0+1 @markup.link.label", flat("[a](u) link"), "a link keeps its own group beside images")
    float_image = page("![The graph](g.png)", "unicode", D::DocsSurface.float(40))
    t.assert_equal(["The graph", "0:0+9 @markup.link.label"], [float_image.texts.join("|"), span_names(float_image)], "a documentation float keeps an image as its text in the link group")

    t.finish
  end
end

DomainReadingRulesTest.main if __FILE__ == $0
