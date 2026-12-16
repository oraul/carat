require_relative "../carat/doubles/editor_harness"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The diagram placeholder of the reading view (markdown-reading,
# requirement "The reading view shows a mermaid fence as a labelled
# band"): a mermaid fence is a code band labelled diagram, not drawn, its
# source never highlighted. The last rows run the whole editor with a
# plugin that tokenizes mermaid, to show no token reaches the band.
module DomainReadingDiagramTest
  D = Carat::Domain
  H = D::Highlight
  RAISE = "@markup.raise"
  LABEL = "@markup.raise.label"

  # A plugin that tokenizes the filetypes mermaid and toy, one token of
  # the comment group over the first cell of every line.
  class Toy < Carat::PluginApi::Plugin
    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(name: "toy", version: "1.0.0", api_version: "2.0", actions: {}, commands: {}, bindings: [], events: [], options: [], option_types: {}, filetypes: ["mermaid", "toy"])
    end

    # Gives the first cell the comment group.
    #: (String, String, Integer, Array[Integer]) -> Integer
    def tokenize(filetype, text, state, tokens)
      tokens << 0
      tokens << 1
      tokens << D::Highlight::COMMENT
      0
    end
  end

  # The document of a text in an icon set on a page with no margin whose
  # measure is 40 cells, its band drawn or not; lit says which fenced
  # block a highlighter tokenized (0 for none). A typed helper: a table
  # value is untyped, and an untyped argument widens the library method
  # it reaches for every test (docs/spinel-notes.md).
  #: (String, String, bool, Integer) -> Carat::Domain::DocsText
  def self.page(text, set, band, lit)
    surface = D::DocsSurface.new(page: true, band: band, measure: 40, margin: 0, figure: 40)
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
      out << "#{quads[i]}:#{quads[i + 1]}+#{quads[i + 2]} #{D::Highlight.name_of(quads[i + 3])}"
      i += 4
    end
    out.join(" ")
  end

  # The row of a band 42 cells wide holding code at its left edge, ending
  # with label, 2 cells before the band's edge, when there is one.
  #: (String, String) -> String
  def self.band_row(code, label)
    return code + " " * (42 - code.length) if label.empty?
    code + " " * (40 - code.length - label.length) + label + "  "
  end

  # The rows of a band 42 cells wide: a fill row, the rows, a fill row.
  #: (Array[String]) -> Array[String]
  def self.padded(rows)
    [band_row("", "")] + rows + [band_row("", "")]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_diagram")
    mermaid = "```mermaid\nflowchart LR\n  a --> b\n```"

    # markdown-reading, scenario "A mermaid fence is a labelled band": the
    # label stands where the fence's name would, and the source is as
    # written.
    doc = page(mermaid, "unicode", true, 0)
    t.assert_equal(padded([band_row("flowchart LR", "diagram · not drawn"), band_row("  a --> b", "")]), doc.texts, "a mermaid fence is a code band labelled diagram, not drawn, its source as written")
    t.assert_equal("0:0+42 #{RAISE} 1:0+42 #{RAISE} 1:21+19 #{LABEL} 2:0+42 #{RAISE} 3:0+42 #{RAISE}", span_names(doc), "the label is in @markup.raise.label at the band's top right")
    t.assert_equal(padded([band_row("flowchart LR", "diagram - not drawn"), band_row("  a --> b", "")]), page(mermaid, "ascii", true, 0).texts, "under ascii the label is diagram - not drawn")
    t.assert_equal(padded([band_row("flowchart LR", "diagram · not drawn"), band_row("  a --> b", "")]), page(mermaid, "unicode", true, 1).texts, "a mermaid block is labelled whether or not a highlighter reached it")
    t.assert_equal(padded([band_row("flowchart LR", "diagram · not drawn")]), page("```mermaid\nflowchart LR\n```", "unicode", true, 0).texts, "a mermaid fence of one line is labelled on its only row")

    # markdown-reading, scenario "Mermaid text in another fence stays code".
    t.assert_equal(padded([band_row("flowchart LR", "text")]), page("```text\nflowchart LR\n```", "unicode", true, 0).texts, "mermaid text in a fence of another language is a plain block labelled with its own name")
    t.assert_equal(padded([band_row("flowchart LR", "code")]), page("```\nflowchart LR\n```", "unicode", true, 0).texts, "and in a fence with no name, code")

    # Without the band the fence stays an indented block.
    t.assert_equal(["  flowchart LR", "    a --> b"], page(mermaid, "unicode", false, 0).texts, "without the band a mermaid fence keeps its two-cell indent and no label")

    # The whole editor: no token of a plugin that tokenizes mermaid reaches
    # the band, and a block of the plugin's other type keeps its token.
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", "```mermaid\nflowchart LR\n```\n\n```toy\nx\n```\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Toy.new])
    h.open("notes.md")
    h.type("<Space>dr")
    drawn = h.buffer.style_at(1, h.buffer.line(1)).tokens
    t.assert_equal([2, 76, H::MARKUP_RAISE, 57, 19, H::MARKUP_BAND_LABEL], drawn, "a mermaid source is never highlighted, even by a plugin that tokenizes mermaid")
    other = h.buffer.style_at(5, h.buffer.line(5)).tokens
    t.assert_equal([2, 76, H::MARKUP_RAISE, 4, 1, H::COMMENT + H::BAND_LAYER], other, "a block the same plugin tokenizes keeps its token over the band and has no label")

    t.finish
  end
end

DomainReadingDiagramTest.main if __FILE__ == $0
