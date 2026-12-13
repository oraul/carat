require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module EditorExOffsetsTest
  # The editor over text with the default configuration, the cursor at
  # (row, col).
  #: (untyped, Integer, Integer) -> Carat::Doubles::EditorHarness # a table value is mixed
  def self.editor(text, row, col)
    config = Carat::Doubles::FixedConfig.with("option.number false\noption.relativenumber false\n")
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", text.to_s)
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 10, cols: 60, plugins: [])
    h.open("a.txt")
    h.state.cursor.move_to(row.to_i, col.to_i)
    h
  end

  # Keys typed on text from a row: the cursor row, the message, and the
  # lines after them. Typed: a table value is untyped (docs/spinel-notes.md).
  #: (untyped, untyped, untyped) -> Array[untyped] # a table value is mixed
  def self.run(text, row, keys)
    h = editor(text, row.to_i, 0)
    h.type(keys.to_s)
    [h.cursor, h.message, h.lines.join("|")]
  end

  # The command line after keys typed in the editor over four lines.
  #: (untyped) -> String # a table value is mixed
  def self.cmdline(keys)
    h = editor("a\nb\nc\nd\n", 0, 0)
    h.type(keys.to_s)
    h.state.cmdline
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_ex_offsets")

    # Rows are [label, [text, cursor row, keys], [cursor, message,
    # lines]]: an address read with its offsets (Scenario: A relative range),
    # the second address of a
    # ";" counted from the first, and a count typed before the colon.
    t.cases([
      ["an offset after the cursor line", ["a\na\na\na\na\na\n", 0, ":.,+3s/a/b/<CR>"], [[3, 0], "4 substitutions on 4 lines", "b|b|b|b|a|a"]],
      ["an offset alone is from the cursor line", ["a\nb\nc\nd\n", 1, ":+1d<CR>"], [[2, 0], "", "a|b|d"]],
      ["a minus offset alone", ["a\nb\nc\nd\n", 2, ":-1d<CR>"], [[1, 0], "", "a|c|d"]],
      ["an offset after the last line", ["a\nb\nc\nd\n", 0, ":$-1d<CR>"], [[2, 0], "", "a|b|d"]],
      ["an offset after a number", ["a\nb\nc\nd\ne\n", 0, ":2+1d<CR>"], [[2, 0], "", "a|b|d|e"]],
      ["a sign without a number is one", ["a\nb\nc\nd\n", 1, ":+d<CR>"], [[2, 0], "", "a|b|d"]],
      ["offsets add up", ["a\nb\nc\nd\ne\n", 0, ":+2+1d<CR>"], [[3, 0], "", "a|b|c|e"]],
      ["both ends with offsets", ["a\nb\nc\nd\ne\n", 2, ":.-1,.+1d<CR>"], [[1, 0], "", "a|e"]],
      ["a semicolon counts the second address from the first", ["a\nb\nc\nd\ne\nf\n", 2, ":1;+2d<CR>"], [[0, 0], "", "d|e|f"]],
      ["a comma counts the second address from the cursor", ["a\nb\nc\nd\ne\nf\n", 2, ":1,+2d<CR>"], [[0, 0], "", "f"]],
      ["a dot then a semicolon then an offset", ["a\nb\nc\nd\ne\nf\n", 1, ":.;+2d<CR>"], [[1, 0], "", "a|e|f"]],
      ["an offset past the last line", ["a\nb\n", 0, ":.+5d<CR>"], [[0, 0], "E16: Invalid range", "a|b"]],
      ["an offset before the first line", ["a\nb\n", 0, ":-2d<CR>"], [[0, 0], "E16: Invalid range", "a|b"]],
      ["a range alone with an offset moves the cursor", ["a\nb\nc\nd\n", 0, ":+2<CR>"], [[2, 0], "", "a|b|c|d"]],
      ["a count before the colon is the range of that many lines", ["a\nb\nc\nd\ne\n", 1, "3:d<CR>"], [[1, 0], "", "a|e"]],
      ["a count of one is the cursor line", ["a\nb\nc\n", 1, "1:d<CR>"], [[1, 0], "", "a|c"]],
      ["a count before the colon past the end is refused as Vim does", ["a\nb\nc\n", 1, "9:d<CR>"], [[1, 0], "E16: Invalid range", "a|b|c"]],
      ["a count before the colon with a substitute", ["a\na\na\na\n", 1, "2:s/a/b/<CR>"], [[2, 0], "", "a|b|b|a"]]
    ]) do |input|
      run(input[0], input[1], input[2])
    end

    # The line a count before the colon starts. Rows are [label, keys,
    # line].
    t.table([
      ["a count of three", "3:", ".,.+2"],
      ["a count of one", "1:", "."],
      ["no count", ":", ""],
      ["a count and typed text", "2:d", ".,.+1d"]
    ]) do |keys|
      cmdline(keys)
    end

    t.finish
  end
end

EditorExOffsetsTest.main if __FILE__ == $0
