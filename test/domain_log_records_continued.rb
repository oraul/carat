require_relative "../carat/domain/container_listener"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A record the plan passed the head of (containers, requirement "The record
# filter keeps whole records of the log"): the lines of a record that arrive
# after a slice of the plan decided its head are decided with the head, so a
# record is shown or hidden whole whatever the slice sizes and the lines that
# come between them.
module DomainLogRecordsContinuedTest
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

  # Plans the page for the text slice by slice, the lines after the first
  # slice added between the slices, and answers the units left.
  #: (Carat::Domain::ContainerListener::LogPage, String, Array[String], Integer) -> Integer
  def self.plan(page, text, later, left)
    page.plan_start
    left = page.plan_slice(text, 1, left)
    i = 0
    while i < later.length
      page.add(later[i])
      i += 1
    end
    left = page.plan_slice(text, page.source_count, left) if left >= 0
    left
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_log_records_continued")

    # A head that did not match, its later line that does: the record shows.
    page = page(["ERROR a"])
    plan(page, "boom", ["  at boom"], LEFT)
    page.refilter(40, "boom")
    t.assert_equal(["0 1", 2, 2], [shown(page), page.shown_count, page.row_count], "a line that matches after its head was planned hidden shows the record whole")

    # A head that matched, its later line that does not: the record stays.
    page = page(["ERROR boom"])
    plan(page, "boom", ["  more"], LEFT)
    page.refilter(40, "boom")
    t.assert_equal(["0 1", 2], [shown(page), page.shown_count], "a line that does not match after its head was planned shown stays in the record")

    # Neither matches: the record stays hidden whole.
    page = page(["ERROR a"])
    plan(page, "boom", ["  more", "  and more"], LEFT)
    page.refilter(40, "boom")
    t.assert_equal(["", 0, 3], [shown(page), page.shown_count, page.source_count], "a record whose lines never match stays hidden whole")

    # Several lines arrive, the last of them matching, and a record after.
    page = page(["ERROR a"])
    plan(page, "boom", ["  one", "  two", "  three boom", "WARN b", "  four"], LEFT)
    page.refilter(40, "boom")
    t.assert_equal(["0 1 2 3", 4, 6], [shown(page), page.shown_count, page.source_count], "the record shows whole and the records after it are decided on their own")

    # The new lines alone are scanned and paid: a head that matched is not
    # scanned again for them, and one that did not is scanned once.
    page = page(["ERROR boom"])
    t.assert_equal(LEFT - 40, plan(page, "boom", ["  at boom"], LEFT), "a record that matched is not scanned again for the lines that came after it")
    page = page(["ERROR a"])
    t.assert_equal(LEFT - 28 - 36, plan(page, "boom", ["  at boom"], LEFT), "the head is not scanned again, the new line is scanned once")
    page = page(["ERROR a"])
    t.assert_equal(-1, plan(page, "boom", ["  at boom"], 30), "a new line the budget cannot pay for stops the plan")

    t.finish
  end
end

DomainLogRecordsContinuedTest.main if __FILE__ == $0
