require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The wrap mark of a container's log rows (containers, requirement "Every
# log line wraps with the faint wrap mark"): every continuation row of a
# wrapped line carries the faint mark in the mark column, col 0 in the tab
# and the window's x in the split, `↪` (`>` under option.icons ascii), and
# a first row carries the mark of its level (a space for INFO); the text
# keeps col 2, so a wrapped row loses no width, and the mark follows a
# rebuild.
module EditorContainersLogMarksTest
  ID = "0123456789ab"
  RID = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38]"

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
  # one container, its logs open and holding the record.
  #: (Carat::Domain::Config, Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.with_record(config, rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    lines = record
    i = 0
    while i < lines.length
      h.containers.push_line(ID, lines[i])
      i += 1
    end
    h.wait
    h
  end

  # The mark of each row of the record's wrap at the text width, the first
  # row of an ERROR line (the record's, its frames keeping the level) the
  # error mark, the last line's (INFO) a space, and a continuation row the
  # wrap mark.
  #: (Integer, String, String) -> String
  def self.expected(width, mark, error)
    out = +""
    lines = record
    i = 0
    while i < lines.length
      count = Carat::Domain::ContainerListener::LogWrap.rows(lines[i], width).length
      out << (i < lines.length - 1 ? error : " ")
      out << mark * (count - 1)
      i += 1
    end
    out
  end

  # The characters of the cells at col in count rows from row first, a
  # blank cell a space.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> String
  def self.column(h, col, first, count)
    out = +""
    r = 0
    while r < count
      ch = h.frame.cell(first + r, col).char.to_s
      out << (ch.empty? ? " " : ch)
      r += 1
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_marks")
    hl = Carat::Domain::Highlight
    defaults = Carat::Doubles::FixedConfig.defaults

    # Scenario "A log line wraps at the last text cell": the mark column of
    # the record's rows at the three sizes holds the mark on each
    # continuation row and nothing on a first row.
    t.cases([
      ["80x24: 20 rows, 11 of them continuation rows", [24, 80, 20], expected(77, "↪", "✖")],
      ["120x36: 13 rows", [36, 120, 13], expected(117, "↪", "✖")],
      ["160x48: 12 rows", [48, 160, 12], expected(157, "↪", "✖")]
    ]) do |size|
      h = with_record(defaults, size[0].to_i, size[1].to_i)
      column(h, 0, 2, size[2].to_i)
    end

    # The mark is faint, and the cell beside it is the padding: the text
    # keeps its column, so a wrapped row loses no width.
    h = with_record(defaults, 24, 80)
    t.assert_equal([hl::MARKUP_MARK, hl::DIAGNOSTIC_ERROR], [h.frame.cell(3, 0).hl, h.frame.cell(5, 0).hl], "the mark is in the faint group and a first row's mark cell is the level's")
    t.assert_equal([" ", "0"], [h.frame.cell(3, 1).char.to_s, h.frame.cell(3, 2).char.to_s], "a continuation row keeps its text at col 2 after a blank padding cell")

    # Under option.icons ascii the mark is >.
    h = with_record(Carat::Doubles::FixedConfig.with_user("option.icons ascii\n"), 24, 80)
    t.assert_equal(expected(77, ">", "X"), column(h, 0, 2, 20), "under option.icons ascii the mark is >")

    # The split keeps the mark at the window's x: 59 columns at 120, from col
    # 61, the text 56 cells wide, its rows from row 1.
    h = with_record(Carat::Doubles::FixedConfig.with_user("plugin.containers.logs split\n"), 36, 120)
    t.assert_equal(expected(56, "\u21AA", "\u2716"), column(h, 61, 1, expected(56, "\u21AA", "\u2716").length), "the split draws the mark at the window's x")

    # A resize rebuilds the rows and the marks follow them.
    h = with_record(defaults, 24, 80)
    h.resize(24, 120)
    h.wait
    t.assert_equal(expected(117, "↪", "✖"), column(h, 0, 2, 13), "the marks follow a rebuild")

    t.finish
  end
end

EditorContainersLogMarksTest.main if __FILE__ == $0
