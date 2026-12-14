require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Where an open list item ends (markdown-reading, requirement "The reading
# view draws fenced code as a padded band"): a table or a footnote
# definition at column 0 ends the top-level item, so an indented fence
# after it is a block of the page, on the page's own band, and not the
# item's.
module DomainReadingItemEndTest
  D = Carat::Domain

  # The first cell of the code of the first band row that has code in it
  # (an "x" before its label), in a window 80 cells wide, -1 when no row
  # has it. A typed helper: a table value is untyped, and an untyped
  # argument widens the library method it reaches for every test
  # (docs/spinel-notes.md).
  #: (untyped) -> Integer # a table value is mixed
  def self.code_cell(text)
    surface = D::DocsSurface.reading(80, true)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    doc = D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, "unicode", raw, limit, surface), "unicode", limit, surface)
    doc.texts.each do |row|
      at = row.index("x")
      return at unless at.nil? || row.rstrip.end_with?("•  item")
    end
    -1
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_item_end")

    # Rows are [label, input, expected]: the first cell of the code. The
    # page's band at 80 columns holds its code from cell 4, plus the 2 spaces
    # the code line keeps when the fence is indented 2 and nothing is
    # stripped: 6. An item's block holds its code from cell 7.
    t.table([
      ["a fence indented under an open item is the item's block", "- item\n\n  ```sh\n  x\n  ```\n", 7],
      ["a table between an item and an indented fence ends the item", "- item\n\n| a | b |\n|---|---|\n| 1 | 2 |\n\n  ```sh\n  x\n  ```\n", 6],
      ["a footnote definition between an item and an indented fence ends the item", "- item\n\n[^n]: a note\n\n  ```sh\n  x\n  ```\n", 6]
    ]) do |text|
      code_cell(text)
    end

    t.finish
  end
end

DomainReadingItemEndTest.main if __FILE__ == $0
