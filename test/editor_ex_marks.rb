require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module EditorExMarksTest
  # The editor over text with the default configuration, the cursor on
  # row 0.
  #: (untyped) -> Carat::Doubles::EditorHarness # a table value is mixed
  def self.editor(text)
    config = Carat::Doubles::FixedConfig.with("option.number false\noption.relativenumber false\n")
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", text.to_s)
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 10, cols: 60, plugins: [])
    h.open("a.txt")
    h
  end

  # Keys typed on text: the cursor, the message, and the lines after
  # them. Typed: a table value is untyped (docs/spinel-notes.md).
  #: (untyped, untyped) -> Array[untyped] # a table value is mixed
  def self.run(text, keys)
    h = editor(text)
    h.type(keys.to_s)
    [h.cursor, h.message, h.lines.join("|")]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_ex_marks")

    # Rows are [label, [text, keys], [cursor, message, lines]]: the
    # editor sets no named mark yet, so a mark from 'a to 'z is not set.
    t.cases([
      ["two named marks", ["a\nb\nc\n", ":'a,'bd<CR>"], [[0, 0], "E20: Mark not set", "a|b|c"]],
      ["one named mark", ["a\nb\nc\n", ":'ad<CR>"], [[0, 0], "E20: Mark not set", "a|b|c"]],
      ["the last letter", ["a\nb\nc\n", ":.,'zs/a/x/<CR>"], [[0, 0], "E20: Mark not set", "a|b|c"]],
      ["a mark with an offset", ["a\nb\nc\n", ":'a+1d<CR>"], [[0, 0], "E20: Mark not set", "a|b|c"]],
      ["a mark alone", ["a\nb\nc\n", ":'a<CR>"], [[0, 0], "E20: Mark not set", "a|b|c"]],
      ["a mark inside a global", ["x\nb\n", ":g/x/'ad<CR>"], [[0, 0], "E20: Mark not set", "x|b"]],
      ["a mark that is no letter is not implemented", ["a\nb\n", ":'[d<CR>"], [[0, 0], "Not implemented: range '[", "a|b"]],
      ["a global mark is not implemented", ["a\nb\n", ":'Ad<CR>"], [[0, 0], "Not implemented: range 'A", "a|b"]]
    ]) do |input|
      run(input[0], input[1])
    end

    t.finish
  end
end

EditorExMarksTest.main if __FILE__ == $0
