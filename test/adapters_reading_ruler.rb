require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The row ruler of the reading view (markdown-reading, requirement "The
# reading view's cursor line covers a table row"): with the cursor line
# on, the cursor's table row or record is lit whole, a row of prose alone,
# and at 16 colours the cursor's row alone.
module AdaptersReadingRulerTest
  D = Carat::Domain
  LAYER = D::Highlight::CURSOR_LINE_LAYER

  # A paragraph that wraps and a three-column table whose last column
  # wraps, `db.statement_timeout` on source line 6 (row 6G).
  PAGE = [
    "Intro line of text that runs past the measure of the page so that the view wraps it onto a second row of its own.",
    "",
    "| Key | Default | Description |",
    "|---|---|---|",
    "| `db.pool_timeout` | `5s` | How long a request waits for a free connection before it fails with 503. |",
    "| `db.statement_timeout` | `15s` | Sent to the database on every new connection; queries running longer are cancelled by the server. |",
    "| `db.replica_url` | none | Read-only replica. When set, queries marked read-only go there. |"
  ].join("\n")

  # The reading view of PAGE in a 30-row window cols wide, the cursor line
  # on, the terminal showing colours colours, after the keys.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(cols, colours, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.put("page.md", PAGE)
    h = Carat::Doubles::EditorHarness.default(files, 30, cols)
    h.terminal.colors = colours
    h.state.options.cursorline = true
    h.open("page.md")
    h.type(keys)
    h
  end

  # The screen rows whose last cell is on the cursor-line layer, joined
  # with " ".
  #: (Carat::Doubles::EditorHarness, Integer) -> String
  def self.lit(h, cols)
    out = [0]
    out.clear
    rows = h.screen.length
    r = 0
    while r < rows - 2
      out << r if h.frame.cell(r, cols - 1).hl >= LAYER
      r += 1
    end
    out.join(" ")
  end

  # The first screen row holding text.
  #: (Carat::Doubles::EditorHarness, String) -> Integer
  def self.found(h, text)
    rows = h.screen
    r = 0
    while r < rows.length
      return r if rows[r].include?(text)
      r += 1
    end
    -1
  end

  # The rows from row on to the next blank one, joined with " ".
  #: (Carat::Doubles::EditorHarness, Integer) -> String
  def self.run(h, from)
    rows = h.screen
    out = [0]
    out.clear
    r = from
    while r < rows.length - 2 && !rows[r].strip.empty?
      out << r
      r += 1
    end
    out.join(" ")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_reading_ruler")
    truecolor = D::ColorDepth::COLORS_16 + 1

    # markdown-reading, scenario "A table row that wraps": every row of it
    # takes the cursor line, the blank rows around it none.
    a = session(80, truecolor, "6G<Space>dr")
    first = found(a, "db.statement_timeout")
    three = first.to_s + " " + (first + 1).to_s + " " + (first + 2).to_s
    t.assert_equal([three, three], [lit(a, 80), run(a, first)], "the cursor's table row of three rows takes the cursor line on all of them")
    t.assert_equal([true, true], [first > 0, a.screen[first + 3].strip.empty? && a.screen[first - 1].strip.empty?], "a blank row stands above and below the table row, and takes none")
    col = a.screen[first].index("db.statement_timeout").to_i
    t.assert_equal([D::Highlight::MARKUP_RAISE + LAYER, D::Highlight::NORMAL + LAYER], [a.frame.cell(first, col).hl, a.frame.cell(first, 79).hl], "a code span on those rows keeps its raise ground, and the row's end is on the cursor line across the window")

    # j and k walk the ruler down and up the table.
    a.type("jj")
    t.assert_equal(run(a, first), lit(a, 80), "j within the table row keeps the three rows lit")
    a.type("j")
    t.assert_equal((first + 3).to_s, lit(a, 80), "j onto the blank row lights that row alone")
    a.type("j")
    next_first = found(a, "db.replica_url")
    t.assert_equal(run(a, next_first), lit(a, 80), "j onto the next table row lights that row's rows and no other")
    a.type("kk")
    t.assert_equal(run(a, first), lit(a, 80), "k walks the ruler back up to the table row above")

    # markdown-reading, scenario "Prose keeps one row": the cursor line of
    # its one row.
    b = session(80, truecolor, "1G<Space>dr")
    top = found(b, "Intro line")
    t.assert_equal([top.to_s, false], [lit(b, 80), b.screen[top + 1].strip.empty?], "a paragraph that wraps over two rows takes the cursor line on the cursor's row alone")

    # markdown-reading, scenario "A record": every row of the record, none
    # of the rest.
    c = session(50, truecolor, "6G<Space>dr")
    at = found(c, "db.statement_timeout")
    t.assert_equal([run(c, at), true], [lit(c, 50), run(c, at).split(" ").length > 2], "the cursor's record takes the cursor line on every row of it")

    # markdown-reading, scenario "Sixteen colors": the cursor line is an
    # underline there, so the cursor's row alone.
    d = session(80, D::ColorDepth::COLORS_16, "6G<Space>dr")
    row = found(d, "db.statement_timeout")
    t.assert_equal(row.to_s, lit(d, 80), "at 16 colours the ruler shrinks to the cursor's row")

    # Without the cursor line nothing is lit.
    e = session(80, truecolor, "6G<Space>dr")
    e.state.options.cursorline = false
    e.type("j")
    t.assert_equal("", lit(e, 80), "with cursorline off no row is lit")

    t.finish
  end
end

AdaptersReadingRulerTest.main if __FILE__ == $0
