require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The followed tail of a container's log view (containers, requirement "The
# log view follows the tail and pauses on motion"): the view opens at the
# end with the cursor on the last row, a line arriving moves the cursor of
# a window that was on the last row to the new last row, and the view is
# anchored to the bottom, the last row on rows - 3 with every log row above
# it filled and never a blank row under the tail; a page shorter than the
# window starts on row 2; a cursor that is not on the last row stays where
# it is while lines arrive; a resize keeps a followed view on its last row.
module EditorContainersLogFollowTest
  ID = "0123456789ab"

  # An editor of rows by cols over plugin.rb with the containers plugin and
  # one container, its logs open in a tab with no line yet.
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

  # The screen row of the cursor in the log tab: the first log row, 2, and
  # the cursor's row less the window's first shown row.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.cursor_row(h)
    2 + h.cursor[0] - h.state.window.top
  end

  # The text of the log rows from row 2 to row last, trailing blanks cut,
  # joined by a bar.
  #: (Carat::Doubles::EditorHarness, Integer) -> String
  def self.shown(h, last)
    out = ""
    r = 2
    while r <= last
      out += "|" unless r == 2
      out += h.row(r).rstrip
      r += 1
    end
    out
  end

  # The cursor's screen row, the text on the last row and on row 2, and
  # whether a row of the window holds no text, for a page of 100 lines at
  # the size.
  #: (Integer, Integer) -> String
  def self.anchored(rows, cols)
    h = opened(rows, cols)
    push(h, 1, 100)
    last = rows - 3
    blank = false
    r = 2
    while r <= last
      blank = true if h.row(r).strip.empty?
      r += 1
    end
    cursor_row(h).to_s + "|" + h.row(last).rstrip + "|" + h.row(2).rstrip + "|" + blank.to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_follow")

    # Scenario "The view follows while the cursor is on the last row": the
    # view is anchored to the bottom at every size.
    t.table([
      ["80x24: the last row on 21, 20 rows above filled", [24, 80], "21|  l100|  l81|false"],
      ["120x36: the last row on 33", [36, 120], "33|  l100|  l69|false"],
      ["160x48: the last row on 45", [48, 160], "45|  l100|  l57|false"]
    ]) do |size|
      anchored(size[0].to_i, size[1].to_i)
    end

    # The view opens at the end: the first line replaces the empty row and
    # the cursor is on it, following.
    h = opened(24, 80)
    t.assert_equal([0, 0], h.cursor, "the cursor is on the only row of the empty log")
    push(h, 1, 1)
    t.assert_equal([[0, 0], 2], [h.cursor, cursor_row(h)], "the first line has the cursor on row 2")
    t.assert_equal(true, h.row(1).include?("following"), "the head reads following")

    # A page shorter than the window starts on row 2, nothing under it.
    push(h, 2, 3)
    t.assert_equal([[2, 0], 4, "  l1|  l2|  l3"], [h.cursor, cursor_row(h), shown(h, 4)], "three lines take rows 2 to 4 with the cursor on the last")
    t.assert_equal("", h.row(5).rstrip, "no row under the tail holds text")

    # The council's rows: l1 to l40 at 80x24 show l21 to l40 with the
    # cursor on row 21, and l41 moves the view by one row.
    h = opened(24, 80)
    push(h, 1, 40)
    t.assert_equal([21, "  l21", "  l40", 39], [cursor_row(h), h.row(2).rstrip, h.row(21).rstrip, h.cursor[0]], "40 lines show l21 to l40 and the cursor is on l40")
    t.assert_equal(true, h.row(1).include?("following"), "40 lines are followed")
    push(h, 41, 41)
    t.assert_equal([21, "  l22", "  l41", 40], [cursor_row(h), h.row(2).rstrip, h.row(21).rstrip, h.cursor[0]], "l41 moves the view and the cursor stays on row 21")

    # Scenario "A motion up pauses the follow": a cursor off the last row
    # stays on its text while lines arrive and the view stays.
    h = opened(24, 80)
    push(h, 1, 40)
    h.type("k")
    push(h, 41, 44)
    t.assert_equal([38, 20, "  l21", "  l40"], [h.cursor[0], cursor_row(h), h.row(2).rstrip, h.row(21).rstrip], "a cursor on l39 stays on l39 and the rows stay while lines arrive")

    # A resize keeps a followed view on its last row, and a paused one on
    # its source line.
    h = opened(24, 80)
    i = 1
    while i <= 30
      h.containers.push_line(ID, "line #{i} " + "word " * 30)
      i += 1
    end
    h.wait
    h.resize(24, 120)
    h.wait
    t.assert_equal(h.lines.length - 1, h.cursor[0], "a followed view stays on its last row after a rebuild")

    t.finish
  end
end

EditorContainersLogFollowTest.main if __FILE__ == $0
