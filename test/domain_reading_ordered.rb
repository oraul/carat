require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The ordered lists of the reading view (markdown-reading, requirement
# "The reading view right-aligns the numbers of an ordered list"): one
# text column for a list, at the margin plus the digits of its largest
# number plus 2, its numbers right-aligned before their dots, and what
# docs/design.md says of the reading view's headings.
module DomainReadingOrderedTest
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

  # A list of count ordered items, "1. a" to "N. x" with the letters
  # repeated.
  #: (Integer) -> String
  def self.numbered(count)
    out = []
    i = 1
    while i <= count
      out << "#{i}. #{(96 + (i - 1) % 26 + 1).chr}"
      i += 1
    end
    out.join("\n")
  end

  # The columns the text of each row of a list of count items starts in
  # in a window cols wide, joined with " ", then the columns of its dots.
  #: (Integer, Integer) -> String
  def self.columns(count, cols)
    doc = page(numbered(count), cols)
    texts = []
    dots = []
    row = 0
    while row < doc.count
      line = doc.line(row)
      texts << line.index(". ").to_i + 2
      dots << line.index(".").to_i
      row += 1
    end
    "#{texts.uniq.join(" ")} / #{dots.uniq.join(" ")}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_ordered")

    # markdown-reading, scenario "A list of twelve has one text column":
    # the text starts at the margin plus the digits of the largest number
    # plus 2, and the dots stand in one column.
    t.table([
      ["A list of twelve has one text column: 8 at 80 columns, its dots in column 6", "12 80", "8 / 6"],
      ["a list of twelve at 100 columns: the margin is 14, so the text starts in column 18", "12 100", "18 / 16"],
      ["a list of nine has its text 3 cells after the margin: column 7 at 80 columns", "9 80", "7 / 5"],
      ["a list of a hundred has its text 5 cells after the margin: column 9 at 80 columns", "100 80", "9 / 7"],
      ["a list of one item has its text in the one-digit column", "1 60", "5 / 3"]
    ]) do |spec|
      pair = spec.split(" ")
      columns(pair[0].to_s.to_i, pair[1].to_s.to_i)
    end
    t.assert_equal(["     1. a", "     2. b", "    10. j", "    11. k", "    12. l"], [page(numbered(12), 80).line(0), page(numbered(12), 80).line(1), page(numbered(12), 80).line(9), page(numbered(12), 80).line(10), page(numbered(12), 80).line(11)], "a list of twelve right-aligns its numbers before their dots")
    t.assert_equal("    •  a", page("- a", 80).line(0), "a bullet's text stays 3 cells after the margin")

    # docs/design.md says the reading view's heading bold is content
    # emphasis, as strong text is, and not chrome.
    design = File.read("docs/design.md").to_s
    t.assert_equal(true, design.include?("heading bold is content emphasis"), "docs/design.md says heading bold is content emphasis, as strong text is")
    t.assert_equal(false, design.include?("the title bold, minor headings"), "docs/design.md no longer says that only the title is bold")

    t.finish
  end
end

DomainReadingOrderedTest.main if __FILE__ == $0
