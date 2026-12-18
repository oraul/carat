require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The rebuild of a container's log rows (containers, requirement "Every log
# line wraps with the faint wrap mark"): the whole editor over MemoryFiles
# and ManualAsync, the rows wrapped again for the new text width as one
# task 0.15 seconds after the last resize, a newer resize cancelling the
# older task, a resize back to the built width cancelling the pending one,
# a key starting none, a view left cancelling its task, and the cursor on
# the same source line.
module EditorContainersLogRebuildTest
  ID = "0123456789ab"
  RID = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38]"
  LABEL = "rebuild log view"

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

  # An 80x24 editor over plugin.rb with the containers plugin and one
  # container, its logs open in a tab holding the record.
  #: () -> Carat::Doubles::EditorHarness
  def self.session
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 24, cols: 80, plugins: [Carat::Plugins::Containers::Plugin.new])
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

  # How many tasks the port holds that rebuild a log view.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.rebuilds(h)
    list = h.tasks.running
    held = 0
    i = 0
    while i < list.length
      held += 1 if list[i].task_label == LABEL
      i += 1
    end
    held
  end

  # The widest row of the current buffer in cells.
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

  # The rows of the logs buffer after a key, a resize to 120 columns, and
  # the task: whether the row under the cursor starts with the prefix, which
  # is the first row of the source line the cursor was on, at its first
  # column.
  #: (String, String) -> bool
  def self.cursor_after(keys, prefix)
    h = session
    h.type(keys)
    h.resize(24, 120)
    h.wait
    h.lines[h.cursor[0]].start_with?(prefix) && h.cursor[1] == 0
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_rebuild")

    # Scenario "A resize rebuilds the rows": a resize submits one task and
    # leaves the old rows, a newer one cancels the older, and the rows are
    # then wrapped at the second width with every character kept.
    h = session
    before = h.buffer.lines.dup
    all = record.join("")
    sent = h.tasks.submitted
    h.resize(24, 120)
    t.assert_equal([1, before], [rebuilds(h), h.buffer.lines], "a resize submits one rebuild and leaves the old rows")
    h.resize(24, 100)
    t.assert_equal([1, 2], [rebuilds(h), h.tasks.submitted - sent], "a newer resize cancels the older task")
    h.wait
    t.assert_equal([0, true, true], [rebuilds(h), widest(h) <= 97, h.buffer.lines.length < 20], "the rows are wrapped at the second width, 97 cells")
    t.assert_equal(all, h.buffer.lines.join(""), "every character is still in the rows")
    h.containers.push_line(ID, "late line")
    h.wait
    t.assert_equal("late line", h.buffer.lines.last, "a line arriving after the rebuild is wrapped at the new width")

    # A resize back to the width the rows hold leaves nothing to do.
    h = session
    h.resize(24, 60)
    h.resize(24, 80)
    t.assert_equal(0, rebuilds(h), "a resize back to the built width cancels the pending task")

    # A key rebuilds nothing.
    h = session
    h.type("jjkkGgg")
    t.assert_equal(0, rebuilds(h), "no keystroke submits a rebuild")

    # Leaving the view while its task waits cancels the task.
    # Scenario "A resize rebuilds the rows": a view that no window shows
    # any more has no task.
    h = session
    h.resize(24, 60)
    h.type("q")
    h.redraw
    t.assert_equal(0, rebuilds(h), "closing the tab cancels its rebuild")

    # Scenario "The cursor keeps its line": the cursor is on the first row
    # of the source line it was on, at its first column.
    t.cases([
      ["the cursor on the INFO line's first row stays on its first row", ["Gk", "I, [2026-12-09T08:14:12.706102"], true],
      ["the cursor on a continuation row goes to the first row of its line", ["6G", RID + " app/services/payment_gateway/client.rb:88"], true],
      ["the cursor on the first row stays on the first", ["gg", "E, [2026-12-09T08:14:12.704916"], true]
    ]) do |input|
      cursor_after(input[0].to_s, input[1].to_s)
    end

    # A cursor on the last row is followed: it stays on the last row, which
    # is a continuation row of the INFO line at the new width.
    h = session
    h.type("G")
    h.resize(24, 120)
    h.wait
    t.assert_equal(h.lines.length - 1, h.cursor[0], "the cursor on the last row stays on the last row")

    t.finish
  end
end

EditorContainersLogRebuildTest.main if __FILE__ == $0
