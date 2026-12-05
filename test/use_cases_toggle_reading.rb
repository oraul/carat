require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# <leader>dr, the reading view of a Markdown file: the whole editor over
# MemoryFiles, keys typed as a user types them.
module UseCasesToggleReadingTest
  D = Carat::Domain
  NOTES = "# Notes\n\nRead **the** guide.\n\n- one\n- two\n\n> quoted\n> > twice\n\n---\n\n```ruby\nx = 1\n```\n"
  # A three-column table, one column of each alignment, and one wider
  # than 60 columns.
  TABLES = "| Name | Kind | Size |\n|:-----|:----:|-----:|\n| alpha | file | 12 |\n| be | directory | 3,400 |\n\n| Option | Default | Meaning |\n|:--|:-:|--:|\n| option.icons | unicode | the glyph set the borders, bullets, and bars are drawn from |\n| option.jumptab | keep | where a jump to a file with no tab opens it |\n"

  # A 24 by cols editor on path holding text, "main.rb" beside it.
  def self.session(path, text, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put(path, text)
    files.put("main.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.default(files, 24, cols)
    h.open(path)
    h
  end

  # The current buffer's lines joined with "|".
  def self.view(h)
    h.lines.join("|")
  end

  # The path the current window shows, "" for none.
  def self.path(h)
    current = h.buffer.path
    current.nil? ? "" : current
  end

  # Whether the text holds only bytes below 0x80.
  def self.ascii?(text)
    text.bytesize == text.length
  end

  # Whether the text holds an escape byte or another control character.
  def self.controls?(text)
    i = 0
    while i < text.bytesize
      return true if text.getbyte(i).to_i < 0x20 || text.getbyte(i).to_i == 0x7F
      i += 1
    end
    false
  end

  # The widest row of the lines, in characters.
  def self.widest(lines)
    most = 0
    i = 0
    while i < lines.length
      most = lines[i].length if lines[i].length > most
      i += 1
    end
    most
  end

  # Whether every (start, length, group) triple of the tokens lies in
  # the columns [from, to).
  def self.inside?(tokens, from, to)
    i = 0
    while i + 2 < tokens.length
      return false if tokens[i] < from || tokens[i] + tokens[i + 1] > to
      i += 3
    end
    true
  end

  # The rows each with cells spaces before it.
  def self.indented(rows, cells)
    out = [""]
    out.clear
    pad = " " * cells
    rows.each { |row| out << pad + row }
    out
  end

  # The cells of spaces a row starts with.
  def self.margin_of(row)
    row.bytesize - row.lstrip.bytesize
  end

  # The bytes of the rows' text, their margins left out.
  def self.text_bytes(lines)
    total = 0
    i = 0
    while i < lines.length
      total += lines[i].lstrip.bytesize
      i += 1
    end
    total
  end

  # The widest row of the lines with its margin left out, in characters.
  def self.widest_text(lines)
    most = 0
    i = 0
    while i < lines.length
      most = lines[i].strip.length if lines[i].strip.length > most
      i += 1
    end
    most
  end

  # The reading view of eighty words in a window cols wide: the margin of
  # its first row, the widest row's text, and its row count.
  def self.page(cols)
    h = session("page.md", "word " * 80 + "\n", cols)
    h.type("<Space>dr")
    [margin_of(h.lines[0].to_s), widest_text(h.lines), h.lines.length]
  end

  # The reading view of a two-column table whose cells are first and
  # second characters wide, in an 80-column window: its row count, its
  # widest row, and its margin.
  # The measure, margin, and figure width of the reading surface of a
  # window cols wide.
  def self.layout(cols)
    surface = D::DocsSurface.reading(cols)
    [surface.measure, surface.margin, surface.figure]
  end

  def self.figure(first, second)
    h = session("figure.md", "| " + "x" * first + " | " + "y" * second + " |\n|---|---|\n| a | b |\n", 80)
    h.type("<Space>dr")
    [h.lines.length, widest(h.lines), margin_of(h.lines[0].to_s)]
  end

  def self.main
    t = Carat::Testing.new("use_cases_toggle_reading")

    # markdown-reading, scenario "Toggling a Markdown buffer into the reading view".
    h = session("notes.md", NOTES, 80)
    h.type("<Space>dr")
    shown = "    Notes||    Read the guide.||    •  one|    •  two||       quoted|          twice||    ────────────────────||    ┌───────┐|    │ x = 1 │|    └───────┘"
    t.assert_equal(shown, view(h), "the reading view of notes.md reads #{shown}")
    t.assert_equal(["[reading] notes.md", true, ""], [h.buffer.title, h.buffer.scratch?, path(h)], "the view is a scratch buffer titled [reading] notes.md")
    t.assert_equal([4, 5, D::Highlight::MARKUP_TITLE], h.buffer.style_at(0, h.buffer.line(0)).tokens, "the title row is drawn in @markup.heading.title, past its margin")
    # markdown-reading-d, scenario "A framed code block": the code's
    # tokens and its block group stay on the code, inside the frame.
    code_tokens = h.buffer.style_at(13, h.buffer.line(13)).tokens
    t.assert_equal([true, true, true], [!code_tokens.empty?, code_tokens.include?(D::Highlight::MARKUP_RAW_BLOCK), inside?(code_tokens, 6, 11)], "the framed code row's spans #{code_tokens} lie on x = 1, columns 6 to 11, none on the frame")
    t.assert_equal("    Notes", h.row(0).rstrip, "the window draws the view's first row with no line number")

    wide = session("long.md", "word " * 60 + "\n", 120)
    wide.type("<Space>dr")
    t.assert_equal([24, 69, 5], [margin_of(wide.lines[0].to_s), widest_text(wide.lines), wide.lines.length], "a 120-column window reads at a measure of 72 columns, 24 cells in")

    # markdown-reading, scenario "A page at 80 columns".
    # markdown-reading, scenario "A page at 60 columns".
    # markdown-reading, scenario "A page at 100 columns".
    t.assert_equal([[4, 69, 6], [2, 54, 8], [14, 69, 6]], [page(80), page(60), page(100)], "the measure is min(72, W - 4) and the margin max(2, (W - 72) / 2): 4 and 72 at 80, 2 and 56 at 60, 14 and 72 at 100")
    t.assert_equal([[1, 2, 1], [72, 4, 76], [56, 2, 56], [72, 14, 96]], [layout(3), layout(80), layout(60), layout(100)], "the surface's measure, margin, and figure: a window under 6 columns still draws at a measure of 1, and the figure is the window less 4")

    # markdown-reading, scenarios "A table wider than the measure" and
    # "A table that fits the measure": a table of 76 columns, the figure
    # width at 80, spans columns 2 to 77, one of 74 is centred, one of 72
    # starts at the margin.
    t.assert_equal([[5, 78, 2], [5, 77, 3], [5, 76, 4]], [figure(29, 40), figure(29, 38), figure(27, 38)], "a table wider than the measure is centred in the window, within columns 2 to 77, and one that fits starts at the margin")

    # markdown-reading, scenario "Toggling back to the source".
    back = session("notes.md", NOTES, 80)
    back.type("jjll<Space>dr")
    back.type("<Space>dr")
    t.assert_equal(["notes.md", [2, 2], false], [path(back), back.cursor, back.buffer.scratch?], "the toggle again shows notes.md with its cursor where it was")

    # markdown-reading, scenario "Toggling back to the source": a source
    # closed while its view shows is refused and the view stays.
    closed = session("notes.md", NOTES, 80)
    source = closed.buffer.id
    closed.type("<Space>dr")
    closed.type(":bd #{source}<CR>")
    t.assert_equal(nil, closed.assembly.buffers.with_id(source), "the source notes.md left the buffer list")
    closed.type("<Space>dr")
    t.assert_equal(["The Markdown file is closed", "[reading] notes.md", true], [closed.message, closed.buffer.title, closed.buffer.scratch?], "the toggle in a view whose source is closed is refused and the view still shows")

    # markdown-reading, scenario "A buffer that is not Markdown".
    plain = session("main.rb", "puts 1\n", 80)
    plain.type("<Space>dr")
    t.assert_equal(["Not a Markdown buffer", "main.rb"], [plain.message, path(plain)], "a Ruby buffer is refused with Not a Markdown buffer")
    upper = session("README.MARKDOWN", "*hi*\n", 80)
    upper.type("<Space>dr")
    t.assert_equal("    hi", view(upper), "a .MARKDOWN path is Markdown in any case")

    # markdown-reading, scenario "The ascii set draws plain characters".
    a = session("notes.md", NOTES, 80)
    a.state.options.icons = "ascii"
    a.type("<Space>dr")
    plain_view = "    Notes||    Read the guide.||    *  one|    *  two||       quoted|          twice||    --------------------||    +-------+|    | x = 1 ||    +-------+"
    t.assert_equal(plain_view, view(a), "under ascii the view reads #{plain_view}")
    t.assert_equal([true, true], [ascii?(view(a)), ascii?(a.screen.join)], "under ascii the view and the whole screen hold no code point above 127, so no box cell")

    # markdown-reading, scenario "Hostile text in a Markdown file".
    hostile = session("evil.md", "# T\e[31mred\e[0m\n\nbell\a here\e]0;title\a\n", 80)
    hostile.type("<Space>dr")
    t.assert_equal([false, "    Tred||    bell here"], [controls?(hostile.lines.join), view(hostile)], "escape sequences and controls in the file are dropped")

    # markdown-reading, scenario "An over-cap document".
    many = session("many.md", "a\n\n" * 20_000, 80)
    many.type("<Space>dr")
    t.assert_equal(true, many.lines.length <= D::MarkdownText::READING_ROW_LIMIT, "40,000 lines keep at most 10,000 reading rows")
    big = session("big.md", "words " * 200_000 + "\n", 80)
    big.type("<Space>dr")
    t.assert_equal([true, true], [text_bytes(big.lines) <= D::MarkdownText::READING_RAW_LIMIT, big.lines.length <= D::MarkdownText::READING_ROW_LIMIT], "a megabyte line reads at most 262,144 bytes into at most 10,000 rows")

    # markdown-reading, scenario "A three-column table at 100 columns": at
    # a 100-column window the narrow table fits the 72-column measure and
    # starts at the margin of 14, the wide one is 90 columns wide, past the
    # measure, so it is centred, from column 5.
    narrow = ["┌" + "─" * 7 + "┬" + "─" * 11 + "┬" + "─" * 7 + "┐",
      "│ Name  │   Kind    │  Size │",
      "├" + "─" * 7 + "┼" + "─" * 11 + "┼" + "─" * 7 + "┤",
      "│ alpha │   file    │    12 │",
      "│ be    │ directory │ 3,400 │",
      "└" + "─" * 7 + "┴" + "─" * 11 + "┴" + "─" * 7 + "┘"]
    hundred = session("tables.md", TABLES, 100)
    hundred.type("<Space>dr")
    rows = hundred.lines
    t.assert_equal([indented(narrow, 14).join("\n"), "", 6, true], [rows[0, 6].join("\n"), rows[6], rows.length - 7, rows[7, 6].all? { |row| row.length == 95 && margin_of(row) == 5 }], "a 100-column window draws the table aligned from the margin:\n#{narrow.join("\n")}\nand the wide one centred, 90 columns wide")

    # markdown-reading, scenario "A three-column table wider than 60 columns":
    # at 60 columns the figure is 56 wide and its cells wrap.
    at_60 = ["┌" + "─" * 16 + "┬" + "─" * 9 + "┬" + "─" * 27 + "┐",
      "│ Option         │ Default │" + " " * 19 + "Meaning │",
      "├" + "─" * 16 + "┼" + "─" * 9 + "┼" + "─" * 27 + "┤",
      "│ option.icons   │ unicode │" + " " * 9 + "the glyph set the │",
      "│                │         │" + " " * 5 + "borders, bullets, and │",
      "│                │         │" + " " * 7 + "bars are drawn from │",
      "│ option.jumptab │  keep   │" + " " * 4 + "where a jump to a file │",
      "│                │         │" + " " * 6 + "with no tab opens it │",
      "└" + "─" * 16 + "┴" + "─" * 9 + "┴" + "─" * 27 + "┘"]
    sixty = session("tables.md", TABLES, 60)
    sixty.type("<Space>dr")
    t.assert_equal([(indented(narrow, 2) + [""] + indented(at_60, 2)).join("\n"), 58], [sixty.lines.join("\n"), widest(sixty.lines)], "a 60-column window wraps the wide table's cells within 56 columns, from column 2:\n#{at_60.join("\n")}")

    # markdown-reading, scenario "A table under ascii".
    boxed = session("tables.md", TABLES, 60)
    boxed.state.options.icons = "ascii"
    boxed.type("<Space>dr")
    t.assert_equal(["  +-------+-----------+-------+", true, true], [boxed.lines[0], ascii?(boxed.lines.join), ascii?(boxed.screen.join)], "under ascii the tables' borders are +, -, and |, and the screen holds no box character")

    # markdown-reading-c, scenarios "A two-line paragraph at 60 columns"
    # and "A two-line quote at 60 columns".
    flowing = session("flow.md", "A paragraph its author\nwrapped at a short measure.\n\n> A quote written\n> on two lines.\n", 60)
    flowing.type("<Space>dr")
    t.assert_equal("  A paragraph its author wrapped at a short measure.||     A quote written on two lines.", view(flowing), "a 60-column window shows a two-line paragraph and a two-line quote each as one row")

    t.finish
  end
end

UseCasesToggleReadingTest.main if __FILE__ == $0
