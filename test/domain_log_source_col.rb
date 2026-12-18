require_relative "../carat/domain/container_listener"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The column of a cursor in its source line (containers, requirement "The
# token keys search the whole token of the log"): the page turns a row and a
# column of a wrapped source into the column of the source line itself, in
# code points, by the wrap rule, so the & prompt, the open key, and the
# token search read one answer; a row of the source's first is the column.
module DomainLogSourceColTest
  # A page of the width holding the lines.
  #: (Integer, Array[String]) -> Carat::Domain::ContainerListener::LogPage
  def self.page(width, lines)
    page = Carat::Domain::ContainerListener::LogPage.new(width: width)
    i = 0
    while i < lines.length
      page.add(lines[i])
      i += 1
    end
    page
  end

  # The column the page gives the cell of row and col in the source, the
  # row counted from the source's first row.
  #: (Carat::Domain::ContainerListener::LogPage, Integer, Integer, Integer) -> Integer
  def self.col(page, source, below, col)
    page.source_col(source, page.row_of(source) + below, col)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_log_source_col")
    plain = page(10, ["0123456789abcdefghijklmnopqrs", "short"])
    wide = page(10, ["日本語日本語日本語"])
    spaced = page(20, ["alpha beta gamma delta epsilon"])
    after = page(10, ["0123456789ABCDEFGHIJ", "0123456789abcdefghij"])
    hidden = page(10, ["ERROR a", "INFO 0123456789abcdefghij other"])
    hidden.refilter(10, "other")

    t.assert_equal(4, col(plain, 0, 0, 4), "a cell of the first row is its own column")
    t.assert_equal(13, col(plain, 0, 1, 3), "a cell of the second row adds the first row")
    t.assert_equal(21, col(plain, 0, 2, 1), "a cell of the third row adds two rows")
    t.assert_equal(2, col(plain, 1, 0, 2), "a line that fits is its own row")
    t.assert_equal(7, col(wide, 0, 1, 2), "wide characters count code points, not cells")
    t.assert_equal(23, col(spaced, 0, 1, 6), "a row that ends after a space adds its characters")
    t.assert_equal(14, col(after, 1, 1, 4), "a source after a wrapped one starts at its own first row")
    t.assert_equal(7, col(hidden, 1, 1, 2), "a source the filter moved to the top reads its own rows")

    t.finish
  end
end

DomainLogSourceColTest.main if __FILE__ == $0
