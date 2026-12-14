require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The links of the reading view (markdown-reading, requirement "The
# reading view keeps the target of each link and its place"): a
# DocsText keeps each inline link's target and the row and columns it is
# drawn in, a wrapped link a piece for each row, a footnote's mark and
# its note their places, and the target cleaned.
module DomainReadingLinksTest
  D = Carat::Domain

  # The document of a text on the reading surface of a window cols wide.
  # A typed helper: a table value is untyped, and an untyped argument
  # widens the library method it reaches for every test
  # (docs/spinel-notes.md).
  #: (String, Integer) -> Carat::Domain::DocsText
  def self.page(text, cols)
    surface = D::DocsSurface.reading(cols.to_i, true)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, "unicode", raw, limit, surface), "unicode", limit, surface)
  end

  # The links of a text on a float's surface, which keeps none.
  #: (String) -> Carat::Domain::DocsText
  def self.float_page(text)
    surface = D::DocsSurface.float(60)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, "unicode", raw, limit, surface), "unicode", limit, surface)
  end

  # The links of a page as "row:column:length:kind:target", joined with " ".
  #: (Carat::Domain::DocsText) -> String
  def self.described(doc)
    links = doc.links
    out = []
    i = 0
    while i < links.count
      out << "#{links.row(i)}:#{links.start(i)}:#{links.length(i)}:#{links.kind(i)}:#{links.target(i)}"
      i += 1
    end
    out.join(" ")
  end

  # The first row of a page whose text holds the word, -1 for none.
  #: (Carat::Domain::DocsText, String) -> Integer
  def self.row_with(doc, word)
    row = 0
    while row < doc.count
      return row if doc.line(row).include?(word)
      row += 1
    end
    -1
  end

  # The targets of the links of a page, joined with "|".
  #: (Carat::Domain::DocsText) -> String
  def self.targets(doc)
    out = []
    i = 0
    while i < doc.links.count
      out << doc.links.target(i)
      i += 1
    end
    out.join("|")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_links")

    # markdown-reading, scenario "A link keeps its target and its columns".
    guide = page("see [the guide](guide.md) and [top](#top) now", 80)
    a = guide.line(0).index("the guide").to_i
    b = guide.line(0).index("top").to_i
    t.assert_equal("0:#{a}:9:0:guide.md 0:#{b}:3:0:#top", described(guide), "a link keeps its target and its columns: the row and the cells of its drawn text, the target kept whole")
    t.assert_equal("see the guide and top now", guide.line(0).strip, "the markup of a link is drawn away, its text stays")
    t.assert_equal(0, guide.links.at(0, a + 4), "a cell of a link's text is that link's")
    t.assert_equal(-1, guide.links.at(0, a - 1), "a cell before a link's text is no link's")
    t.assert_equal(-1, guide.links.at(0, a + 9), "the cell after a link's text is no link's")
    t.assert_equal(0, guide.links.after(0, 0), "the next link from the start of the row is the first")
    t.assert_equal(1, guide.links.after(0, a), "the next link from the first one's start is the second")
    t.assert_equal(-1, guide.links.after(0, b), "no link is left after the last one")
    t.assert_equal(0, guide.links.before(0, b), "the previous link from the second one's start is the first")
    t.assert_equal(-1, guide.links.before(0, a), "no link stands before the first one")

    # markdown-reading, scenario "A wrapped link keeps a piece for each row".
    wide = page("[alpha beta gamma delta epsilon zeta](x.md)", 20)
    pieces = wide.links.count
    t.assert_equal(true, pieces > 1, "a link wider than the room is drawn on more rows, a piece of it on each")
    t.assert_equal("x.md|x.md", targets(wide).split("|")[0, 2].join("|"), "every piece of a wrapped link has the link's target")
    t.assert_equal([false, true], [wide.links.more?(0), wide.links.more?(1)], "the second piece is marked as the continuation of the first")
    t.assert_equal(true, wide.links.row(1) > wide.links.row(0), "a piece stands on a row of its own")
    t.assert_equal(-1, wide.links.after(wide.links.row(0), wide.links.start(0)), "a continuation piece is no stop of its own")

    # markdown-reading, scenario "A target is cleaned".
    clean = page("[a](<my file.md>) [b](c.md \"the title\") [c](x‮y.md)", 80)
    t.assert_equal("my file.md|c.md|x<U+202E>y.md", targets(clean), "a target loses its angle brackets and its title, and shows a right-to-left override as a marker")

    # markdown-reading, scenario "A footnote mark and its note keep their places".
    notes = page("Text[^n] here\n\n[^n]: the note", 80)
    mark = notes.line(0).index("¹").to_i
    note_row = row_with(notes, "¹ the note")
    t.assert_equal("0:#{mark}:1:1:n", described(notes).split(" ")[0].to_s, "a footnote's mark keeps its place, its number as the kind and its name as the target")
    t.assert_equal(note_row, notes.links.note_row(1), "the note keeps its row, found by its number")
    t.assert_equal(-1, notes.links.note_row(2), "a number no note has finds no row")
    t.assert_equal(-1, notes.links.after(0, 0), "a footnote's mark is no stop of the link keys")

    # A link in a table cell, and where nothing is a link.
    cell = page("| a | b |\n|---|---|\n| [x](t.md) | 2 |", 80)
    t.assert_equal("t.md", targets(cell), "a link in a table cell keeps its target")
    t.assert_equal(row_with(cell, "x"), cell.links.row(0), "a link in a table cell keeps its row")
    t.assert_equal("", targets(page("![alt](img.png) and `[no](x.md)` here", 80)), "an image and a code span keep no link")
    t.assert_equal("", targets(float_page("see [the guide](guide.md)")), "a float keeps no link")

    t.finish
  end
end

DomainReadingLinksTest.main if __FILE__ == $0
