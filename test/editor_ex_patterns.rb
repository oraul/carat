require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module EditorExPatternsTest
  # The editor over text with the default configuration, the cursor at
  # row.
  #: (untyped, untyped) -> Carat::Doubles::EditorHarness # a table value is mixed
  def self.editor(text, row)
    config = Carat::Doubles::FixedConfig.with("option.number false\noption.relativenumber false\n")
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", text.to_s)
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 10, cols: 60, plugins: [])
    h.open("a.txt")
    h.state.cursor.move_to(row.to_i, 0)
    h
  end

  # Keys typed on text from a row: the cursor, the message, and the lines
  # after them. Typed: a table value is untyped (docs/spinel-notes.md).
  #: (untyped, untyped, untyped) -> Array[untyped] # a table value is mixed
  def self.run(text, row, keys)
    h = editor(text, row)
    h.type(keys.to_s)
    [h.cursor, h.message, h.lines.join("|")]
  end

  # The range text resolves to on the lines, with the cursor on row, when
  # the search may spend units: [first, last, error]. Typed: a table value
  # is untyped.
  #: (untyped, untyped) -> Array[untyped] # a table value is mixed
  def self.found(text, units)
    buffer = Carat::Domain::Buffer.new(lines: ["a", "b", "a"], path: nil, line_ending: "\n")
    budget = Carat::Domain::SearchBudget.new(left: units.to_i)
    finder = Carat::Domain::RangeFinder.new(buffer: buffer, last_source: "", ignorecase: false, smartcase: false, previous: "", previous_kept: false, budget: budget, enabled: true)
    r = Carat::Domain::ExRange.resolve_with(text.to_s, 0, 3, Carat::Domain::Selection.none, finder)
    [r.first, r.last, r.error]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_ex_patterns")

    # Rows are [label, [text, cursor row, keys], [cursor, message,
    # lines]] over the lines a, foo, b, foo, bar unless the text is
    # another.
    five = "a\nfoo\nb\nfoo\nbar\n"
    t.cases([
      ["a pattern address is the next line holding it", [five, 0, ":/foo/d<CR>"], [[1, 0], "", "a|b|foo|bar"]],
      ["a pattern address going backward", [five, 4, ":?foo?d<CR>"], [[3, 0], "", "a|foo|b|bar"]],
      ["a pattern after the last line wraps to the top", [five, 4, ":/^a/d<CR>"], [[0, 0], "", "foo|b|foo|bar"]],
      ["a pattern backward from the top wraps to the bottom", [five, 0, ":?bar?d<CR>"], [[3, 0], "", "a|foo|b|foo"]],
      ["an offset after a pattern", [five, 0, ":/foo/+1d<CR>"], [[2, 0], "", "a|foo|foo|bar"]],
      ["a range from the cursor to a pattern", [five, 0, ":.,/foo/d<CR>"], [[0, 0], "", "b|foo|bar"]],
      ["a comma searches the second pattern from the cursor", ["a\nfoo\nb\nfoo\n", 0, ":/foo/,/foo/d<CR>"], [[1, 0], "", "a|b|foo"]],
      ["a semicolon searches the second pattern from the first", ["a\nfoo\nb\nfoo\n", 0, ":/foo/;/foo/d<CR>"], [[0, 0], "", "a"]],
      ["a pattern then a command that reads a pattern", [five, 0, ":/foo/s/o/0/<CR>"], [[1, 0], "", "a|f0o|b|foo|bar"]],
      ["a comma inside a pattern", ["x\na,b\ny\n", 0, ":/a,b/d<CR>"], [[1, 0], "", "x|y"]],
      ["an escaped slash inside a pattern", ["x\na/b\ny\n", 0, ":/a\\/b/d<CR>"], [[1, 0], "", "x|y"]],
      ["a pattern alone moves the cursor", [five, 0, ":/bar<CR>"], [[4, 0], "", "a|foo|b|foo|bar"]],
      ["an empty pattern is the last search", [five, 0, "/foo<CR>://d<CR>"], [[3, 0], "", "a|foo|b|bar"]],
      ["an empty pattern with no last search", [five, 0, "://d<CR>"], [[0, 0], "E35: No previous regular expression", "a|foo|b|foo|bar"]],
      ["a pattern that is nowhere", [five, 0, ":/zzz/d<CR>"], [[0, 0], "E486: Pattern not found: zzz", "a|foo|b|foo|bar"]],
      ["a pattern address inside a global", [five, 0, ":g/foo/.,/bar/d<CR>"], [[0, 0], "", "a"]],
      ["a pattern address and a backwards range", [five, 0, ":/bar/,/foo/d<CR>"], [[0, 0], "E493: Backwards range given", "a|foo|b|foo|bar"]]
    ]) do |input|
      run(input[0], input[1], input[2])
    end

    # A search that outspends its budget stops the range. Rows are
    # [label, [text, units], [first, last, error]] over the lines a, b, a
    # with the cursor on row 0.
    t.cases([
      ["a pattern within its budget", ["/b/", 1000], [1, 1, ""]],
      ["a pattern past its budget", ["/b/", 1], [0, 0, "E363: search stopped, pattern too costly here"]],
      ["a pattern that is nowhere", ["/z/", 1000], [0, 0, "E486: Pattern not found: z"]],
      ["a refused pattern", ["/\\(/", 1000], [0, 0, "E54: Unmatched \\("]]
    ]) do |input|
      found(input[0], input[1])
    end

    t.finish
  end
end

EditorExPatternsTest.main if __FILE__ == $0
