require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The open keys of a container's log tab (containers, requirement "The open
# keys open the code a log line names"): enter and gF open the file at the
# line of the path:line under the cursor, else the first path:line of the
# cursor's source line (a place a wrap split over rows is read whole), in a
# new tab with the cursor on the line's first non-blank; the log tab stays,
# gT comes back to it, and its follow goes on.
module EditorContainersLogOpenTest
  ID = "0123456789ab"
  RID = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38]"
  CLIENT = "app/services/payment_gateway/client.rb"

  # The page: the council's error record (sources 1 to 9), then a line with
  # two places (source 10) and a line with none (source 11).
  #: () -> Array[String]
  def self.lines
    [
      "I, [2026-12-09T08:14:07.402311 #1]  INFO -- : booted",
      "E, [2026-12-09T08:14:12.704916 #1] ERROR -- : #{RID} PaymentGateway::TimeoutError (gateway did not answer within 1000ms: POST /v2/charges idempotency_key=ord-48213-1 attempt=3/3):",
      RID,
      "#{RID} #{CLIENT}:88:in 'PaymentGateway::Client#post'",
      "#{RID} #{CLIENT}:41:in 'PaymentGateway::Client#charge'",
      "#{RID} app/services/payments/capture.rb:27:in 'block in Payments::Capture#call'",
      "#{RID} activerecord (8.0.1) lib/active_record/connection_adapters/abstract/transaction.rb:616:in 'ActiveRecord::ConnectionAdapters::TransactionManager#within_new_transaction'",
      "#{RID} app/services/payments/capture.rb:19:in 'Payments::Capture#call'",
      "#{RID} app/controllers/api/v1/payments_controller.rb:14:in 'Api::V1::PaymentsController#create'",
      "I, [2026-12-09T08:14:12.706102 #1]  INFO -- : #{RID} Completed 504 Gateway Timeout in 1043ms",
      "W, [2026-12-09T08:14:13.015532 #1]  WARN -- : from lib/a.rb:3 and lib/b.rb:9 then done",
      "I, [2026-12-09T08:14:14.100000 #1]  INFO -- : nothing to open here"
    ]
  end

  # The text of a project file of count lines, each indented two cells.
  #: (Integer) -> String
  def self.code(count)
    text = +""
    i = 1
    while i <= count
      text << "  code #{i}\n"
      i += 1
    end
    text
  end

  # An editor of rows by cols over plugin.rb with the containers plugin and
  # one container, its logs open in a tab and holding the page, the cursor
  # on its first row, and a project of four files.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.opened(rows, cols)
    session(rows, cols, Carat::Doubles::FixedConfig.defaults)
  end

  # The same under the config.
  #: (Integer, Integer, Carat::Domain::Config) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, config)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    files.put(CLIENT, code(100))
    files.put("lib/a.rb", code(10))
    files.put("lib/b.rb", code(10))
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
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

  # Puts the cursor on the row of the source, offset rows below its first
  # row and at col.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> void
  def self.go(h, source, offset, col)
    h.type("gg")
    row = page(h).row_of(source) + offset
    h.type("#{row}j") if row > 0
    h.type("#{col}l") if col > 0
    nil
  end

  # What the editor shows after the key: [tab count, tab index, the file's
  # path, the cursor row, the cursor col].
  #: (Carat::Doubles::EditorHarness) -> Array[untyped] # a row of cells of several types
  def self.shown(h)
    [h.tab_count, h.tab_index, h.buffer.path_text, h.cursor[0], h.cursor[1]]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_open")

    # Scenario "Enter and gF open the file at the line": from the first row of
    # the frame's source line and from its continuation row at 80x24, in a
    # new tab, the cursor on the first non-blank of line 88; gT comes back to
    # the log tab.
    ["<CR>", "gF"].each do |key|
      [0, 1].each do |offset|
        h = opened(24, 80)
        go(h, 3, offset, 0)
        t.assert_equal([3, offset], [page(h).source_at(h.cursor[0]), offset], "the cursor is on row #{offset} of the frame's source line")
        t.assert_equal(true, offset == 0 || page(h).continued?(h.cursor[0]), "the second row of the frame's line continues it")
        h.type(key)
        t.assert_equal([1, 1, CLIENT, 87, 2], shown(h), "#{key} on row #{offset} of the frame opens line 88 in a new tab")
        h.type("gT")
        t.assert_equal([1, 1, true], [h.tab_count, h.tab_index, h.buffer.logged], "gT comes back to the log tab after #{key} on row #{offset}")
      end
    end

    # Scenario "The token under the cursor is read first": the second place
    # of a line with two, the first by default, and the first place of the
    # line from a cell that is no place.
    ["<CR>", "gF"].each do |key|
      h = opened(24, 80)
      go(h, 10, 0, 0)
      row = h.buffer.line(h.cursor[0])
      t.assert_equal(true, row.include?("lib/b.rb"), "the second place is on the first row of its line")
      h.type("#{row.index("lib/b.rb").to_i}l")
      h.type(key)
      t.assert_equal([1, "lib/b.rb", 8, 2], [h.tab_count, h.buffer.path_text, h.cursor[0], h.cursor[1]], "#{key} on the second place opens it")
      h = opened(24, 80)
      go(h, 10, 0, 0)
      h.type(key)
      t.assert_equal([1, "lib/a.rb", 2, 2], [h.tab_count, h.buffer.path_text, h.cursor[0], h.cursor[1]], "#{key} on a cell that is no place opens the first place of the line")
      h = opened(24, 80)
      go(h, 4, 0, 0)
      h.type(key)
      t.assert_equal([CLIENT, 40], [h.buffer.path_text, h.cursor[0]], "#{key} on the next frame opens its own line 41")
    end

    # Scenario "The log goes on while the file shows": a line that arrives
    # while the file shows is in the page when gT comes back.
    h = opened(24, 80)
    go(h, 3, 0, 0)
    before = page(h).source_count
    h.type("<CR>")
    h.containers.push_line(ID, "I, [2026-12-09T08:14:15.000000 #1]  INFO -- : still following")
    h.wait
    h.type("gT")
    t.assert_equal([before + 1, 1], [page(h).source_count, h.tab_index], "the log goes on while the file shows")

    # Under option.gt tabpages the log is a tab page and the file opens in a
    # tab page after it; gT comes back to the log.
    h = session(24, 80, Carat::Doubles::FixedConfig.with("option.gt tabpages\n"))
    go(h, 3, 0, 0)
    t.assert_equal([2, 2], [h.tab_count, h.tab_index], "the log is the second tab page under option.gt tabpages")
    h.type("<CR>")
    t.assert_equal([3, 3, CLIENT, 87], [h.tab_count, h.tab_index, h.buffer.path_text, h.cursor[0]], "enter opens line 88 in a tab page of its own")
    h.type("gT")
    t.assert_equal([3, 2, true], [h.tab_count, h.tab_index, h.buffer.logged], "gT comes back to the log tab page")

    # The other sizes open the same line.
    [[36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i)
      go(h, 3, 0, 0)
      h.type("<CR>")
      t.assert_equal([1, CLIENT, 87], [h.tab_count, h.buffer.path_text, h.cursor[0]], "enter opens line 88 at #{size[1]} columns")
    end

    t.finish
  end
end

EditorContainersLogOpenTest.main if __FILE__ == $0
