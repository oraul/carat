require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The jumps of a container's log tab between errors and warnings
# (containers, requirement "The level jumps move between records"): ]e and
# [e move to the first row of the next and the previous ERROR or FATAL
# record, ]w and [w the same for WARN or WARNING, a count takes the
# count-th, each is a motion so it pauses the follow, at either end the
# cursor stays and the message row says no more errors (or no more
# warnings), and inside a filter they walk the shown records only.
module EditorContainersLogJumpsTest
  ID = "0123456789ab"
  RID = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38]"

  # The page: an INFO line, the council's error record of 9 lines (source 1
  # is its ERROR line and source 9 its closing INFO line), a WARN line
  # (source 10), and a second ERROR line (source 11).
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

  # Whether the cursor is on the first row of the source, col 0.
  #: (Carat::Doubles::EditorHarness, Integer) -> bool
  def self.on?(h, source)
    h.cursor[0] == page(h).row_of(source) && h.cursor[1] == 0
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_jumps")

    # Scenario "The jumps walk the errors and the warnings": at 80x24, from
    # the first row, ]e lands on the first error's first row, ]e on the
    # second's, ]e says no more errors and stays, [w lands on the WARN line,
    # [e on the first error.
    h = opened(24, 80)
    t.assert_equal([0, 0], [h.cursor[0], h.cursor[1]], "the cursor starts on the first row")
    h.type("]e")
    t.assert_equal([true, true], [on?(h, 1), page(h).row_of(1) > 0], "]e lands on the first row of the first error")
    h.type("]e")
    t.assert_equal(true, on?(h, 11), "]e lands on the first row of the next error, past the trace and the INFO line")
    h.type("]e")
    t.assert_equal([true, true], [on?(h, 11), h.message_row.include?("no more errors")], "]e at the last error says no more errors and stays")
    h.type("[w")
    t.assert_equal(true, on?(h, 10), "[w lands on the WARN line")
    h.type("[e")
    t.assert_equal(true, on?(h, 1), "[e lands on the first error")
    h.type("[e")
    t.assert_equal([true, true], [on?(h, 1), h.message_row.include?("no more errors")], "[e at the first error says no more errors and stays")
    h.type("]w")
    t.assert_equal(true, on?(h, 10), "]w lands on the WARN line")
    h.type("]w")
    t.assert_equal([true, true], [on?(h, 10), h.message_row.include?("no more warnings")], "]w at the last warning says no more warnings and stays")
    h = opened(24, 80)
    h.type("]w[w")
    t.assert_equal([true, true], [on?(h, 10), h.message_row.include?("no more warnings")], "[w at the first warning says no more warnings and stays")

    # A jump from a row inside a record's trace goes past the record, and
    # back goes before it.
    h = opened(24, 80)
    h.type("]e")
    h.type("3j")
    t.assert_equal(true, page(h).source_at(h.cursor[0]) < 11 && page(h).source_at(h.cursor[0]) >= 1, "the cursor is inside the error record")
    h.type("[e")
    t.assert_equal([true, true], [page(h).source_at(h.cursor[0]) < 11, h.message_row.include?("no more errors")], "[e from inside the first record has no error before it")
    h.type("]e")
    t.assert_equal(true, on?(h, 11), "]e from inside a trace lands on the next error")

    # A count takes the count-th record; one past the last lands on it.
    h = opened(24, 80)
    h.type("2]e")
    t.assert_equal(true, on?(h, 11), "2]e lands on the second error")
    h = opened(24, 80)
    h.type("5]e")
    t.assert_equal([true, false], [on?(h, 11), h.message_row.include?("no more")], "a count past the last error lands on it and says nothing")
    h.type("2[e")
    t.assert_equal(true, on?(h, 1), "2[e from the last error lands on the first")

    # Scenario "A jump pauses the follow": a motion moves off the last row,
    # so the head row reads paused.
    h = opened(24, 80)
    h.type("G")
    t.assert_equal("following", h.assembly.logs.head_of(h.buffer.id).follow, "G follows")
    h.type("[w")
    t.assert_equal([true, "paused"], [on?(h, 10), h.assembly.logs.head_of(h.buffer.id).follow], "[w pauses the follow")

    # Scenario "The jumps walk the shown records of a filter": a filter
    # that shows only the first error has no error after it and no warning,
    # and one that shows only the second has no error before it.
    h = opened(24, 80)
    h.type("&idempotency<CR>")
    h.wait
    h.type("gg")
    t.assert_equal(true, page(h).source_shown?(1) && !page(h).source_shown?(11), "the filter shows the first error and hides the second")
    h.type("]e")
    t.assert_equal([0, true], [h.cursor[0], h.message_row.include?("no more errors")], "]e inside the filter does not reach a hidden error")
    h = opened(24, 80)
    h.type("&idempotency<CR>")
    h.wait
    h.type("gg]w")
    t.assert_equal([0, true], [h.cursor[0], h.message_row.include?("no more warnings")], "]w inside the filter does not reach a hidden warning")
    h = opened(24, 80)
    h.type("&second<CR>")
    h.wait
    h.type("[e")
    t.assert_equal([0, true], [h.cursor[0], h.message_row.include?("no more errors")], "[e inside the filter does not reach a hidden error")

    # Outside the log tab the keys keep their meaning: none in a file.
    h = opened(24, 80)
    h.type("gT")
    h.type("]e")
    t.assert_equal([Carat::Domain::Mode::NORMAL, 0], [h.mode, h.cursor[0]], "]e in a file moves nothing")

    # The other sizes: the jump lands on the same source lines.
    [[36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i)
      h.type("]e]e")
      t.assert_equal(true, on?(h, 11), "]e twice lands on the second error at #{size[1]} columns")
      h.type("[e")
      t.assert_equal(true, on?(h, 1), "[e lands on the first error at #{size[1]} columns")
    end

    t.finish
  end
end

EditorContainersLogJumpsTest.main if __FILE__ == $0
