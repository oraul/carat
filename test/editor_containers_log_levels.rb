require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The levels of a container's log rows (containers, requirement "A log
# line's level has a mark and a tone"): the mark column holds a red cross
# on the first row of an ERROR or FATAL line and a yellow triangle on the
# first row of a WARN or WARNING line, nothing for INFO and DEBUG and the
# faint wrap mark on a continuation row, a line with no level word having
# the level of the line before it; the level word is bold red or yellow,
# dim for INFO and DEBUG, the run before it and a bracketed request id are
# dim, every other character keeps its tone, DEBUG text is not dimmed, and
# the cursor line covers every row of the cursor's line. Under option.icons
# ascii the marks are X, !, and >, and under NO_COLOR they are too, with no
# tone at all.
module EditorContainersLogLevelsTest
  ID = "0123456789ab"
  RID = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38]"
  WID = "[c41d8e02-1b6a-4f3e-9d27-80a5e6c1f4b9]"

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

  # Lines of every level, none wrapping at 117 cells.
  #: () -> Array[String]
  def self.levels
    [
      "I, [2026-12-09T08:14:07.402311 #1]  INFO -- : booted",
      "W, [2026-12-09T08:14:09.015532 #1]  WARN -- : #{WID} Rack::Attack throttled",
      "  app/middleware/attack.rb:21:in 'call'",
      "{\"time\":\"2026-12-09T08:14:13.020Z\",\"level\":\"WARN\",\"msg\":\"kafka publish retry\"}",
      "D, [2026-12-09T08:14:13.100000 #1] DEBUG -- : select 1",
      "FATAL out of memory",
      "level=error msg=boom"
    ]
  end

  # An editor of rows by cols over plugin.rb with the containers plugin and
  # one container, its logs open and holding the lines; no_color is the
  # terminal's NO_COLOR.
  #: (Carat::Domain::Config, Integer, Integer, Array[String], bool) -> Carat::Doubles::EditorHarness
  def self.with_lines(config, rows, cols, lines, no_color)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.terminal.no_color = no_color
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    i = 0
    while i < lines.length
      h.containers.push_line(ID, lines[i])
      i += 1
    end
    h.wait
    h
  end

  # The mark column of the record's rows, a first row of an ERROR line the
  # error mark, the last line's (INFO) a space, a continuation row the wrap
  # mark.
  #: (Integer, String, String) -> String
  def self.record_marks(width, error, wrap)
    out = +""
    lines = record
    i = 0
    while i < lines.length
      count = Carat::Domain::ContainerListener::LogWrap.rows(lines[i], width).length
      out << (i < lines.length - 1 ? error : " ")
      out << wrap * (count - 1)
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

  # The group of the cell without the cursor line's layer.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Integer
  def self.group(h, row, col)
    Carat::Domain::Highlight.base(h.frame.cell(row, col).hl)
  end

  # The groups of count cells of a row from col, as digits joined by commas.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> String
  def self.groups(h, row, col, count)
    out = []
    i = 0
    while i < count
      out << group(h, row, col + i).to_s
      i += 1
    end
    out.join(",")
  end

  # The same group repeated count times, as groups answers it.
  #: (Integer, Integer) -> String
  def self.same(id, count)
    ([id.to_s] * count).join(",")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_levels")
    defaults = Carat::Doubles::FixedConfig.defaults

    # Scenario "A level has its mark and tone": the mark column of the
    # record at the three sizes.
    t.cases([
      ["80x24: the cross, the wrap marks, and no mark on INFO", [24, 80, 20], record_marks(77, "✖", "↪")],
      ["120x36: the same marks on the same lines' first rows", [36, 120, 13], record_marks(117, "✖", "↪")],
      ["160x48: the same marks on the same lines' first rows", [48, 160, 12], record_marks(157, "✖", "↪")]
    ]) do |size|
      h = with_lines(defaults, size[0].to_i, size[1].to_i, record, false)
      column(h, 0, 2, size[2].to_i)
    end

    # The tones of the record at 80x24: the cross red, the run before ERROR
    # dim, ERROR bold red, the id dim across the wrap, the text kept.
    h = with_lines(defaults, 24, 80, record, false)
    t.assert_equal(Carat::Domain::Highlight::DIAGNOSTIC_ERROR, group(h, 2, 0), "the cross is red")
    t.assert_equal(Carat::Domain::Highlight::MARKUP_MARK, group(h, 3, 0), "the wrap mark is faint")
    t.assert_equal(same(Carat::Domain::Highlight::MARKUP_MINOR, 34) + "," + same(Carat::Domain::Highlight::NORMAL, 1) + "," + same(Carat::Domain::Highlight::MESSAGE_ERROR, 5), groups(h, 2, 2, 40), "the run before ERROR is dim, the space after it plain, and ERROR is bold red")
    t.assert_equal("ERROR", h.row(2)[37, 5], "ERROR stands at cols 37 to 41")
    t.assert_equal(same(Carat::Domain::Highlight::NORMAL, 2) + "," + same(Carat::Domain::Highlight::MARKUP_MINOR, 31), groups(h, 2, 46, 33), "the request id is dim from its start to the end of the row")
    t.assert_equal(same(Carat::Domain::Highlight::MARKUP_MINOR, 7) + "," + same(Carat::Domain::Highlight::NORMAL, 4), groups(h, 3, 2, 11), "the rest of the request id is dim on the next row, the text after it plain")
    t.assert_equal(same(Carat::Domain::Highlight::NORMAL, 20), groups(h, 4, 2, 20), "the text of a continuation row keeps its tone")

    # The INFO line is dim at its word and its prefix, and has no mark; the
    # cursor line covers every row of the cursor's line, from col 0 to the
    # last col, and no row above it.
    t.assert_equal([" ", Carat::Domain::Highlight::SIGN_COLUMN], [h.frame.cell(19, 0).char.to_s, group(h, 19, 0)], "an INFO line has no mark")
    t.assert_equal(same(Carat::Domain::Highlight::MARKUP_MINOR, 34) + "," + same(Carat::Domain::Highlight::NORMAL, 2) + "," + same(Carat::Domain::Highlight::MARKUP_MINOR, 4), groups(h, 19, 2, 40), "INFO and its prefix are dim")
    t.assert_equal([true, true, true, false, false], [h.frame.cell(19, 0).hl >= Carat::Domain::Highlight::CURSOR_LINE_LAYER, h.frame.cell(20, 40).hl >= Carat::Domain::Highlight::CURSOR_LINE_LAYER, h.frame.cell(21, 79).hl >= Carat::Domain::Highlight::CURSOR_LINE_LAYER, h.frame.cell(18, 0).hl >= Carat::Domain::Highlight::CURSOR_LINE_LAYER, h.frame.cell(18, 79).hl >= Carat::Domain::Highlight::CURSOR_LINE_LAYER], "the cursor line covers every row of its line")

    # Every level at 120x36: the first rows of lines 0 to 6 are rows 2 to 8.
    h = with_lines(defaults, 36, 120, levels, false)
    t.assert_equal(" ▲▲▲ ✖✖", column(h, 0, 2, 7), "a WARN line, its stack line, and a JSON WARN line have the triangle, FATAL and error the cross, INFO and DEBUG nothing")
    t.assert_equal([Carat::Domain::Highlight::DIAGNOSTIC_WARN, Carat::Domain::Highlight::DIAGNOSTIC_ERROR], [group(h, 3, 0), group(h, 7, 0)], "the triangle is yellow and the cross red")
    t.assert_equal(same(Carat::Domain::Highlight::MESSAGE_WARNING, 4), groups(h, 3, 38, 4), "WARN is yellow")
    t.assert_equal(same(Carat::Domain::Highlight::NORMAL, 2) + "," + same(Carat::Domain::Highlight::MARKUP_MINOR, 38), groups(h, 3, 46, 40), "the bracketed request id is dim")
    t.assert_equal(same(Carat::Domain::Highlight::NORMAL, 20), groups(h, 4, 2, 20), "a line with no level word of its own is drawn plain")
    json = levels[3]
    word = json.index("WARN").to_i
    t.assert_equal(same(Carat::Domain::Highlight::MARKUP_MINOR, word) + "," + same(Carat::Domain::Highlight::MESSAGE_WARNING, 4) + "," + same(Carat::Domain::Highlight::NORMAL, 2), groups(h, 5, 2, word + 6), "the JSON level word is yellow and the run before it dim")
    t.assert_equal(same(Carat::Domain::Highlight::MARKUP_MINOR, 34) + "," + same(Carat::Domain::Highlight::NORMAL, 1) + "," + same(Carat::Domain::Highlight::MARKUP_MINOR, 5) + "," + same(Carat::Domain::Highlight::NORMAL, 11), groups(h, 6, 2, 51), "DEBUG is dim and the text after it is not")
    t.assert_equal(same(Carat::Domain::Highlight::MESSAGE_ERROR, 5) + "," + same(Carat::Domain::Highlight::NORMAL, 4), groups(h, 7, 2, 9), "FATAL is bold red")
    t.assert_equal(same(Carat::Domain::Highlight::MARKUP_MINOR, 6) + "," + same(Carat::Domain::Highlight::MESSAGE_ERROR, 5) + "," + same(Carat::Domain::Highlight::NORMAL, 3), groups(h, 8, 2, 14), "a logfmt level word is bold red and the key before it dim")
    t.assert_equal(same(Carat::Domain::Highlight::MARKUP_MINOR, 34) + "," + same(Carat::Domain::Highlight::NORMAL, 2) + "," + same(Carat::Domain::Highlight::MARKUP_MINOR, 4), groups(h, 2, 2, 40), "INFO is dim")

    # A resize builds the rows again and the marks and tones follow them:
    # the id of the record's first line now fits its first row.
    h = with_lines(defaults, 24, 80, record, false)
    h.resize(24, 120)
    h.wait
    t.assert_equal(record_marks(117, "✖", "↪"), column(h, 0, 2, 13), "the marks follow a rebuild")
    t.assert_equal(same(Carat::Domain::Highlight::MARKUP_MINOR, 38), groups(h, 2, 48, 38), "the request id is whole on the first row after a rebuild")

    # Under option.icons ascii the marks are X, !, and >, the tones kept.
    h = with_lines(Carat::Doubles::FixedConfig.with_user("option.icons ascii\n"), 24, 80, record, false)
    t.assert_equal(record_marks(77, "X", ">"), column(h, 0, 2, 20), "under option.icons ascii the marks are X and >")
    t.assert_equal(Carat::Domain::Highlight::MESSAGE_ERROR, group(h, 2, 37), "the tones stay under option.icons ascii")
    h = with_lines(Carat::Doubles::FixedConfig.with_user("option.icons ascii\n"), 36, 120, levels, false)
    t.assert_equal(" !!! XX", column(h, 0, 2, 7), "the warn mark is ! in ASCII")

    # Under NO_COLOR the marks are the ASCII ones and no cell has a tone.
    h = with_lines(defaults, 24, 80, record, true)
    t.assert_equal(record_marks(77, "X", ">"), column(h, 0, 2, 20), "under NO_COLOR the marks are X and >")
    t.assert_equal(same(Carat::Domain::Highlight::NORMAL, 40), groups(h, 2, 2, 40), "under NO_COLOR no cell has a tone")
    h = with_lines(defaults, 36, 120, levels, true)
    t.assert_equal(" !!! XX", column(h, 0, 2, 7), "under NO_COLOR the warn mark is !")

    # The split keeps the marks at the window's x: 59 columns at 120, from col 61.
    h = with_lines(Carat::Doubles::FixedConfig.with_user("plugin.containers.logs split\n"), 36, 120, record, false)
    t.assert_equal(record_marks(56, "✖", "↪"), column(h, 61, 1, record_marks(56, "✖", "↪").length), "the split draws the marks at the window's x")

    t.finish
  end
end

EditorContainersLogLevelsTest.main if __FILE__ == $0
