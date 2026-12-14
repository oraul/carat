require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The view a link was followed from (markdown-reading, requirement "The
# reading view steps between links and follows them"), the scenario:
# Coming back releases the view followed from.
# The view is kept in the buffer list while no window shows it, and dropped
# from it as any scratch buffer once <C-o> has brought the window back to
# it and a buffer switch leaves it again.
module UseCasesReadingKeptTest
  # A 24 by 80 editor on notes.md, its reading view shown, the cursor on
  # the link to other.md.
  #: () -> Carat::Doubles::EditorHarness
  def self.view_of
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", "# Notes\n\nSee [other](other.md) now.\n")
    files.put("other.md", "# Other\n\ntext\n")
    h = Carat::Doubles::EditorHarness.default(files, 24, 80)
    h.open("notes.md")
    h.type("<Space>dr")
    h.type("]l")
    h
  end

  # The number of listed buffers and whether the view shown is kept, after
  # the keys typed on the view.
  #: (untyped) -> String # a table value is mixed
  def self.after(keys)
    h = view_of
    h.type(keys)
    "#{h.buffer_paths.length} #{h.buffer.kept}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_reading_kept")

    # Rows are [label, keys, expected]: the listed buffers, then kept.
    t.table([
      ["the view followed from stays listed while no window shows it", "<CR>", "4 false"],
      ["<C-o> drops the view of the file left and clears kept on the view back", "<CR><C-o>", "3 false"],
      ["a buffer switch after <C-o> drops the view it leaves", "<CR><C-o>:e other.md<CR>", "2 false"]
    ]) do |keys|
      after(keys)
    end

    t.finish
  end
end

UseCasesReadingKeptTest.main if __FILE__ == $0
