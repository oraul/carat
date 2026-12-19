require_relative "../carat/domain/container_listener"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The scan of a line that arrives under a filter (containers, requirement
# "The record filter keeps whole records of the log"): a line is tested as
# it comes, in the frame loop where no search budget is paid, so a scan that
# would cost more than 65536 units, the line's bytes times the text's, is
# not made and the line is shown with the rest of its record.
module DomainLogArrivalCostTest
  # A page of width 40 filtered by the text, its plan finished.
  #: (String) -> Carat::Domain::ContainerListener::LogPage
  def self.filtered(text)
    page = Carat::Domain::ContainerListener::LogPage.new(width: 40)
    page.plan_start
    page.refilter(40, text)
    page
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_log_arrival_cost")

    # Scenario "A line too costly to scan arrives shown unscanned": the text
    # is 16 bytes, so a line of 4096 bytes costs exactly 65536 and is scanned,
    # and a line of 4097 bytes costs more and is not.
    page = filtered("x" * 16)
    t.assert_equal(true, page.add("a" * 4096).empty?, "a line whose scan costs the whole allowance is scanned and hidden")
    t.assert_equal([0, 1], [page.shown_count, page.source_count], "the scanned line is kept and hidden")
    t.assert_equal(false, page.add("a" * 4097).empty?, "a line whose scan costs more than the allowance is shown unscanned")
    t.assert_equal([1, 2], [page.shown_count, page.source_count], "the unscanned line is shown")

    # The worst case of the finding: a text of 255 bytes then b, lines of 4096
    # bytes that never hold it, each shown with no scan.
    page = filtered(("a" * 255) + "b")
    rows = page.add("a" * 4096)
    t.assert_equal([false, 1], [rows.empty?, page.shown_count], "a long text over a long line is not scanned and the line is shown")

    # A short line under the same text is scanned and hidden as before.
    t.assert_equal(true, page.add("ERROR short").empty?, "a line the allowance pays for is scanned and hidden when it does not hold the text")

    # A later line of a hidden record that is not scanned shows the record.
    page = filtered("a" * 255 + "b")
    page.add("ERROR first")
    t.assert_equal([0, 1], [page.shown_count, page.source_count], "the head of a record that does not hold the text is hidden")
    page.add("  " + ("c" * 4094))
    t.assert_equal([2, 2], [page.shown_count, page.source_count], "an unscanned later line shows the record whole")

    # A record shown stays shown whatever follows, and the next record is
    # decided on its own.
    page.add("WARN next")
    t.assert_equal([2, 3], [page.shown_count, page.source_count], "the next record is scanned on its own and hidden")

    t.finish
  end
end

DomainLogArrivalCostTest.main if __FILE__ == $0
