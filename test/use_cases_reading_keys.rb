require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The keys of the reading view (markdown-reading, requirements "The reading
# view has a keymap scope of its own" and "The reading view leaves for the
# source on q, i, a, and o"): the whole editor over MemoryFiles, q, i, a,
# and o typed in a reading view, the source they leave for, and the insert
# session they open.
module UseCasesReadingKeysTest
  # The source: line 2 is a paragraph the view draws on one row, line 4 and
  # 5 a list, and line 7 a paragraph that starts indented.
  SOURCE = ["# Notes", "", "alpha beta gamma", "", "- item one", "- item two", "", "  indented line here"].join("\n") + "\n"

  # A 24 by 80 editor on notes.md holding SOURCE, the reading view shown
  # with the cursor on the row that holds the word.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.view_on(word)
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", SOURCE)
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

  # What typing the keys in the reading view on the word leaves: the path
  # the window shows, the mode, the cursor, and the message.
  #: (String, String) -> Array[untyped] # the rows read are mixed
  def self.after_keys(word, keys)
    h = view_on(word)
    h.type(keys)
    path = h.buffer.path
    [path.nil? ? "" : path, h.mode.name, h.cursor, h.message]
  end

  # The source's lines after the keys, joined with "|".
  #: (String, String) -> String
  def self.source_after(word, keys)
    h = view_on(word)
    h.type(keys)
    h.lines.join("|")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_reading_keys")
    original = SOURCE.chomp.split("\n").join("|")

    # Each key of the reading keymap, on the row drawn from line 2: the
    # source shows with its cursor on that line, in the mode the key opens.
    # Rows are [label, keys, [path, mode, cursor, message]].
    # markdown-reading, scenario "q leaves the view".
    # markdown-reading, scenario "i opens the source in insert mode".
    # markdown-reading, scenario "a appends".
    t.cases([
      ["q leaves the view for the source", ["q"], ["notes.md", "normal", [2, 0], ""]],
      ["i opens the source before the cursor in insert mode", ["i"], ["notes.md", "insert", [2, 0], ""]],
      ["a opens the source after the cursor in insert mode", ["a"], ["notes.md", "insert", [2, 1], ""]],
      ["o opens the source on a new line below in insert mode", ["o"], ["notes.md", "insert", [3, 0], ""]]
    ]) do |input|
      after_keys("alpha", input[0].to_s)
    end

    # The keys on the other rows: the list item's row maps to its line, and
    # an o below an indented line takes its indent.
    # markdown-reading, scenario "o opens a line below".
    t.cases([
      ["i on a list item opens its line", ["i", "item two"], ["notes.md", "insert", [5, 0], ""]],
      ["q on a list item returns to its line", ["q", "item two"], ["notes.md", "normal", [5, 0], ""]],
      ["o on the title opens a line below it", ["o", "Notes"], ["notes.md", "insert", [1, 0], ""]],
      ["o on an indented paragraph takes its indent", ["o", "indented line"], ["notes.md", "insert", [8, 2], ""]]
    ]) do |input|
      after_keys(input[1].to_s, input[0].to_s)
    end

    # What the keys leave in the text: nothing for q, the typed text in the
    # line for i and a, a new line for o, each session one undo step, and
    # the dot command repeating it.
    t.cases([
      ["q changes no text", ["alpha", "q"], original],
      ["i types before the cursor", ["alpha", "iXY<Esc>"], "# Notes||XYalpha beta gamma||- item one|- item two||  indented line here"],
      ["a types after the cursor", ["alpha", "aXY<Esc>"], "# Notes||aXYlpha beta gamma||- item one|- item two||  indented line here"],
      ["o types on a new line", ["alpha", "oXY<Esc>"], "# Notes||alpha beta gamma|XY||- item one|- item two||  indented line here"],
      ["one undo takes the whole typing of i back", ["alpha", "iXY<Esc>u"], original],
      ["one undo takes the whole typing of a back", ["alpha", "aXY<Esc>u"], original],
      ["one undo takes the new line of o and its typing back", ["alpha", "oXY<Esc>u"], original],
      ["the dot command repeats the insert", ["alpha", "iX<Esc>j."], "# Notes||Xalpha beta gamma|X|- item one|- item two||  indented line here"]
    ]) do |input|
      source_after(input[0].to_s, input[1].to_s)
    end

    # The keys are the reading view's alone: in the source q does nothing
    # and i, a, and o are the editor's own.
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", SOURCE)
    plain = Carat::Doubles::EditorHarness.default(files, 24, 80)
    plain.open("notes.md")
    plain.type("jjq")
    t.assert_equal([[2, 0], "normal", ""], [plain.cursor, plain.mode.name, plain.message], "q in the source is no reading key and leaves the source as it was")
    plain.type("a")
    t.assert_equal(["insert", [2, 1]], [plain.mode.name, plain.cursor], "a in the source is the editor's append")

    t.finish
  end
end

UseCasesReadingKeysTest.main if __FILE__ == $0
