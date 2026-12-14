require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The fill rows of a code band (markdown-reading, requirement "The reading
# view has a fill row above and below a band"): one row of the band above
# its first code row and one below its last, in @markup.raise over the
# band's columns, every cell a space, with no label and no mark, only where
# a band is drawn, the blank page rows around the band staying.
module DomainReadingBandPadsTest
  D = Carat::Domain
  RAISE = "@markup.raise"

  # The document of a text on a surface, parsed and wrapped as the reading
  # view does. A typed helper: a table value is untyped, and an untyped
  # argument widens the library method it reaches for every test
  # (docs/spinel-notes.md).
  #: (String, Carat::Domain::DocsSurface) -> Carat::Domain::DocsText
  def self.doc_of(text, surface)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text, "unicode", raw, limit, surface), "unicode", limit, surface)
  end

  # The reading surface of a window cols wide, with a band or not.
  #: (Integer, bool) -> Carat::Domain::DocsSurface
  def self.surface_of(cols, band)
    D::DocsSurface.reading(cols.to_i, band)
  end

  # Whether a row is a row of spaces and no more, none of them the empty
  # row of the page.
  #: (Carat::Domain::DocsText, Integer) -> bool
  def self.fill?(doc, row)
    text = doc.texts[row]
    !text.empty? && text.strip.empty?
  end

  # The rows of a document that are such rows of spaces.
  #: (Carat::Domain::DocsText) -> Array[Integer]
  def self.fills(doc)
    out = []
    row = 0
    while row < doc.count
      out << row if fill?(doc, row)
      row += 1
    end
    out
  end

  # The band's first cell and its width in a window cols wide.
  #: (Integer) -> Integer
  def self.left_of(cols)
    return 2 if cols == 80
    cols == 120 ? 22 : 42
  end

  #: (Integer) -> Integer
  def self.width_of(cols)
    76
  end

  # The edge-case document of the code bands (test/domain_reading_edges.rb).
  EDGE = "# Edge cases for code bands\n\nA block whose longest line is wider than the window:\n\n```ruby\nconfig = Carat::Config.load(path: \"/etc/carat/caratrc\", strict: true, fallback: Carat::Config::DEFAULTS, on_error: ->(e) { warn(e.message) })\n```\n\n- a list item that holds a block:\n\n  ```sh\n  make test-one T=test/domain_motion.rb\n  ```\n\n- the next item\n\nA one-line block with a language:\n\n```json\n{\"theme\": \"carat-dark\"}\n```\n\nA block with no language:\n\n```\nplain text in a fence\nsecond line\n```\n\nA block with one blank line inside:\n\n```ruby\ndef a\nend\n\ndef b\nend\n```\n\nTwo blocks back to back:\n\n```sh\necho one\n```\nthen one paragraph line\n```sh\necho two\n```"

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_band_pads")

    # markdown-reading, scenario "A band has a fill row above and below its code":
    # the page-ground blank row before and after the band stays, and the
    # band's columns are the same on every row.
    doc = doc_of("a\n\n```\nb\n```\n\nc", surface_of(80, true))
    pad = " " * 78
    t.assert_equal(7, doc.count, "a block of one code row has a fill row above and one below, 7 rows in all")
    t.assert_equal([pad, pad], [doc.texts[2], doc.texts[4]], "the fill rows are spaces over the band's columns 2 to 77")
    t.assert_equal([true, true, false], [doc.texts[3].include?("b"), fill?(doc, 2) && fill?(doc, 4), fill?(doc, 3)], "the code row stands between them")
    t.assert_equal(["", ""], [doc.texts[1], doc.texts[5]], "the blank page row before and after the band stays")
    t.assert_equal([2, 76, D::Highlight::MARKUP_RAISE], doc.tokens_of(2), "a fill row is one raise span over the band")
    t.assert_equal([2, 76, D::Highlight::MARKUP_RAISE], doc.tokens_of(4), "the bottom fill row is one raise span over the band")

    # No label on a fill row, though the block has one on its first code row.
    doc = doc_of("```text\nx\n```", surface_of(80, true))
    t.assert_equal([3, 3, 6, true], [doc.count, doc.tokens_of(0).length, doc.tokens_of(1).length, doc.texts[1].include?("text")], "the label stands on the first code row, never on a fill row")
    t.assert_equal(3, doc.tokens_of(2).length, "the bottom fill row carries no label")

    # A one-line block is 3 rows of the band; a paragraph, a band, and a
    # level-two heading give 1 page row, the band with its 2 fill rows, and
    # 2 page rows.
    doc = doc_of("para\n\n```\nx\n```\n\n## Head", surface_of(80, true))
    t.assert_equal([8, "", "", true], [doc.count, doc.texts[5], doc.texts[6], doc.texts[7].include?("Head")], "a paragraph, a band, and a level-two heading: one blank row, the band with its fill rows, two blank rows")
    t.assert_equal([2, 4], fills(doc), "the fill rows are the rows above and below the code row")

    # markdown-reading, scenario "No pad row without colour": a surface
    # with no band, as at 16 colours and under NO_COLOR, draws no fill row,
    # and the plain drawing keeps its rhythm.
    doc = doc_of("para\n\n```\nx\n```\n\n## Head", surface_of(80, false))
    t.assert_equal([[], 6], [fills(doc), doc.count], "a surface with no band draws no fill row")

    # The edge-case document: the fill rows, 0-based rows of the document
    # (the window's rows less 3, which the sprint counts from 0 at the tab bar), at every window.
    # The ruby block with a blank line inside has that line as a band row
    # between its fill rows.
    [80, 120, 160].each do |cols|
      doc = doc_of(EDGE, surface_of(cols, true))
      where = "at #{cols} columns"
      t.assert_equal([4, 7, 11, 13, 19, 21, 25, 28, 32, 35, 38, 42, 44, 48, 50], fills(doc), "the edge document's fill rows, and the blank line inside the ruby block, stand where the sprint puts them #{where}")
      t.assert_equal(true, doc.texts[46].include?("then one paragraph line"), "the paragraph between the last two blocks stays on its row #{where}")
      t.assert_equal(["", ""], [doc.texts[3], doc.texts[8]], "the blank page rows around the first block stay #{where}")
      left = left_of(cols)
      t.assert_equal([left, width_of(cols), D::Highlight::MARKUP_RAISE], doc.tokens_of(4), "the first block's top fill row is one raise span over its band #{where}")
      t.assert_equal([left, width_of(cols), D::Highlight::MARKUP_RAISE], doc.tokens_of(7), "and its bottom one #{where}")
      t.assert_equal([left + 3, width_of(cols) - 3, D::Highlight::MARKUP_RAISE], doc.tokens_of(11), "the list item's block stands on the item's column, its fill rows over its band, 3 cells in #{where}")
      t.assert_equal(left + width_of(cols), doc.texts[11].length, "the list item's fill row ends at the band's last cell #{where}")
    end

    t.finish
  end
end

DomainReadingBandPadsTest.main if __FILE__ == $0
