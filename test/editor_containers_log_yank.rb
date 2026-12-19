require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The yank key of a container's log tab (containers, requirement "The yank
# key copies the record"): y in normal mode copies the cursor's record whole
# into the unnamed register, its level line and the lines after it with none,
# as source lines (never screen rows, never a mark), joined by newlines, and
# the message row says how many lines it copied; in visual mode y yanks the
# selection as it does everywhere, and outside the log tab y keeps its
# meaning.
module EditorContainersLogYankTest
  ID = "0123456789ab"
  RID = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38]"

  # The page: an INFO line (source 0), the council's error record (source 1, its
  # ERROR line, to source 8, its last frame), its closing INFO line (source
  # 9), a WARN line (source 10), and a second ERROR line (source 11).
  #: () -> Array[String]
  def self.lines
    [
      "I, [2026-12-09T08:14:07.402311 #1]  INFO -- : booted",
      "E, [2026-12-09T08:14:12.704916 #1] ERROR -- : #{RID} PaymentGateway::TimeoutError (gateway did not answer within 1000ms: POST /v2/charges idempotency_key=ord-48213-1 attempt=3/3):",
      RID,
      "#{RID} app/services/payment_gateway/client.rb:88:in 'PaymentGateway::Client#post'",
      "#{RID} app/services/payment_gateway/client.rb:41:in 'PaymentGateway::Client#charge'",
      "#{RID} app/services/payments/capture.rb:27:in 'block in Payments::Capture#call'",
      "#{RID} activerecord (8.0.1) lib/active_record/connection_adapters/abstract/transaction.rb:616:in 'ActiveRecord::ConnectionAdapters::TransactionManager#within_new_transaction'",
      "#{RID} app/services/payments/capture.rb:19:in 'Payments::Capture#call'",
      "#{RID} app/controllers/api/v1/payments_controller.rb:14:in 'Api::V1::PaymentsController#create'",
      "I, [2026-12-09T08:14:12.706102 #1]  INFO -- : #{RID} Completed 504 Gateway Timeout in 1043ms",
      "W, [2026-12-09T08:14:13.015532 #1]  WARN -- : Rack::Attack throttled",
      "E, [2026-12-09T08:14:14.100000 #1] ERROR -- : second boom"
    ]
  end

  # An editor of rows by cols over plugin.rb with the containers plugin and
  # one container, its logs open in a tab and holding the page, the cursor
  # on its first row.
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
    page = lines
    i = 0
    while i < page.length
      h.containers.push_line(ID, page[i])
      i += 1
    end
    h.wait
    h.type("gg")
    h
  end

  # The page of the log the tab shows.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::ContainerListener::LogPage
  def self.page(h)
    h.assembly.logs.page_of(h.buffer.id)
  end

  # Puts the cursor on the row of the source, offset rows below its first row.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> void
  def self.go(h, source, offset)
    h.type("gg")
    row = page(h).row_of(source) + offset
    h.type("#{row}j") if row > 0
    nil
  end

  # The text of the unnamed register, "" when it holds none.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.copied(h)
    entry = h.assembly.registers.unnamed
    entry.nil? ? "" : entry.text
  end

  # The source lines from first to last, joined by newlines.
  #: (Integer, Integer) -> String
  def self.record(first, last)
    page = lines
    out = []
    i = first
    while i <= last
      out << page[i]
      i += 1
    end
    out.join("\n")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_yank")

    # Scenario "y copies the record whole": on the first row of the error
    # record, inside its trace, on a row of a frame the wrap split where the
    # width wraps it, the register holds its 8 source lines exactly, a source line
    # to a line, and the message row says 8 lines copied, at every size.
    [[24, 80], [36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i)
      go(h, 1, 0)
      h.type("y")
      t.assert_equal(record(1, 8), copied(h), "y on the ERROR line copies its record at #{size[1]} columns")
      t.assert_equal(true, h.message_row.include?("8 lines copied"), "the message row says 8 lines copied at #{size[1]} columns")
      go(h, 6, 1)
      h.type("y")
      t.assert_equal([record(1, 8), true], [copied(h), page(h).source_at(h.cursor[0]) > 1], "y inside a trace copies the whole record, never rows at #{size[1]} columns")
    end

    # A record of one line is one line copied.
    h = opened(24, 80)
    go(h, 10, 0)
    h.type("y")
    t.assert_equal([lines[10], true], [copied(h), h.message_row.include?("1 line copied")], "y on a lone WARN line copies it and says 1 line copied")

    # The cursor stays where it was.
    h = opened(24, 80)
    go(h, 4, 0)
    row = h.cursor[0]
    h.type("y")
    t.assert_equal(row, h.cursor[0], "y leaves the cursor on its row")

    # Scenario "A filter keeps the record whole for y": under a filter the
    # copy is the same record.
    h = opened(24, 80)
    h.type("&Gateway<CR>")
    h.wait
    h.type("gg")
    h.type("y")
    t.assert_equal(record(1, 8), copied(h), "y inside a filter copies the whole record")

    # Scenario "Visual y yanks the selection": two rows selected with V are
    # the two rows of the buffer, as everywhere.
    h = opened(24, 80)
    h.type("Vjy")
    rows = h.buffer.lines
    t.assert_equal(rows[0].to_s + "\n" + rows[1].to_s, copied(h), "visual y yanks the selected rows as today")

    # Scenario "Outside the log tab y keeps its meaning": yy in a file
    # copies its line.
    h = opened(24, 80)
    h.type("gT")
    h.type("yy")
    t.assert_equal("puts 1", copied(h), "yy in a file copies its line")

    t.finish
  end
end

EditorContainersLogYankTest.main if __FILE__ == $0
