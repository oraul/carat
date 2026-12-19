require_relative "../carat/domain/container_listener"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The records of a container's log page (containers, requirement "The record
# filter keeps whole records of the log"): a record is a line with a level
# plus the lines after it with none, a line before any level line a record
# of its own; a filter shows the records in which a line holds its text,
# whole, a source it hides holds no rows, and a line that arrives is tested
# as it comes, a record revealed whole when a later line of it matches.
module DomainLogRecordsTest
  PAGE_LIMIT = Carat::Domain::ContainerListener::LogPage::LIMIT
  PAGE_TRIM = Carat::Domain::ContainerListener::LogPage::TRIM
  LEFT = 400_000_000

  # A page of width 40 holding the lines.
  #: (Array[String]) -> Carat::Domain::ContainerListener::LogPage
  def self.page(lines)
    page = Carat::Domain::ContainerListener::LogPage.new(width: 40)
    i = 0
    while i < lines.length
      page.add(lines[i])
      i += 1
    end
    page
  end

  # The record heads of the page's sources, as text.
  #: (Carat::Domain::ContainerListener::LogPage) -> String
  def self.heads(page)
    out = []
    i = 0
    while i < page.source_count
      out << page.record_of(i).to_s
      i += 1
    end
    out.join(" ")
  end

  # The sources the page shows, as text.
  #: (Carat::Domain::ContainerListener::LogPage) -> String
  def self.shown(page)
    out = []
    i = 0
    while i < page.source_count
      out << i.to_s if page.source_shown?(i)
      i += 1
    end
    out.join(" ")
  end

  # Filters the page by the text through its plan in slices of the size,
  # and answers the rows; "stopped" when the budget could not pay.
  #: (Carat::Domain::ContainerListener::LogPage, String, Integer, Integer) -> Array[String]
  def self.filter(page, text, slice, left)
    page.plan_start
    more = page.source_count
    while more > 0
      left = page.plan_slice(text, slice, left)
      return ["stopped"] if left < 0
      more = page.source_count - page.planned
    end
    page.refilter(40, text)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_log_records")
    lines = ["INFO boot", "ERROR boom", "  at a.rb:1", "  at b.rb:2", "WARN slow", "INFO done"]

    # Rows are [label, lines, the first source of each record's lines].
    t.cases([
      ["a level line starts a record and the lines with none join it", lines, "0 1 1 1 4 5"],
      ["a line before any level line is a record of its own", ["boot one", "boot two", "INFO up", "  more"], "0 1 2 2"],
      ["a page with one line has one record", ["ERROR x"], "0"],
      ["a line with a level in its first 80 bytes starts a record", ["a", "x ERROR", "b", "c WARN d"], "0 1 1 3"]
    ]) do |text|
      heads(page(text.map { |line| line.to_s }))
    end

    # A filter keeps the records, whole, and hides the others with no rows.
    page = page(lines)
    rows = filter(page, "a.rb", 2, LEFT)
    t.assert_equal(["ERROR boom", "  at a.rb:1", "  at b.rb:2"], rows, "a filter shows the whole record that holds the text")
    t.assert_equal(["1 2 3", 3, 6, 3], [shown(page), page.shown_count, page.source_count, page.row_count], "the other records are hidden with no rows")
    t.assert_equal([1, 0, 1, 3], [page.source_at(0), page.row_of(0), page.row_of(2), page.row_of(4)], "a hidden source is at the row of the next shown one")
    t.assert_equal("a.rb", page.filter, "the page keeps the text it shows")
    t.assert_equal(["a.rb", "stopped"], [page.filter, filter(page, "b" * 16, 1, 100)[0].to_s], "a text the budget cannot pay for stops the plan")
    rows = filter(page, "", 4, LEFT)
    t.assert_equal([6, 6, ""], [page.row_count, page.shown_count, page.filter], "an empty text shows every record again")

    # A text no line holds shows nothing: one empty row for the buffer.
    page = page(lines)
    rows = filter(page, "zzz", 3, LEFT)
    t.assert_equal([[""], 0, 6], [rows, page.shown_count, page.source_count], "no record shows no rows, one empty row for the buffer")

    # The case of the text: smartcase.
    page = page(lines)
    t.assert_equal(["ERROR boom", "  at a.rb:1", "  at b.rb:2"], filter(page, "error", 6, LEFT), "a lowercase text finds the upper case level word")
    t.assert_equal([""], filter(page, "Error", 6, LEFT), "a capital text is case-sensitive")

    # A line that arrives is tested as it comes.
    page = page(lines)
    filter(page, "a.rb", 6, LEFT)
    t.assert_equal(["ERROR again a.rb"], page.add("ERROR again a.rb"), "a record that starts with the text is appended")
    t.assert_equal(["  trace"], page.add("  trace"), "a line of a shown record is appended")
    t.assert_equal([], page.add("WARN later"), "a record that does not hold the text is kept and hidden")
    t.assert_equal(["WARN later", "  more a.rb"], page.add("  more a.rb"), "a later line that matches shows its record whole")
    t.assert_equal(["  and more"], page.add("  and more"), "a line after it joins the record shown")
    t.assert_equal("1 2 3 6 7 8 9 10", shown(page), "the shown sources are those of the kept records, in order")
    t.assert_equal([3, 5, 6, 7, 8], [page.row_of(6), page.row_of(8), page.row_of(9), page.row_of(10), page.row_count], "the rows follow the shown sources")

    # A line of a record with no level, before any level line, tests alone.
    page = page(["boot one", "boot two"])
    filter(page, "two", 2, LEFT)
    t.assert_equal([1, "1"], [page.row_count, shown(page)], "a line before any level line is tested alone")

    # A page trimmed past its limit keeps the records and the flags with it.
    page = page(["ERROR first"])
    i = 0
    while i < PAGE_LIMIT
      page.add("  line #{i}")
      i += 1
    end
    t.assert_equal([PAGE_LIMIT + 1, 0], [page.source_count, page.record_of(PAGE_LIMIT)], "a page over its limit holds the sources before it trims")
    dropped = page.trim
    t.assert_equal([PAGE_LIMIT + 1 - PAGE_TRIM, true, 0, 0], [page.source_count, page.source_shown?(0), page.record_of(0), page.record_of(page.source_count - 1)], "a trim drops the oldest sources and their flags, the first one's record kept")
    t.assert_equal(PAGE_TRIM, dropped, "the trim says how many rows the sources held")

    t.finish
  end
end

DomainLogRecordsTest.main if __FILE__ == $0
