require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The paging of a container's log view (containers, requirement "The log
# view follows the tail and pauses on motion"): <C-d> and <C-u> move half
# the log rows (10 rows at 80x24, 16 at 120x36, 22 at 160x48), a log view
# keeping no scrolloff so the cursor moves exactly that far, <C-u> pausing
# the follow and a <C-d> that lands on the last row following again; a trim
# of 1000 source lines while the view is paused moves the cursor and the
# view up by the rows dropped, so the text under the cursor stays.
module EditorContainersLogPagingTest
  ID = "0123456789ab"

  # An editor of rows by cols over plugin.rb with the containers plugin and
  # one container, its logs open in a tab holding the lines l1 to l<count>.
  #: (Integer, Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.opened(rows, cols, count)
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
    push(h, 1, count)
    h
  end

  # Pushes the lines l<from> to l<to> and lets the editor take them.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> void
  def self.push(h, from, to)
    i = from
    while i <= to
      h.containers.push_line(ID, "l#{i}")
      i += 1
    end
    h.wait
  end

  # The follow state of the head row, up to the blanks that part it from
  # the keys at the right.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.follow_text(h)
    h.row(1)[22, 20].split("  ")[0].to_s.strip
  end

  # The screen row of the cursor in the log tab.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.cursor_row(h)
    2 + h.cursor[0] - h.state.window.top
  end

  # What the keys do to a log of 100 lines at the size: the cursor row of
  # the buffer after <C-u> from the last row, its screen row, the follow
  # state, then after <C-d> from there, then <C-d> from the first row.
  #: (Integer, Integer) -> String
  def self.paged(rows, cols)
    h = opened(rows, cols, 100)
    h.type("<C-u>")
    out = h.cursor[0].to_s + "," + cursor_row(h).to_s + "," + follow_text(h)
    h.type("<C-d>")
    out += "|" + h.cursor[0].to_s + "," + follow_text(h)
    h.type("gg<C-d>")
    out + "|" + h.cursor[0].to_s + "," + follow_text(h)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_paging")

    # Scenario "The view follows while the cursor is on the last row": the
    # scroll keys move half the log rows.
    t.table([
      ["80x24: 10 rows", [24, 80], "89,21,paused|99,following|10,paused"],
      ["120x36: 16 rows", [36, 120], "83,33,paused|99,following|16,paused"],
      ["160x48: 22 rows", [48, 160], "77,45,paused|99,following|22,paused"]
    ]) do |size|
      paged(size[0].to_i, size[1].to_i)
    end

    # A trim of the oldest 1000 source lines while paused: the cursor and the
    # view move up by the rows dropped, the text under the cursor and its
    # screen row stay.
    h = opened(24, 80, 10000)
    h.type("5000G")
    before = cursor_row(h)
    push(h, 10001, 10001)
    t.assert_equal([3999, "l5000", before, "paused · 1 new"], [h.cursor[0], h.lines[h.cursor[0]], cursor_row(h), follow_text(h)], "a trim of 1000 rows moves a paused cursor up 1000 and the text under it stays")
    t.assert_equal([9001, "l1001", "l10001"], [h.lines.length, h.lines[0], h.lines[h.lines.length - 1]], "the buffer holds the 9001 rows left")

    # A cursor inside the dropped rows goes to the first row.
    h = opened(24, 80, 10000)
    h.type("gg")
    push(h, 10001, 10001)
    t.assert_equal([0, 0, "l1001"], [h.cursor[0], h.state.window.top, h.lines[0]], "a cursor in the trimmed rows goes to the first row with the view")

    # A followed view stays on the last row through a trim.
    h = opened(24, 80, 10000)
    push(h, 10001, 10001)
    t.assert_equal([9000, "l10001", "following"], [h.cursor[0], h.lines[h.cursor[0]], follow_text(h)], "a followed view stays on the last row")

    t.finish
  end
end

EditorContainersLogPagingTest.main if __FILE__ == $0
