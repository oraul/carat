require_relative "../carat/domain/search"
require_relative "../carat/domain/vim_pattern"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The search of a reading view over the fill rows of a band
# (markdown-reading, requirement "The reading view has a fill row above
# and below a band", scenario "Search skips the pad rows"): a row that
# draws no text is passed without a scan, so a search for a space over a
# page of bands costs what its drawn rows cost, and no match starts in a
# fill row.
module DomainSearchPadRowsTest
  D = Carat::Domain

  # A row of the band at 80 columns, 78 cells of spaces, the fill row.
  PAD = " " * 78

  # A reading view of the lines, whose rows are not figures.
  #: (Array[String]) -> Carat::Domain::Buffer
  def self.view(lines)
    buffer = D::Buffer.new(lines: lines, path: nil, line_ending: "\n")
    buffer.owner = D::Buffer::READING_OWNER
    buffer
  end

  # A search for a space in the lines from (row, col), forward or not,
  # under a budget of units, as "row,col" or the status when none is
  # found. Typed: a table value is untyped (docs/spinel-notes.md).
  #: (Array[String], Integer, Integer, bool, Integer) -> String
  def self.search(lines, row, col, forward, units)
    buffer = view(lines)
    compiled = D::VimPattern.compile(" ", false, false)
    budget = D::SearchBudget.new(left: units)
    hit = D::Search.find(buffer, compiled, row, col, forward, 1, budget)
    return hit.status.to_s unless hit.found?
    "#{hit.row},#{hit.col}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_search_pad_rows")

    # Four fill rows cost 4 * 78 scans of 80 units a search that passes
    # each of their blanks: more than 10,000 units, so the search stops
    # unless it passes the rows without a scan.
    pads = [PAD, PAD, PAD, PAD]
    t.assert_equal("4,10", search(pads + ["    needle here"], 0, 0, true, 10_000), "a search forward passes four fill rows and finds the space between two drawn words")
    t.assert_equal("0,10", search(["    needle here"] + pads + ["    tail"], 5, 0, false, 10_000), "a search backward passes four fill rows and finds the space between two drawn words")
    t.assert_equal("missing", search(pads, 0, 0, true, 10_000), "a page of fill rows alone holds no match for a space")

    # The count of the matches passes them too: one match, the first.
    buffer = view(pads + ["    needle here"])
    budget = D::SearchBudget.new(left: 10_000)
    placed = D::Search.tally(buffer, D::VimPattern.compile(" ", false, false), 4, 10, budget)
    t.assert_equal([1, 1], placed, "the count over four fill rows is the one match of the drawn row")

    t.finish
  end
end

DomainSearchPadRowsTest.main if __FILE__ == $0
