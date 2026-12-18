require_relative "../carat/domain/container_listener"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The wrap rule of a container's log page (containers, requirement "Every
# log line wraps and is never cut"): a line wraps at the last text cell; the
# break falls after a space in the last 16 cells, else after one of / : , (
# in them (never inside ::), else at the cell; a wide character is never
# split, a combining mark stays with its character, and a line that fits is
# its own row, the source string itself.
module DomainLogWrapTest
  W = Carat::Domain::ContainerListener::LogWrap
  RID = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38]"

  # The council's error record, its 9 lines: the ERROR line, its 7 frames,
  # and the Completed 504 line.
  #: () -> Array[String]
  def self.record
    [
      "E, [2026-12-09T08:14:12.704916 #1] ERROR -- : #{RID} PaymentGateway::TimeoutError (gateway did not answer within 1000ms: POST /v2/charges idempotency_key=ord-48213-1 attempt=3/3):",
      RID,
      "#{RID} app/services/payment_gateway/client.rb:88:in 'PaymentGateway::Client#post'",
      "#{RID} app/services/payment_gateway/client.rb:41:in 'PaymentGateway::Client#charge'",
      "#{RID} app/services/payments/capture.rb:27:in 'block in Payments::Capture#call'",
      "#{RID} activerecord (8.0.1) lib/active_record/connection_adapters/abstract/transaction.rb:616:in 'ActiveRecord::ConnectionAdapters::TransactionManager#within_new_transaction'",
      "#{RID} app/services/payments/capture.rb:19:in 'Payments::Capture#call'",
      "#{RID} app/controllers/api/v1/payments_controller.rb:14:in 'Api::V1::PaymentsController#create'",
      "I, [2026-12-09T08:14:12.706102 #1]  INFO -- : #{RID} Completed 504 Gateway Timeout in 1043ms (ActiveRecord: 3.2ms (2 queries, 0 cached) | GC: 0.9ms)"
    ]
  end

  # The rows of the whole record at the width, in order.
  #: (Integer) -> Array[String]
  def self.record_rows(width)
    rows = ["x"]
    rows.clear
    lines = record
    i = 0
    while i < lines.length
      each = W.rows(lines[i], width)
      j = 0
      while j < each.length
        rows << each[j]
        j += 1
      end
      i += 1
    end
    rows
  end

  # The widest row of the record at the width, in cells.
  #: (Integer) -> Integer
  def self.widest(width)
    rows = record_rows(width)
    most = 0
    i = 0
    while i < rows.length
      cells = Carat::Domain::DisplayWidth.text_width(rows[i], 0)
      most = cells if cells > most
      i += 1
    end
    most
  end

  # The rows of a text at a width, through typed values.
  #: (String, Integer) -> Array[String]
  def self.rows_of(text, width)
    W.rows(text.to_s, width.to_i)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_log_wrap")

    # Rows are [label, [text, width], rows]: the page's rule, a break after
    # a space in the last 16 cells, else after / : , ( in them, else at the
    # cell.
    t.cases([
      ["a line that fits is one row", ["short", 10], ["short"]],
      ["a line of exactly the width is one row", ["abcdefghij", 10], ["abcdefghij"]],
      ["an empty line is one empty row", ["", 10], [""]],
      ["no break character cuts at the cell", ["abcdefghijk", 10], ["abcdefghij", "k"]],
      ["two widths of no break character make two rows", ["a" * 20, 10], ["a" * 10, "a" * 10]],
      ["a space in the last 16 cells breaks after it", ["aaaaa bbbbbbbbbbb/ccccdddd", 20], ["aaaaa ", "bbbbbbbbbbb/ccccdddd"]],
      ["the last space of the last 16 cells wins", ["aa bb cc dd ee ff gg hh ii", 20], ["aa bb cc dd ee ff ", "gg hh ii"]],
      ["a space before the last 16 cells is no break", ["aaa " + "b" * 48, 40], ["aaa " + "b" * 36, "b" * 12]],
      ["a slash breaks after it", ["abcdefghijklmnop/qrstuvwxyz", 20], ["abcdefghijklmnop/", "qrstuvwxyz"]],
      ["the last break character wins", ["abcdefg/hij,klmnopqrstuvwxyz", 20], ["abcdefg/hij,", "klmnopqrstuvwxyz"]],
      ["a comma breaks after it", ["abcdefghijklmnop,qrstuvwxyz", 20], ["abcdefghijklmnop,", "qrstuvwxyz"]],
      ["a paren breaks after it", ["ab(cdefghijk", 8], ["ab(", "cdefghij", "k"]],
      ["a colon breaks after it", ["abcdefghijklmnop:qrstuvwxyz", 20], ["abcdefghijklmnop:", "qrstuvwxyz"]],
      ["a break never falls inside two colons", ["abcd,efghijklmnopqr::stu", 20], ["abcd,", "efghijklmnopqr::stu"]],
      ["a break may fall after two colons", ["abcdefghijklmnopq::rstu", 20], ["abcdefghijklmnopq::", "rstu"]],
      ["a break character before the last 16 cells is no break", ["a,bcdefghijklmnopqrstuvwxyz", 20], ["a,bcdefghijklmnopqrs", "tuvwxyz"]],
      ["a wide character is never split", ["abcd世界", 5], ["abcd", "世界"]],
      ["a wide character takes a row of one cell", ["世a", 1], ["世", "a"]],
      ["a combining mark stays with its character", ["ab́cd", 2], ["ab́", "cd"]],
      ["a space ends its row, never starting the next", ["aaaa bbbb cccc", 9], ["aaaa ", "bbbb cccc"]]
    ]) do |input|
      rows_of(input[0].to_s, input[1].to_i)
    end

    # A line that fits is the source string itself, no copy.
    line = "the line that fits".dup
    t.assert_equal(true, W.rows(line, 40)[0].equal?(line), "a row of a line that fits shares the source string")

    # The council's record at 80x24's text width, 77 cells: exactly the 20
    # rows of the log tab, each break by the rule.
    expected = [
      "E, [2026-12-09T08:14:12.704916 #1] ERROR -- : [0b7e4d19-3a2c-4f81-b6e5-d29c7a",
      "0f1e38] PaymentGateway::TimeoutError (gateway did not answer within 1000ms: ",
      "POST /v2/charges idempotency_key=ord-48213-1 attempt=3/3):",
      RID,
      "#{RID} app/services/payment_gateway/",
      "client.rb:88:in 'PaymentGateway::Client#post'",
      "#{RID} app/services/payment_gateway/",
      "client.rb:41:in 'PaymentGateway::Client#charge'",
      "#{RID} app/services/payments/capture.rb:27:",
      "in 'block in Payments::Capture#call'",
      "#{RID} activerecord (8.0.1) lib/",
      "active_record/connection_adapters/abstract/transaction.rb:616:in ",
      "'ActiveRecord::ConnectionAdapters::TransactionManager#within_new_transaction'",
      "#{RID} app/services/payments/capture.rb:19:",
      "in 'Payments::Capture#call'",
      "#{RID} app/controllers/api/v1/",
      "payments_controller.rb:14:in 'Api::V1::PaymentsController#create'",
      "I, [2026-12-09T08:14:12.706102 #1]  INFO -- : [0b7e4d19-3a2c-4f81-b6e5-d29c7a",
      "0f1e38] Completed 504 Gateway Timeout in 1043ms (ActiveRecord: 3.2ms (2 ",
      "queries, 0 cached) | GC: 0.9ms)"
    ]
    t.assert_equal(expected, record_rows(77), "the record takes exactly the 20 log rows of 80x24, each break by the rule")

    # The same record at the widths of 120x36 and 160x48 (117 and 157
    # cells): 13 and 12 rows, none past its width, none holding an ellipsis.
    t.table([
      ["the record takes 13 rows at 117 cells", 117, 13],
      ["the record takes 12 rows at 157 cells", 157, 12]
    ]) do |width|
      record_rows(width.to_i).length
    end
    t.table([
      ["no row of 77 cells is wider", 77, true],
      ["no row of 117 cells is wider", 117, true],
      ["no row of 157 cells is wider", 157, true]
    ]) do |width|
      widest(width.to_i) <= width.to_i
    end
    t.assert_equal(false, record_rows(77).join("").include?("…"), "no row holds an ellipsis")

    # Every character of every line is on screen: the rows joined are the
    # line, at every width.
    [10, 16, 40, 77, 117, 157].each do |width|
      all = record.join("")
      t.assert_equal(all, record_rows(width).join(""), "the rows hold every character at #{width} cells")
    end

    t.finish
  end
end

DomainLogWrapTest.main if __FILE__ == $0
