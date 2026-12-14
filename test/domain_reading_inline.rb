require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The inline marks of the reading view (markdown-reading, requirement
# "The reading view keeps code spans literal and draws inline marks in
# their tones"): a code span on the raise with its bytes kept, links
# underlined, strong bold, and struck text dim.
module DomainReadingInlineTest
  D = Carat::Domain

  # The document of a text at 40 cells on a surface, reading (a page
  # with no margin) or a float. A typed helper: a table value is
  # untyped, and an untyped argument widens the library method it reaches
  # for every test (docs/spinel-notes.md).
  #: (untyped, bool) -> Carat::Domain::DocsText # a table value is mixed
  def self.page(text, reading)
    surface = reading ? D::DocsSurface.new(page: true, band: true, measure: 40, margin: 0, figure: 40) : D::DocsSurface.float(40)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, "unicode", raw, limit, surface), "unicode", limit, surface)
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

  # The rows and the spans of a document, joined with " / ", on the
  # reading surface.
  #: (untyped) -> String # a table value is mixed
  def self.drawn(text)
    doc = page(text, true)
    "#{doc.texts.join("|")} / #{span_names(doc)}"
  end

  # The same on a documentation float.
  #: (untyped) -> String # a table value is mixed
  def self.floated(text)
    doc = page(text, false)
    "#{doc.texts.join("|")} / #{span_names(doc)}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_inline")

    # Rows are [label, document, rows and spans].
    t.table([
      # markdown-reading, scenario "A code span keeps its markers".
      ["A code span keeps its markers: ** and _ stay as written, on the raise", "`**kwargs` and `a_b_c`", "**kwargs and a_b_c / 0:0+8 @markup.raise 0:13+5 @markup.raise"],
      ["a backslash inside a code span is a byte of it", "`a\\*b`", "a\\*b / 0:0+4 @markup.raise"],
      ["a bracket inside a code span opens no link", "`[x](y)`", "[x](y) / 0:0+6 @markup.raise"],
      ["emphasis inside a code span is no run", "`a *b* c`", "a *b* c / 0:0+7 @markup.raise"],
      ["a tilde pair inside a code span is text", "`~~x~~`", "~~x~~ / 0:0+5 @markup.raise"],
      ["a code span inside strong keeps both spans", "**`x`**", "x / 0:0+1 @markup.raise 0:0+1 @markup.strong"],
      ["a code span after emphasis markers still closes", "*a* `b_c_` d", "a b_c_ d / 0:0+1 @markup.italic 0:2+4 @markup.raise"],
      ["a code span with a non-ASCII byte keeps its columns", "`\u{E9}*` x", "\u{E9}* x / 0:0+2 @markup.raise"],
      ["a code span left open has no span", "`abc", "abc / "],
      # markdown-reading, scenario "Inline marks in their tones".
      ["Inline marks in their tones: a link, strong, italic, and struck text", "[a](u) **b** *c* ~~d~~", "a b c d / 0:0+1 @markup.link.label 0:2+1 @markup.strong 0:4+1 @markup.italic 0:6+1 @markup.strikethrough"],
      ["a link's target never shows inline", "See [each](#each) now.", "See each now. / 0:4+4 @markup.link.label"],
      ["struck text drops its tildes", "~~gone~~ stays", "gone stays / 0:0+4 @markup.strikethrough"],
      ["a tilde pair between spaces is text", "a ~~ b", "a ~~ b / "],
      ["a struck run left open has no span, its tildes dropped as a strong run's markers are", "~~open", "open / "],
      ["one tilde is text", "a ~b~ c", "a ~b~ c / "],
      ["strong and italic keep their marks", "**s** and _i_", "s and i / 0:0+1 @markup.strong 0:6+1 @markup.italic"]
    ]) do |text|
      drawn(text)
    end

    # The documentation floats keep their groups and their text, but for
    # the code span's bytes (hover-docs, "Markup in its groups").
    t.table([
      ["a float's code span keeps its markers and its @markup.raw group", "`**kwargs`", "**kwargs / 0:0+8 @markup.raw"],
      ["a float draws a tilde pair as text", "~~x~~", "~~x~~ / "],
      ["a float's strong and italic are as they were", "**a** *b*", "a b / 0:0+1 @markup.strong 0:2+1 @markup.italic"]
    ]) do |text|
      floated(text)
    end

    t.finish
  end
end

DomainReadingInlineTest.main if __FILE__ == $0
