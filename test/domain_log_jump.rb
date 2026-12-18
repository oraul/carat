require_relative "../carat/domain/container_listener"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The jump between the errors and the warnings of a container's log page
# (containers, requirement "The level jumps move between records"): the
# first source of the count-th record of a level after or before a source,
# found by an integer scan over the kept levels with nothing allocated; a
# record of a level is a line with that level word and the lines after it
# with none, so a stack trace is skipped as a whole; a count that passes the
# last record lands on it; a record a filter hides is not walked.
module DomainLogJumpTest
  LEFT = 400_000_000
  ERROR = Carat::Domain::ContainerListener::LogLevel::ERROR
  WARN = Carat::Domain::ContainerListener::LogLevel::WARN
  LINES = ["INFO boot", "ERROR boom", "  at a.rb:1", "  at b.rb:2", "WARN slow", "ERROR again", "INFO done"]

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

  # Filters the page by the text through its plan, as the paced task does.
  #: (Carat::Domain::ContainerListener::LogPage, String) -> void
  def self.filter(page, text)
    page.plan_start
    page.plan_slice(text, page.source_count, LEFT)
    page.refilter(40, text)
    nil
  end

  # The jump the row names: [source, level, forward, count] through typed
  # values, as the answer of the page.
  #: (Carat::Domain::ContainerListener::LogPage, Array[Integer]) -> Integer
  def self.jump(page, args)
    page.jump(args[0].to_i, args[1].to_i, args[2].to_i == 1, args[3].to_i)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_log_jump")
    page = page(LINES)

    # Rows are [label, [source, level, forward (1 or 0), count], the source
    # the jump lands on, -1 for none].
    t.cases([
      ["the next error is the first error record after the source", [0, ERROR, 1, 1], 1],
      ["the next error skips the rest of the record it leaves", [1, ERROR, 1, 1], 5],
      ["the next error from inside a stack trace skips it", [2, ERROR, 1, 1], 5],
      ["no error follows the last error record", [5, ERROR, 1, 1], -1],
      ["no error follows a source after the last error", [6, ERROR, 1, 1], -1],
      ["a count takes the count-th record", [0, ERROR, 1, 2], 5],
      ["a count past the last record lands on it", [0, ERROR, 1, 3], 5],
      ["the previous error is the error record before the source's record", [5, ERROR, 0, 1], 1],
      ["the previous error from inside a stack trace skips its own record", [3, ERROR, 0, 1], -1],
      ["the previous error from the record's first source skips it", [1, ERROR, 0, 1], -1],
      ["the previous error from the end finds the last", [6, ERROR, 0, 1], 5],
      ["a count walks back the count-th record", [6, ERROR, 0, 2], 1],
      ["the next warning is the warn record", [0, WARN, 1, 1], 4],
      ["no warning follows the last warning", [4, WARN, 1, 1], -1],
      ["the previous warning is the warn record before the source", [6, WARN, 0, 1], 4],
      ["no warning comes before the first", [3, WARN, 0, 1], -1],
      ["a count of zero asks for the first record", [0, ERROR, 1, 0], 1]
    ]) do |row|
      jump(page, row.map { |n| n.to_i })
    end

    # FATAL is an error and WARNING a warning; a line before any level line
    # is no error; a source past the page, or before it, is scanned from the
    # page's end.
    levels = page(["boot x", "FATAL gone", "  trace", "WARNING hot", "level=error y", "{\"level\":\"WARN\"}"])
    t.assert_equal([1, 4, 3, 5], [jump(levels, [0, ERROR, 1, 1]), jump(levels, [1, ERROR, 1, 1]), jump(levels, [0, WARN, 1, 1]), jump(levels, [3, WARN, 1, 1])], "FATAL and WARNING, logfmt and JSON level words are found")
    t.assert_equal([-1, -1], [jump(levels, [0, ERROR, 0, 1]), jump(levels, [99, ERROR, 1, 1])], "no error comes before the first, nor after a source past the page")
    t.assert_equal([4, -1], [jump(levels, [99, ERROR, 0, 1]), jump(page([]), [0, ERROR, 1, 1])], "a source past the page is scanned back from its end, an empty page has none")

    # A filter hides the records it drops: the jumps walk the shown ones.
    page = page(LINES)
    filter(page, "again")
    t.assert_equal([5, -1], [jump(page, [0, ERROR, 1, 1]), jump(page, [5, ERROR, 1, 1])], "a hidden error record is skipped going forward")
    t.assert_equal([-1, 5], [jump(page, [5, ERROR, 0, 1]), jump(page, [6, ERROR, 0, 1])], "a hidden error record is skipped going back")
    filter(page, "a.rb")
    t.assert_equal([1, -1], [jump(page, [0, ERROR, 1, 1]), jump(page, [1, ERROR, 1, 1])], "a record shown whole by one of its lines is walked")

    # The scan allocates nothing: the bytes the heap grows by over many
    # jumps on a page of 10000 sources, while no collection runs, no more than
    # two readings of the heap alone make it grow.
    big = page(LINES)
    i = 0
    while big.source_count < 10_000
      big.add("  trace #{i}")
      big.add("ERROR again #{i}") if i % 7 == 0
      i += 1
    end
    GC.start
    cycles = GC.stat("cycle")
    before = GC.stat("bytes")
    idle = GC.stat("bytes") - before
    before = GC.stat("bytes")
    found = 0
    i = 0
    while i < 200
      found += big.jump(0, ERROR, true, 1) + big.jump(9_999, WARN, false, 1) + big.jump(5_000, ERROR, false, 3)
      i += 1
    end
    grown = GC.stat("bytes") - before
    t.assert_equal([true, true], [GC.stat("cycle") == cycles, grown <= idle], "a jump allocates nothing over a page of 10000 sources")
    t.assert_equal(true, found > 0, "the jumps over the large page found records")

    t.finish
  end
end

DomainLogJumpTest.main if __FILE__ == $0
