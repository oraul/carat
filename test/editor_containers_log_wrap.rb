require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The wrapped page of a container's logs (containers, requirement "Every
# log line wraps and is never cut"): the log tab holds its source lines'
# rows, each wrapped at the window's text width by the page's rule, so no
# character of any line is cut at any size. A source line arriving is
# cleaned, wrapped, and put in the buffer with one splice of its rows; the
# trim past 10000 source lines drops the oldest 1000 and all their rows, and
# a row cap bounds a narrow width.
module EditorContainersLogWrapTest
  ID = "0123456789ab"
  RID = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38]"
  ROW_CAP = 40_000

  # The council's error record, its 9 lines.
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

  # An editor of rows by cols over plugin.rb with the containers plugin and
  # one container, its logs open in a tab and empty.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.opened(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    h
  end

  # The editor with the record's lines arrived.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.with_record(rows, cols)
    h = opened(rows, cols)
    lines = record
    i = 0
    while i < lines.length
      h.containers.push_line(ID, lines[i])
      i += 1
    end
    h.wait
    h
  end

  # What the screen shows from col 2 of the rows from row 2 to the last
  # log row, joined.
  #: (Carat::Doubles::EditorHarness, Integer) -> String
  def self.shown(h, count)
    out = []
    r = 0
    while r < count
      out << h.row(2 + r)[2, 400].to_s
      r += 1
    end
    out.join("|")
  end

  # The widest row of the buffer in cells.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.widest(h)
    rows = h.buffer.lines
    most = 0
    i = 0
    while i < rows.length
      cells = Carat::Domain::DisplayWidth.text_width(rows[i], 0)
      most = cells if cells > most
      i += 1
    end
    most
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_wrap")

    # Scenario "A log line wraps at the last text cell": the
    # record takes exactly the 20 log rows at 80x24, each break by the
    # page's rule, and every row is drawn from col 2.
    h = with_record(24, 80)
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
    t.assert_equal(expected, h.buffer.lines, "the buffer holds the record's 20 rows at 80x24")
    trimmed = ["x"]
    trimmed.clear
    expected.each { |row| trimmed << row.rstrip }
    t.assert_equal(trimmed.join("|"), shown(h, 20), "the screen draws the 20 rows from col 2, rows 2 to 21")

    # The rows at the other sizes: 13 at 120x36 (117 text cells) and 12 at
    # 160x48 (157), none past its width.
    t.table([
      ["120x36 wraps the record into 13 rows of at most 117 cells", [36, 120], "13,true"],
      ["160x48 wraps the record into 12 rows of at most 157 cells", [48, 160], "12,true"]
    ]) do |size|
      g = with_record(size[0].to_i, size[1].to_i)
      g.buffer.line_count.to_s + "," + (widest(g) <= size[1].to_i - 3).to_s
    end

    # Scenario "A line arriving is one splice of its rows": a line of three rows is
    # put in with one change of the buffer, the line before it with one.
    h = opened(24, 80)
    h.containers.push_line(ID, "alpha")
    h.wait
    before = h.buffer.changes
    h.containers.push_line(ID, record[8])
    h.wait
    t.assert_equal([1, 4], [h.buffer.changes - before, h.buffer.line_count], "a source line of three rows arrives with one set_lines of its rows")
    before = h.buffer.changes
    h.containers.push_line(ID, "beta")
    h.wait
    t.assert_equal([1, 5], [h.buffer.changes - before, h.buffer.line_count], "a line that fits arrives as one row with one change")

    # A line is whole at the cap of the source: 4096 bytes, wrapped, and no
    # row holds anything cut.
    h = opened(24, 80)
    h.containers.push_line(ID, "z" * 5000)
    h.wait
    all = h.buffer.lines.join("")
    t.assert_equal([4096, true], [all.length, widest(h) <= 77], "a line is cleaned to 4096 bytes and wrapped whole")

    # Scenario "A long job keeps its last lines": 10001 sources of two rows
    # each, the oldest 1000 sources and all their rows dropped once the page
    # holds more than 10000.
    h = opened(24, 80)
    i = 1
    while i <= 10001
      h.containers.push_line(ID, "n#{i} " + "y" * 100)
      i += 1
    end
    h.wait
    rows = h.buffer.lines
    t.assert_equal([18002, true, "y" * 30], [rows.length, rows[0].start_with?("n1001 "), rows[rows.length - 1]], "the oldest 1000 sources and their rows are dropped, 9001 sources of two rows kept")

    # Scenario "A row cap bounds a narrow width": long lines at the narrowest
    # window cannot hold more than 40000 rows, the oldest sources dropped
    # whole.
    h = opened(24, 80)
    i = 1
    while i <= 800
      h.containers.push_line(ID, "w#{i} " + "x" * 3990)
      i += 1
    end
    h.wait
    rows = h.buffer.lines
    t.assert_equal([true, true, true], [rows.length <= ROW_CAP, rows.length > 30_000, rows[0].start_with?("w") && !rows[0].start_with?("w1 ")], "the rows stay under the cap and the oldest source is dropped whole")

    t.finish
  end
end

EditorContainersLogWrapTest.main if __FILE__ == $0
