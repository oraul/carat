require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The heading keys of the reading view (markdown-reading, requirements
# "The reading view jumps by heading and lists its outline" and "A jump
# lands the heading on the window's third row"): the whole editor over
# MemoryFiles, ]], [[, and gO typed in a reading view, the outline list
# they open, and where a jump leaves the window.
module UseCasesReadingOutlineTest
  H = Carat::Domain::Highlight

  # Count paragraphs of filler text under a heading, each after a blank
  # line, so a section is taller than the window.
  #: (Integer, String) -> String
  def self.pad(count, tag)
    out = ""
    i = 1
    while i <= count
      out += "\n#{tag} paragraph #{i}\n"
      i += 1
    end
    out
  end

  # The source named: "main" holds the headings Guide (level 1), Alpha (2),
  # Beta (3), Deep dive (4), and Gamma (2), each section taller than a
  # 24-row window; "lead" a lead paragraph before its first heading; and
  # "plain" no heading.
  #: (String) -> String
  def self.source(name)
    return "intro words here\n\n## One\n\nfirst text\n\n### Two\n\nsecond text\n" if name == "lead"
    return "just some words\n\nand some more\n" if name == "plain"
    "# Guide\n\nLead text for the guide.\n" + "\n## Alpha\n" + pad(12, "alpha") + "\n### Beta\n" + pad(12, "beta") + "\n#### Deep dive\n" + pad(12, "deep") + "\n## Gamma\n" + pad(14, "gamma")
  end

  # A 24 by 80 editor on notes.md holding the source, its reading view
  # shown with the cursor on the first row that holds the word.
  #: (String, String) -> Carat::Doubles::EditorHarness
  def self.view_of(name, word)
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", source(name))
    h = Carat::Doubles::EditorHarness.default(files, 24, 80)
    h.open("notes.md")
    h.type("<Space>dr")
    h.type("#{row_with(h, word) + 1}G")
    h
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

  # The view's window, whatever float has the focus.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::Window
  def self.window_of(h)
    h.state.tab.layout_window
  end

  # The text of the view's cursor row, its margin left out.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.cursor_text(h)
    window = window_of(h)
    window.buffer.line(window.cursor.row).strip
  end

  # What the keys leave in the main view typed from the row with the
  # word: the text of the cursor's row and the message.
  #: (String, String) -> Array[String]
  def self.after(word, keys)
    h = view_of("main", word)
    h.type(keys)
    [cursor_text(h), h.message]
  end

  # How far the window's first row stands from the row of the heading
  # (the view's first row holding it) and the text on the window's third
  # row, after the keys.
  #: (String, String, String) -> Array[untyped] # the rows read are mixed
  def self.landing(word, keys, heading)
    h = view_of("main", word)
    h.type(keys)
    window = window_of(h)
    [window.top - row_with(h, heading), h.row(window.row + 2).strip]
  end

  # The rows of the first float of the tab, joined with "|", "" for none.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.float_rows(h)
    floats = h.state.tab.floats
    return "" if floats.count == 0
    buffer = floats.at(0).window.buffer
    out = [""]
    out.clear
    n = 0
    while n < buffer.line_count
      out << buffer.line(n)
      n += 1
    end
    out.join("|")
  end

  # The row the first float's cursor is on, -1 for no float.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.float_cursor(h)
    floats = h.state.tab.floats
    return -1 if floats.count == 0
    floats.at(0).window.cursor.row
  end

  # The highlight group of the first token of each row of the first float,
  # 0 for a row with none, and no row when no float shows.
  #: (Carat::Doubles::EditorHarness) -> Array[Integer]
  def self.float_groups(h)
    out = [0]
    out.clear
    return out if h.state.tab.floats.count == 0
    buffer = h.state.tab.floats.at(0).window.buffer
    n = 0
    while n < buffer.line_count
      tokens = buffer.styles.at(n).tokens
      out << (tokens.empty? ? 0 : tokens[2])
      n += 1
    end
    out
  end

  # The list gO opens in the source named from the cursor row of the word: the number of
  # floats, whether one has the focus, its rows, and its cursor row.
  #: (String, String) -> Array[untyped] # the rows read are mixed
  def self.opened(name, word)
    h = view_of(name, word)
    h.type("gO")
    [h.state.tab.floats.count, h.state.tab.floats.focused?, float_rows(h), float_cursor(h)]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_reading_outline")

    # The jumps from the rows of the main view: the text of the row the cursor
    # stands on and the message. Rows are [label, [word, keys], [text, message]].
    # markdown-reading, scenario "A jump to the next and the previous heading".
    # markdown-reading, scenario "A count and the ends".
    t.cases([
      ["]] goes to the next heading", ["Lead text", "]]"], ["Alpha", ""]],
      ["]] twice reaches the level-3 heading", ["Lead text", "]]]]"], ["Beta", ""]],
      ["]] skips the level-4 heading", ["Lead text", "]]]]]]"], ["Gamma", ""]],
      ["]] at the last heading moves nothing and says nothing", ["Lead text", "]]]]]]]]"], ["Gamma", ""]],
      ["a count repeats ]]", ["Lead text", "2]]"], ["Beta", ""]],
      ["a count past the end stops at the last heading", ["Lead text", "9]]"], ["Gamma", ""]],
      ["[[ goes to the previous heading", ["Gamma", "[["], ["Beta", ""]],
      ["[[ twice reaches the level-2 heading", ["Gamma", "[[[["], ["Alpha", ""]],
      ["a count repeats [[", ["Gamma", "2[["], ["Alpha", ""]],
      ["a count past the start stops at the first heading", ["Gamma", "9[["], ["Guide", ""]],
      ["[[ at the first heading moves nothing and says nothing", ["Guide", "[["], ["Guide", ""]],
      ["]] from a level-4 heading goes to the next stop", ["Deep dive", "]]"], ["Gamma", ""]],
      ["[[ from a level-4 heading goes to the previous stop", ["Deep dive", "[["], ["Beta", ""]],
      ["a key the reading keymap starts still reaches the editor's", ["Lead text", "]]gg"], ["Guide", ""]]
    ]) do |input|
      after(input[0].to_s, input[1].to_s)
    end

    # Where a jump leaves the window: the first row less the heading's row,
    # and the text on the window's third row.
    # markdown-reading, scenario "A jump far down".
    t.cases([
      ["]] puts Alpha on the third row", ["Lead text", "]]", "Alpha"], [-2, "Alpha"]],
      ["]] puts Beta on the third row", ["Lead text", "]]]]", "Beta"], [-2, "Beta"]],
      ["]] puts Gamma on the third row", ["Lead text", "]]]]]]", "Gamma"], [-2, "Gamma"]],
      ["[[ puts Beta on the third row", ["Gamma", "[[", "Beta"], [-2, "Beta"]]
    ]) do |input|
      landing(input[0].to_s, input[1].to_s, input[2].to_s)
    end

    # A heading on the first rows of the text leaves the window at its
    # first row.
    # markdown-reading, scenario "A jump near the top".
    h = view_of("main", "Gamma")
    h.type("9[[")
    t.assert_equal([0, "Guide"], [window_of(h).top, h.row(window_of(h).row).strip], "a jump to the first heading shows the text from its first row")

    # The outline: the number of floats, whether one has the focus, its
    # rows, and its cursor row.
    # markdown-reading, scenario "The outline lists the headings".
    t.cases([
      ["gO lists the headings in order, the deeper ones indented", ["main", "beta paragraph 1"], [1, true, "Guide|Alpha|  Beta|    Deep dive|Gamma", 2]],
      ["the list's cursor is on the section the view's cursor is in", ["main", "deep paragraph 1"], [1, true, "Guide|Alpha|  Beta|    Deep dive|Gamma", 3]],
      ["a cursor under the first heading starts on its row", ["main", "Lead text"], [1, true, "Guide|Alpha|  Beta|    Deep dive|Gamma", 0]],
      ["a cursor above the first heading starts on the first row", ["lead", "intro words"], [1, true, "One|  Two", 0]]
    ]) do |input|
      opened(input[0].to_s, input[1].to_s)
    end

    h = view_of("main", "Lead text")
    h.type("gO")
    t.assert_equal([0, 0, H::MARKUP_MINOR, H::MARKUP_MINOR, 0], float_groups(h), "the indented rows are dim and the rows at the edge are not")
    t.assert_equal(1, h.state.tab.floats.count, "gO opens one list")
    h.type("<Esc>gO")
    t.assert_equal(1, h.state.tab.floats.count, "gO after the list closed opens one list again")

    # Choosing a heading and closing the list.
    # markdown-reading, scenario "Choosing a heading".
    # markdown-reading, scenario "Closing the outline".
    t.cases([
      ["<CR> goes to the heading under the list's cursor", ["Lead text", "gOjj<CR>"], ["Beta", 0]],
      ["<CR> on the first row goes to the first heading", ["beta paragraph 1", "gOkk<CR>"], ["Guide", 0]],
      ["<CR> on the last row goes to the last heading", ["Lead text", "gOjjjj<CR>"], ["Gamma", 0]],
      ["q closes the list and keeps the cursor", ["Lead text", "gOjjq"], ["Lead text for the guide.", 0]],
      ["Esc closes the list and keeps the cursor", ["Lead text", "gOjj<Esc>"], ["Lead text for the guide.", 0]]
    ]) do |input|
      keyed = view_of("main", input[0].to_s)
      keyed.type(input[1].to_s)
      [cursor_text(keyed), keyed.state.tab.floats.count]
    end

    t.cases([
      ["a choice puts Beta on the third row", ["Lead text", "gOjj<CR>", "Beta"], [-2, "Beta"]],
      ["a choice puts Gamma on the third row", ["Lead text", "gOjjjj<CR>", "Gamma"], [-2, "Gamma"]]
    ]) do |input|
      landing(input[0].to_s, input[1].to_s, input[2].to_s)
    end

    # A view with no heading, and a buffer that is no view.
    # markdown-reading, scenario "The outline lists the headings".
    bare = view_of("plain", "just some")
    bare.type("gO")
    t.assert_equal(["No headings", 0], [bare.message, bare.state.tab.floats.count], "gO in a view with no heading answers No headings and opens nothing")
    bare = view_of("plain", "just some")
    before = bare.cursor
    bare.type("]]")
    t.assert_equal([before, ""], [bare.cursor, bare.message], "]] in a view with no heading moves nothing and says nothing")
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", source("main"))
    plain = Carat::Doubles::EditorHarness.default(files, 24, 80)
    plain.open("notes.md")
    plain.type("gO")
    t.assert_equal([0, "normal"], [plain.state.tab.floats.count, plain.mode.name], "gO in the source opens no list")

    t.finish
  end
end

UseCasesReadingOutlineTest.main if __FILE__ == $0
