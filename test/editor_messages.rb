require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module EditorMessagesTest
  D = Carat::Domain
  H = D::Highlight

  #: (bool) -> Carat::Doubles::EditorHarness
  def self.editor(plain)
    files = Carat::Doubles::MemoryFiles.new
    text = +""
    i = 1
    while i <= 30
      text << "line #{i} of the file\n"
      i += 1
    end
    files.put("a.txt", text)
    files.put("b.txt", "other\n")
    h = Carat::Doubles::EditorHarness.default(files, 12, 60)
    h.terminal.no_color = plain
    h.open("a.txt")
    h.state.message_history.clear
    h
  end

  # The message row after typing keys into a fresh editor.
  #: (untyped) -> String # a table value is mixed
  def self.after(keys)
    h = editor(false)
    h.type(keys.to_s)
    h.message_row.strip
  end

  # The lines of the listing above the message row after typing keys.
  #: (String) -> Array[String]
  def self.listed(keys)
    h = editor(false)
    h.type(keys.to_s)
    listed_of(h)
  end

  # The lines of the listing above the message row of a harness.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.listed_of(h)
    out = []
    r = 0
    while r < 12
      row = h.row(r)
      out << row.strip if row.strip.start_with?("E") || row.strip.start_with?("Press")
      r += 1
    end
    out
  end

  #: (Carat::Doubles::EditorHarness, String, Integer) -> Carat::Domain::Frame
  def self.notify(h, text, level)
    h.assembly.notices.add(text.to_s, level.to_i, h.clock.now)
    h.redraw
  end

  # The count of rows of 0 to 10 that start a notice in the frame's right
  # border: its top corner or the tee that joins it to the one above.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.boxes(h)
    count = 0
    r = 0
    while r < 11
      code = h.frame.code_at(r, 58)
      count += 1 if code == 0x256E || code == 0x2524
      r += 1
    end
    count
  end

  # An editor whose two servers, ruby-lsp for a.rb and docker-langserver
  # for the Dockerfile it then shows, answered initialize.
  #: () -> Carat::Doubles::EditorHarness
  def self.serving
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.rb", "x = 1\n")
    files.put("Dockerfile", "FROM scratch\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\nlanguage.dockerfile.lsp docker-langserver\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 10, cols: 60, plugins: [])
    h.processes.install("ruby-lsp")
    h.processes.install("docker-langserver")
    init = "{\"jsonrpc\":\"2.0\",\"id\":1,\"result\":{\"capabilities\":{},\"serverInfo\":{\"name\":\"server\"}}}"
    h.open("a.rb")
    h.wait
    h.messages.body(1, init)
    h.wait
    h.type(":e Dockerfile<CR>")
    h.wait
    h.messages.body(2, init)
    h.wait
    h
  end

  # A work-done progress begin from the server with the handle.
  #: (Carat::Doubles::EditorHarness, Integer, String, Integer) -> Carat::Domain::Frame
  def self.began(h, handle, title, percent)
    value = { "kind" => "begin", "title" => title.to_s, "percentage" => percent.to_i }
    h.messages.body(handle.to_i, Carat::Json.generate({ "jsonrpc" => "2.0", "method" => "$/progress", "params" => { "token" => "t", "value" => value } }))
    h.wait
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_messages")

    # The bar follows the current buffer's server: another server's
    # progress report changes neither the title nor the percent.
    h = serving
    began(h, 2, "Docker work", 40)
    slots = h.assembly.status_slots
    t.assert_equal(["Docker work", 40], [slots.progress_label, slots.progress_percent], "the progress of the server the bar follows shows its title and percent")
    began(h, 1, "Ruby work", 90)
    t.assert_equal(["Docker work", 40], [slots.progress_label, slots.progress_percent], "the progress of another server does not relabel the bar")

    # Scenario: The wrap message of a search is kept.
    # Rows are [label, keys, message row].
    t.table([
      ["an error is kept after the next key", ":foo<CR>l:messages<CR>", "E492: Not an editor command: foo"],
      ["the abbreviation", ":foo<CR>l:mes<CR>", "E492: Not an editor command: foo"],
      ["a listing is not kept", ":registers<CR><CR>:messages<CR>", ""],
      ["no history shows nothing", ":messages<CR>", ""],
      ["clear empties the history", ":foo<CR>:messages clear<CR>:messages<CR>", ""],
      ["another argument is refused", ":messages all<CR>", "✖ E474: Invalid argument"],
      ["the output of :messages is not kept", ":foo<CR>:messages<CR>:messages<CR>", "E492: Not an editor command: foo"],
      ["the echo of n is not kept", "/line 2<CR>n:messages<CR>", ""],
      ["the echo of N is not kept", "3G/line 2<CR>N:messages<CR>", ""],
      ["the echo of * is not kept", "*:messages<CR>", ""],
      ["the echo of # is not kept", "5G#:messages<CR>", ""],
      ["the echo of a ? search is not kept", "5G?line 2<CR>:messages<CR>", ""],
      ["a wrap message is kept", "G/line 1 of<CR>:messages<CR>", "search hit BOTTOM, continuing at TOP"],
      ["a search that finds nothing is kept", "/nothing<CR>:messages<CR>", "E486: Pattern not found: nothing"]
    ]) do |keys|
      after(keys)
    end

    # Scenario: The echo of a search is not kept.
    h = editor(false)
    h.type("/line 2<CR>n")
    t.assert_equal("/line 2", h.message_row.strip, "n shows the pattern it searched for")

    # Scenario: The refusal of a quit over an unsaved buffer is kept whole.
    h = editor(false)
    h.type("x:e b.txt<CR>:qa<CR>:messages<CR>")
    t.assert_equal(["E37: No write since last change", "E162: No write since last change for buffer \"a.txt\"", "Press ENTER or type command to continue"], listed_of(h), "the two lines of the refusal are in the history, whole")

    t.assert_equal(["E492: Not an editor command: foo", "E492: Not an editor command: bar", "Press ENTER or type command to continue"], listed(":foo<CR>:bar<CR>:mes<CR>"), "several entries are listed in order with the hit-enter prompt")
    h = editor(false)
    h.type(":messages all<CR>")
    t.assert_equal(H::DIAGNOSTIC_ERROR, h.frame.hl_at(11, 1), "the refusal is an error")

    # Scenario: A warning shows at the top right of a 60-column screen.
    h = editor(false)
    notify(h, "disk almost full", D::MessageHistory::WARNING)
    t.assert_equal(["╭ ▲ ───────────────╮", "│ disk almost full │", "╰──────────────────╯"], [h.row(0)[39, 20], h.row(1)[39, 20], h.row(2)[39, 20]], "a warning box ends one column before the right edge")
    t.assert_equal([59, "line 2 of the fi"], [h.row(1).rstrip.length, h.row(1)[6, 16]], "the last column and the window beside the box are kept")
    t.assert_equal([H::FLOAT_BORDER, H::DIAGNOSTIC_WARN + H::FLOAT_LAYER, H::DIAGNOSTIC_WARN + H::FLOAT_LAYER, H::NORMAL_FLOAT], [h.frame.hl_at(0, 39), h.frame.hl_at(0, 40), h.frame.hl_at(0, 41), h.frame.hl_at(1, 41)], "the border, the glyph in its severity's group on FLOAT, the text in NormalFloat")
    t.assert_equal(0, h.state.message_history.to_s.index("disk almost full"), "a notification is kept in the history")

    # Keys go on under a notification, and the screen equals a full repaint.
    h.type("jjlh")
    t.assert_equal([2, 0, "│ disk almost full │"], [h.cursor[0], h.cursor[1], h.row(1)[39, 20]], "keys move the cursor and the box stays")
    h.type("<C-e><C-e>")
    t.assert_equal("│ disk almost full │", h.row(1)[39, 20], "a scroll under the box keeps it drawn")

    # Expiry by severity.
    h = editor(false)
    notify(h, "an info", D::MessageHistory::INFO)
    notify(h, "a warning", D::MessageHistory::WARNING)
    notify(h, "an error", D::MessageHistory::ERROR)
    counts = [boxes(h)]
    h.clock.advance(4.0)
    h.wait
    counts << boxes(h)
    h.clock.advance(1.75)
    h.wait
    counts << boxes(h)
    h.clock.advance(2.75)
    h.wait
    counts << boxes(h)
    t.assert_equal([3, 2, 1, 0], counts, "three boxes, two after 4 seconds, one after 6, none after 9")
    t.assert_equal("line 1 of the file", h.row(0)[6, 18], "the rows under a box that left show the window again")

    h = editor(false)
    i = 1
    while i <= 4
      notify(h, "note #{i}", D::MessageHistory::INFO)
      i += 1
    end
    t.assert_equal([3, false, true], [boxes(h), h.screen.join("\n").include?("note 1"), h.screen.join("\n").include?("note 4")], "a fourth replaces the oldest")

    # Plain under NO_COLOR.
    h = editor(true)
    notify(h, "bundle failed", D::MessageHistory::ERROR)
    t.assert_equal(["+ X ------------+", "| bundle failed |", "+---------------+"], [h.row(0)[42, 17], h.row(1)[42, 17], h.row(2)[42, 17]], "a plain box in ASCII, its text and four wide")
    t.assert_equal([H::NORMAL, H::NORMAL, H::NORMAL], [h.frame.hl_at(0, 42), h.frame.hl_at(0, 44), h.frame.hl_at(1, 44)], "a plain box is all in Normal")

    # A short text keeps the frame at its text and four, so the glyph is whole.
    h = editor(false)
    notify(h, "slow", D::MessageHistory::WARNING)
    notify(h, "ok", D::MessageHistory::ERROR)
    t.assert_equal(["╭ ▲ ───╮", "│ slow │"], [h.row(0)[51, 8], h.row(1)[51, 8]], "a short warning draws its whole glyph")
    t.assert_equal(["├ ✖ ───┤", "│ ok   │"], [h.row(2)[51, 8], h.row(3)[51, 8]], "a short error joins the frame with its whole glyph")

    # Scenarios: The command line and the search prompt, A message and an error, and Message replaces nothing (the E37 row is in adapters_frame_presenter.rb): each reads from column 1, column 0 stays blank.
    # Scenario "Command-line text starts on column 1": the prompt, the typed text, a message, an error's
    # glyph, and a message's info glyph start on col 1, col 0 left to fills, and the cursor follows.
    h = editor(false)
    h.type(":set nu")
    t.assert_equal([" :set nu", 8], [h.row(11).rstrip, h.frame.cursor_col], "the command line's prompt starts on col 1 and the cursor stands after the typed text")
    h = editor(false)
    h.type("/line")
    t.assert_equal([" /line", 6], [h.row(11).rstrip, h.frame.cursor_col], "the search prompt starts on col 1")
    h = editor(false)
    h.type("/line 2<CR>n")
    t.assert_equal([" /line 2", H::MESSAGE_DIM], [h.row(11).rstrip, h.frame.hl_at(11, 1)], "a message starts on col 1")
    h = editor(false)
    h.type(":foo<CR>")
    t.assert_equal([" ✖ E492: Not an editor command: foo", H::DIAGNOSTIC_ERROR, H::MESSAGE_ERROR], [h.row(11).rstrip, h.frame.hl_at(11, 1), h.frame.hl_at(11, 3)], "an error's glyph starts on col 1")
    h = editor(false)
    h.state.show("\u25C6 Hello, Ada!", false)
    h.redraw
    t.assert_equal([" \u25C6 Hello, Ada!", " "], [h.row(11).rstrip, h.row(11)[0, 1]], "a message's info glyph starts on col 1, col 0 stays blank")

    t.finish
  end
end

EditorMessagesTest.main if __FILE__ == $0
