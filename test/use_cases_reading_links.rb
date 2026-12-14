require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The link keys of the reading view (markdown-reading, requirement "The
# reading view steps between links and follows them"; status-bar,
# requirement "The bar of a reading view shows the target of the link under
# the cursor"): the whole editor over MemoryFiles, ]l, [l, <CR>, gd, and
# <C-o> typed in a reading view, the file or the heading each follow
# leaves the window on, the messages, and the bar's segment.
module UseCasesReadingLinksTest
  # Ten links in two paragraphs, a heading that repeats, and a footnote.
  # Their texts start with the five letters the tests read the cursor by:
  # alpha, other, depth, textf, guide, upper, phone, gonef, nohea, again.
  #: () -> String
  def self.notes
    ["# Notes", "",
     "Start [alpha](#second-part) then [other](other.md) then [depths](other.md#deep-end) end.", "",
     "Next [textfile](plain.txt) and [guides](docs/guide.md) and [upper](../outside.md) and [phone](tel:555) and [gonefile](gone.md) and [nohead](#nowhere) and [again](#second-part-1) done.", "",
     "## Second part", "", "Body text[^n] here.", pad(14),
     "## Second part", "", "Again.", pad(14),
     "[^n]: the note"].join("\n") + "\n"
  end

  # Count paragraphs of filler, so a section is taller than a 24-row window.
  #: (Integer) -> String
  def self.pad(count)
    out = ""
    i = 1
    while i <= count
      out += "\nfiller #{i}\n"
      i += 1
    end
    out
  end

  # other.md: a heading far below its first rows, so a landing shows.
  #: () -> String
  def self.other
    out = "# Other\n"
    i = 1
    while i <= 30
      out += "\nfiller paragraph #{i}\n"
      i += 1
    end
    out + "\n## Deep end\n" + pad(14)
  end

  # A 24 by 80 editor on notes.md, its reading view shown with the cursor on
  # the first row, the other files in place.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.view_of(text)
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", text)
    files.put("other.md", other)
    files.put("plain.txt", "just text\n")
    files.put("docs/guide.md", "# Guide\n\nguide text\n")
    files.put("/outside.md", "# Out\n")
    h = Carat::Doubles::EditorHarness.default(files, 24, 80)
    h.open("notes.md")
    h.type("<Space>dr")
    h
  end

  # The view of the notes with the cursor on the link of that number, 1 to 10.
  #: (Integer) -> Carat::Doubles::EditorHarness
  def self.on_link(number)
    h = view_of(notes)
    h.type("#{number}]l")
    h
  end

  # The window the view shows in.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::Window
  def self.window_of(h)
    h.state.tab.layout_window
  end

  # The five cells of the cursor's row from the cursor.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.under(h)
    window = window_of(h)
    window.buffer.line(window.cursor.row).slice(window.cursor.col, 5).to_s
  end

  # The text of the cursor's row, its margin left out.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.cursor_text(h)
    window = window_of(h)
    window.buffer.line(window.cursor.row).strip
  end

  # The first row of the current buffer that holds the word, 0 for none.
  #: (Carat::Doubles::EditorHarness, String) -> Integer
  def self.row_with(h, word)
    rows = h.lines
    i = 0
    while i < rows.length
      return i if rows[i].include?(word)
      i += 1
    end
    0
  end

  # What the keys leave after the link of that number: the buffer's name
  # (the title of a view, else the path), whether it is a reading view, and
  # the message.
  #: (Integer, String) -> Array[untyped] # the rows read are mixed
  def self.after(number, keys)
    h = on_link(number)
    h.type(keys)
    buffer = h.buffer
    name = buffer.reading? ? buffer.title : buffer.path.to_s
    [name, buffer.reading?, h.message]
  end

  # How far the window's first row stands from the heading's row (the
  # view's first row holding it) and the text on the window's third row.
  #: (Integer, String, String) -> Array[untyped] # the rows read are mixed
  def self.landing(number, keys, heading)
    h = on_link(number)
    h.type(keys)
    window = window_of(h)
    [window.top - row_with(h, heading), h.row(window.row + 2).strip]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_reading_links")

    # The steps: the five cells under the cursor after the keys, typed from
    # the first row. Rows are [label, [keys], text].
    # markdown-reading, scenario "Stepping between links".
    # markdown-reading, scenario "A count and the ends of the links".
    t.cases([
      ["]l steps to the first link", ["]l"], "alpha"],
      ["]l twice steps to the second link", ["]l]l"], "other"],
      ["a count steps by that many links", ["3]l"], "depth"],
      ["a count past the last link stops at the last", ["12]l"], "again"],
      ["]l at the last link moves nothing", ["12]l]l"], "again"],
      ["[l steps back to the previous link", ["3]l[l"], "other"],
      ["[l at the first link moves nothing", ["]l[l"], "alpha"],
      ["a count past the first link stops at the first", ["5]l9[l"], "alpha"],
      ["]l from inside a link goes to the next", ["]l2l]l"], "other"],
      ["[l from inside a link goes to its start", ["2]l3l[l"], "other"]
    ]) do |input|
      h = view_of(notes)
      h.type(input[0].to_s)
      under(h)
    end
    h = view_of(notes)
    h.type("]l")
    t.assert_equal(true, h.buffer.reading?, "the steps leave the view showing")
    t.assert_equal("", h.message, "a step says nothing")

    # Following: the view or file the window shows, whether it is a view, and
    # the message. Rows are [label, [link, keys], [name, reading, message]].
    # markdown-reading, scenario "Following a relative Markdown link".
    # markdown-reading, scenario "Following a link to another file".
    # markdown-reading, scenario "A target outside the project is shown and not opened".
    # markdown-reading, scenario "An external target is never opened".
    # markdown-reading, scenario "A missing file".
    t.cases([
      ["<CR> on a relative Markdown link opens its reading view", [2, "<CR>"], ["[reading] other.md", true, ""]],
      ["gd does the same", [2, "gd"], ["[reading] other.md", true, ""]],
      ["a Markdown link with an anchor opens the file's view", [3, "<CR>"], ["[reading] other.md", true, ""]],
      ["a Markdown link in a folder opens its view", [5, "<CR>"], ["[reading] docs/guide.md", true, ""]],
      ["another relative file opens as source", [4, "<CR>"], ["plain.txt", false, "\"plain.txt\" 1L, 10B"]],
      ["gd opens another file as source too", [4, "gd"], ["plain.txt", false, "\"plain.txt\" 1L, 10B"]],
      ["a target outside the project is shown and not opened", [6, "<CR>"], ["[reading] notes.md", true, "Outside the project: ../outside.md"]],
      ["an external target is never opened", [7, "<CR>"], ["[reading] notes.md", true, ""]],
      ["a file that does not exist is named", [8, "<CR>"], ["[reading] notes.md", true, "No such file: gone.md"]],
      ["an anchor with no heading is named", [9, "<CR>"], ["[reading] notes.md", true, "No such heading: #nowhere"]]
    ]) do |input|
      after(input[0].to_i, input[1].to_s)
    end

    # With no link under the cursor the keys do nothing.
    h = view_of(notes)
    start = h.cursor
    h.type("<CR>gd")
    t.assert_equal(["[reading] notes.md", "", start], [h.buffer.title, h.message, h.cursor], "<CR> and gd on no link move nothing and say nothing")

    # Anchors: the heading the cursor stands on and the window's third row.
    # markdown-reading, scenario "Following an anchor".
    h = on_link(1)
    h.type("<CR>")
    t.assert_equal("Second part", cursor_text(h), "an anchor of the same file puts the cursor on its heading")
    t.assert_equal(row_with(h, "Second part"), window_of(h).cursor.row, "the first heading of a slug is the one the plain anchor names")
    h = on_link(10)
    h.type("<CR>")
    t.assert_equal(true, window_of(h).cursor.row > row_with(h, "Second part"), "the second heading of a slug is named with -1")
    t.cases([
      ["the anchor of the same file lands the heading on the third row", [1, "<CR>", "Second part"], [-2, "Second part"]],
      ["the anchor after a file lands the heading on the third row", [3, "<CR>", "Deep end"], [-2, "Deep end"]]
    ]) do |input|
      landing(input[0].to_i, input[1].to_s, input[2].to_s)
    end
    h = on_link(3)
    h.type("<CR>")
    t.assert_equal("Deep end", cursor_text(h), "an anchor after a Markdown file puts the cursor on its heading in the new view")

    # Coming back: <C-o> shows the view that was left, on the link's row.
    # markdown-reading, scenario "Coming back after a follow".
    t.cases([
      ["<C-o> after a view of another file comes back to the link", [2, "<CR><C-o>"], ["[reading] notes.md", "other"]],
      ["<C-o> after a file as source comes back to the link", [4, "gd<C-o>"], ["[reading] notes.md", "textf"]],
      ["<C-o> after an anchor comes back to the link", [1, "<CR><C-o>"], ["[reading] notes.md", "alpha"]],
      ["<C-o> after an anchor after a file comes back to the link", [3, "<CR><C-o>"], ["[reading] notes.md", "depth"]]
    ]) do |input|
      back = on_link(input[0].to_i)
      back.type(input[1].to_s)
      [back.buffer.title, under(back)]
    end
    h = on_link(2)
    h.type("<CR><C-o>")
    t.assert_equal("other", under(h), "the cursor is back on the cell of the link followed")

    # A footnote: gd on its mark goes to the note, <C-o> comes back.
    # markdown-reading, scenario "A footnote jump".
    h = view_of(notes)
    mark_row = row_with(h, "Body text")
    mark_col = h.lines[mark_row].index("¹").to_i
    window_of(h).cursor.move_to(mark_row, mark_col)
    h.type("gd")
    t.assert_equal("¹ the note", cursor_text(h), "gd on a footnote's mark puts the cursor on its note")
    h.type("<C-o>")
    t.assert_equal([mark_row, mark_col], h.cursor, "<C-o> comes back to the mark")

    # The bar: the target of the link under the cursor in the dim segment
    # after reading, none off a link.
    # status-bar, scenario "The bar shows the target under the cursor".
    # status-bar, scenario "No link under the cursor".
    h = view_of(notes)
    t.assert_equal(false, h.status_row.include?("#second-part"), "the bar shows no target off a link")
    h.type("]l")
    t.assert_equal(true, h.status_row.include?("reading   #second-part"), "the bar shows the target after reading")
    h.type("2]l")
    t.assert_equal(true, h.status_row.include?("reading   other.md#deep-end"), "the bar follows the cursor from link to link")
    h.type("3l")
    t.assert_equal(true, h.status_row.include?("other.md#deep-end"), "the bar keeps the target while the cursor is on the link's text")
    h.type("$")
    t.assert_equal(false, h.status_row.include?("other.md"), "the bar drops the target once the cursor leaves the link")

    # A long target is cut with an ellipsis.
    # status-bar, scenario "A long target is cut".
    long = "[longer](" + "x" * 60 + ".md) text\n"
    h = view_of(long)
    h.type("]l")
    t.assert_equal(true, h.status_row.include?("reading   " + "x" * 47 + "…"), "a target longer than 48 cells is cut with an ellipsis")
    t.assert_equal(false, h.status_row.include?("x" * 48), "no more than 47 cells of a long target are drawn")

    # The keys are bound in keymap.reading and each has a docs row.
    config = File.read("config/default.caratrc").to_s
    actions = File.read("docs/actions.md").to_s
    t.assert_equal([true, true, true, true], [config.include?("keymap.reading ]l docs.next_link"), config.include?("keymap.reading [l docs.prev_link"), config.include?("keymap.reading <CR> docs.follow_link"), config.include?("keymap.reading gd docs.follow_link")], "config/default.caratrc binds the link keys in keymap.reading")
    t.assert_equal([true, true, true], [actions.include?("| `docs.next_link` |"), actions.include?("| `docs.prev_link` |"), actions.include?("| `docs.follow_link` |")], "docs/actions.md has a row for each link action")

    t.finish
  end
end

UseCasesReadingLinksTest.main if __FILE__ == $0
