require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module EditorCmdlineScratchTest
  # An editor whose one window shows a plugin's scratch buffer after an
  # edit, over a.txt and b.txt.
  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "alpha\n")
    files.put("b.txt", "beta\n")
    h = Carat::Doubles::EditorHarness.default(files, 10, 60)
    h.open("a.txt")
    scratch = Carat::Domain::Buffer.new(lines: ["l"], path: nil, line_ending: "\n")
    scratch.owner = "hello"
    scratch.title = "list"
    h.assembly.buffers.load(scratch)
    scratch.set_lines(0, 1, ["edited"])
    h
  end

  # The path the window shows, whether the editor ended, and whether a.txt
  # on disk is as it was, after the command.
  #: (String) -> Array[untyped] # the rows read are mixed
  def self.after(command)
    h = editor
    h.type(command)
    path = h.buffer.path
    [path.nil? ? "" : path, h.quit?, h.files.get("a.txt") == "alpha\n"]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_cmdline_scratch")

    # Scenario: Edit over an edited scratch buffer under nohidden.
    # Scenario: Exit on an edited scratch buffer.
    # A scratch buffer is never unsaved work, so :e leaves an edited one
    # without E37, also under nohidden, and :x leaves it without writing: rows are [label,
    # command, [the path shown, the editor ended, a.txt unchanged]].
    t.table([
      ["the edited scratch buffer is shown first", "", ["", false, true]],
      [":e opens the file over an edited scratch buffer", ":e b.txt<CR>", ["b.txt", false, true]],
      [":e opens it with nohidden too, as the scratch buffer is not unsaved", ":set nohidden<CR>:e b.txt<CR>", ["b.txt", false, true]],
      [":x ends the editor with no write of an edited scratch buffer", ":x<CR>", ["", true, true]]
    ]) do |command|
      after(command.to_s)
    end

    t.finish
  end
end

EditorCmdlineScratchTest.main if __FILE__ == $0
