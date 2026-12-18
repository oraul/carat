require_relative "../carat/domain/markdown_text"
require_relative "../carat/domain/themes"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The blocks of the reading view (markdown-reading, requirements "The
# reading view draws headings in their style", "The reading view draws
# quotes in dim with no bar", "The reading view names a callout by its
# kind", and "The reading view keeps one rhythm of blank rows"): later
# headings in bold, a callout in full strength, and one rhythm of blank
# rows between blocks.
module DomainReadingBlocksTest
  D = Carat::Domain
  H = Carat::Domain::Highlight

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
    doc = page(text, 40)
    "#{doc.texts.join("|")} / #{span_names(doc)}"
  end

  # The rows of a document at 40 cells, joined with "|".
  #: (untyped) -> String # a table value is mixed
  def self.rows(text)
    page(text, 40).texts.join("|")
  end

  # One letter a row of a document at 40 cells: "." for a blank row, "x"
  # for any other, so the rhythm shows whatever the rows hold.
  #: (untyped) -> String # a table value is mixed
  def self.pattern(text)
    page(text, 40).texts.map { |row| row.strip.empty? ? "." : "x" }.join
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_blocks")

    # color-themes, scenario "The markup groups' looks" and markdown-reading,
    # scenario "A later heading is bold": on every palette the heading and
    # the title are the text color and bold at every depth, the minor
    # heading dim and regular.
    D::Themes::NAMES.each do |name|
      tones = D::Themes.find(name, "theme", "")
      text = tones.fg(H::NORMAL)
      dim = tones.fg(H::MESSAGE_DIM)
      bold = D::Theme::BOLD
      t.assert_equal([text, bold, bold, text, bold, bold, dim, 0, 0], [tones.fg(H::MARKUP_HEADING), tones.attr(H::MARKUP_HEADING), tones.attr16(H::MARKUP_HEADING), tones.fg(H::MARKUP_TITLE), tones.attr(H::MARKUP_TITLE), tones.attr16(H::MARKUP_TITLE), tones.fg(H::MARKUP_MINOR), tones.attr(H::MARKUP_MINOR), tones.attr16(H::MARKUP_MINOR)], "#{name}: A later heading is bold: the heading and the title are the text color and bold at 24 bits and at 16 colors, the minor heading dim and regular")
    end
    t.assert_equal("T|||a|||b||c||d / 0:0+1 @markup.heading.title 3:0+1 @markup.heading 6:0+1 @markup.heading 8:0+1 @markup.heading 10:0+1 @markup.heading.minor", drawn("# T\n\n# a\n\n## b\n\n### c\n\n#### d"), "A later heading is bold: levels one to three share one group, the title and the minor headings their own, no group for a level")

    # markdown-reading, scenario "A callout is drawn in full strength".
    t.table([
      ["A callout is drawn in full strength: no quote tone on its rows, a second paragraph and a plain quote after it told apart", "> [!WARNING]\n> Take care.\n>\n> More text.\n\n> plain", "   ▲ Warning Take care.||   More text.||   plain / 0:3+1 DiagnosticWarn 0:5+7 @markup.heading.minor 4:3+5 @markup.quote"],
      ["a note's list item takes no quote tone either", "> [!NOTE]\n> - a", "   Note||   •  a / 0:3+4 @markup.heading.minor 2:3+1 @markup.mark"],
      ["a plain quote stays dim italic", "> a\n> > b", "   a|      b / 0:3+1 @markup.quote 1:6+1 @markup.quote"],
      ["a plain quote after a callout and a bare text line stays dim italic", "> [!TIP] t\ntext\n> q", "   Tip t||text||   q / 0:3+3 @markup.heading.minor 4:3+1 @markup.quote"]
    ]) do |text|
      drawn(text)
    end

    # markdown-reading, scenario "A block that follows another has one
    # blank row before it": every block directly after another, none of
    # the lines of one block parted.
    t.table([
      ["A block that follows another has one blank row before it: a paragraph, a list, a callout, a paragraph, a quote, and a paragraph", "a\n- b\n- c\n> [!NOTE]\n> n\nz\n> q\nw", "a||•  b|•  c||   Note n||z||   q||w"],
      ["the items of a list stay adjacent, nested or not", "- a\n  - b\n- c", "•  a|   ◦  b|•  c"],
      ["the lines of a quote at two depths stay adjacent", "> a\n> > b", "   a|      b"],
      ["a hard break keeps its rows adjacent", "a  \nb", "a|b"],
      ["a source blank line is still one blank row", "- a\n\n- b", "•  a||•  b"]
    ]) do |text|
      rows(text)
    end

    # markdown-reading, scenario "A band and a table are parted from the
    # text around them": the bands are drawn at 40 cells and told by
    # the rows that hold text.
    t.table([
      ["A band and a table are parted from the text around them: one blank row before and after a band, none inside it", "a\n```\nb\n```\nc", "x..x..x"],
      ["a band after a level-three heading has its blank row", "text\n### h\n```\nx\n```", "x.x..x."],
      ["a band at the start of the text has no blank row before it", "```\nx\n```\nc", ".x..x"]
    ]) do |text|
      pattern(text)
    end

    # markdown-reading, scenario "Nothing follows a level three heading".
    t.table([
      ["Nothing follows a level three heading: a paragraph after it and a blank line", "### h\n\ntext", "h|text"],
      ["a paragraph right after it", "### h\ntext", "h|text"],
      ["a list after it and a blank line", "### h\n\n- a", "h|•  a"],
      ["a level-four heading keeps one blank row below it", "#### h\ntext", "h||text"],
      ["a level-two heading keeps one blank row below it", "## h\ntext", "h||text"]
    ]) do |text|
      rows(text)
    end

    # markdown-reading, scenario "A blank run reads as two rows at most".
    t.assert_equal("x..x...x", pattern("a\n\n\n\n```\nb\n```\n\n\n\n## B"), "A blank run reads as two rows at most: one between a paragraph and a band, two between the band and a level-two heading")

    t.finish
  end
end

DomainReadingBlocksTest.main if __FILE__ == $0
