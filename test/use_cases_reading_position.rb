require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The place of the reading view (markdown-reading, requirements "The
# reading view keeps the source line of every row" and "The reading view
# keeps the place when it toggles"): the source line each row is drawn
# from, through parse and wrap, and the cursor and the scroll kept both
# ways by <leader>dr.
module UseCasesReadingPositionTest
  D = Carat::Domain

  # The sources of a text on the reading surface of a window cols wide,
  # one number per row, joined with " ". A typed helper: a table value
  # is untyped, and an untyped argument widens the library method it
  # reaches for every test (docs/spinel-notes.md).
  def self.sources(text, cols)
    surface = D::DocsSurface.reading(cols.to_i, true)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    doc = D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, "unicode", raw, limit, surface), "unicode", limit, surface)
    doc.sources.join(" ")
  end

  # The consecutive distinct sources of a text's rows, joined with " ".
  def self.runs(text, cols)
    list = sources(text, cols).split(" ")
    out = []
    i = 0
    while i < list.length
      out << list[i] if out.empty? || out[out.length - 1] != list[i]
      i += 1
    end
    out.join(" ")
  end

  # A 24 by 80 editor on path holding text, the reading view not yet shown.
  def self.session(path, text)
    files = Carat::Doubles::MemoryFiles.new
    files.put(path, text)
    h = Carat::Doubles::EditorHarness.default(files, 24, 80)
    h.open(path)
    h
  end

  # The window's first shown row.
  def self.top(h)
    h.state.window.top
  end

  def self.main
    t = Carat::Testing.new("use_cases_reading_position")

    # A paragraph of three source lines, a table, and a band, in a window
    # of 20 columns: the paragraph's rows take the line each piece came
    # from, a blank row the line of the row after it.
    # markdown-reading, scenario "A flowed paragraph's rows take the line of each piece".
    # markdown-reading, scenario "A table's rows and a record's rows".
    page = ["# Title", "", "alpha beta gamma", "delta epsilon zeta", "eta theta iota", "", "| a | b |", "|---|---|", "| 1 | 2 |", "| 3 | 4 |", "", "```", "x = 1", "```"].join("\n")
    t.assert_equal("0 2 2 2 3 4 6 6 7 8 9 12 12 12 12", sources(page, 20), "a flowed paragraph's rows take the line each piece came from, a table's rows their lines (the rule its separator's), a blank row the line after it, a code row its line")
    # The same table as records: every row of a record takes its row's
    # line, the blank row between records the next one's.
    records = ["| Key | Note | Owner |", "|---|---|---|", "| k1 | first long note with many words here | owner one has words |", "| k2 | second long note with many words here | owner two has words |"].join("\n")
    t.assert_equal("2 3", runs(records, 40), "a record's rows take the line of their table row")

    # Front matter, a title it draws, and a footnote.
    front = ["---", "title: Guide", "---", "", "Text[^n] here", "", "[^n]: the note"].join("\n")
    t.assert_equal("0 1 1 4 4 6 6 6", sources(front, 80), "the front matter row takes its opening line, a drawn title the line that names it, a footnote the line that defines it")

    # A document cut at the raw cap maps its last rows to the last line read.
    cut = +""
    n = 0
    while n < 5000
      cut << "paragraph " + n.to_s.rjust(4, "0") + " " + "x" * 62 + "\n\n"
      n += 1
    end
    big = session("big.md", cut)
    big.type("<Space>dr")
    gathered = D::MarkdownText.gather(cut.split("\n", -1), D::MarkdownText::READING_RAW_LIMIT)
    last_line = gathered.count("\n")
    sources_of = big.buffer.sources
    t.assert_equal([true, last_line], [big.lines[big.lines.length - 1].strip.start_with?("paragraph"), sources_of[sources_of.length - 1]], "a document cut at the raw cap maps its last row to the last line read")
    t.assert_equal(big.lines.length, sources_of.length, "the view's buffer holds one source line per row")

    # <leader>dr in and out: the cursor is on the first row drawn from its
    # line, or from the nearest line before it that draws a row.
    notes = ["# Notes", "", "alpha beta gamma delta epsilon zeta eta theta iota kappa lambda mu nu xi omicron pi rho sigma tau upsilon phi chi psi omega alpha beta gamma delta", "", "second one", "", "| a | b |", "|---|---|", "| 1 | 2 |", "| 3 | 4 |", "", "tail"].join("\n")
    # markdown-reading, scenario "A toggle in lands on the cursor's line".
    # markdown-reading, scenario "A toggle in from a line that draws no row".
    a = session("notes.md", notes)
    a.type("3G<Space>dr")
    t.assert_equal([2, 0], a.cursor, "line 3 of the source, a paragraph the view wraps to three rows, opens the view on its first row")
    b = session("notes.md", notes)
    b.type("4G<Space>dr")
    t.assert_equal([2, 0], b.cursor, "a blank line draws no row, so the view opens on the first row of the nearest line before it")
    c = session("notes.md", notes)
    c.type("5G<Space>dr")
    t.assert_equal([6, 0], c.cursor, "the first row drawn from line 5 is the paragraph's row, not the blank row before it")
    # markdown-reading, scenario "A toggle back lands on the row's line".
    d = session("notes.md", notes)
    d.type("10G<Space>dr")
    t.assert_equal([11, 0], d.cursor, "the table's last body row opens the view on its own row")
    d.type("<Space>dr")
    t.assert_equal(["notes.md", [9, 0]], [d.buffer.path, d.cursor], "toggling back puts the cursor on the row's source line, column 0")

    # The column the source cursor had comes back when the cursor's row is
    # the first row drawn from its line, and only then.
    e = session("notes.md", notes)
    e.type("10G4l<Space>dr<Space>dr")
    t.assert_equal([9, 4], e.cursor, "a toggle and its return keep the source cursor's column")
    f = session("notes.md", notes)
    f.type("3G5l<Space>dr")
    f.type("j<Space>dr")
    t.assert_equal([2, 0], f.cursor, "the second row of a wrapped paragraph returns to its line's column 0")
    g = session("notes.md", notes)
    g.type("3G5l<Space>dr<Space>dr")
    t.assert_equal([2, 5], g.cursor, "the first row of a wrapped paragraph returns to the column the source had")
    h = session("notes.md", notes)
    h.type("10G<Space>dr")
    h.type("k<Space>dr")
    t.assert_equal([8, 0], h.cursor, "moving up a table row in the view returns to the line above")

    # markdown-reading, scenario "The cursor keeps its screen row": the
    # view's window is two rows shorter than the source's (its winbar and
    # the blank row under it), so a cursor on the source's last row does not.
    long = +""
    k = 0
    while k < 100
      long << "a #{k}\nb #{k}\n\n"
      k += 1
    end
    s = session("long.md", long)
    s.type("61G9k")
    offset = s.state.window.cursor.row - top(s)
    s.type("<Space>dr")
    row = s.state.window.cursor.row
    t.assert_equal([34, offset], [row, row - top(s)], "the view's cursor row stays at the screen row the source's was")
    s.type("<Space>dr")
    row = s.state.window.cursor.row
    t.assert_equal([51, offset], [row, row - top(s)], "and the source's again on the way back")
    last = session("long.md", long)
    last.type("G<Space>dr")
    shown = last.state.window
    t.assert_equal(true, shown.cursor.row >= shown.top && shown.cursor.row < shown.top + shown.height, "a cursor at the end of the file stays in the window")

    t.finish
  end
end

UseCasesReadingPositionTest.main if __FILE__ == $0
