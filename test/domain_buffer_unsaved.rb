require_relative "../carat/domain/buffer"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainBufferUnsavedTest
  D = Carat::Domain

  # A buffer of two lines: a file buffer, or a plugin's scratch buffer,
  # after the edit when edited.
  #: (bool, bool) -> Carat::Domain::Buffer
  def self.buffer(scratch, edited)
    b = D::Buffer.new(lines: ["one", "two"], path: scratch ? nil : "a.txt", line_ending: "\n")
    b.owner = "hello" if scratch
    b.set_lines(0, 1, ["changed"]) if edited
    b
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_buffer_unsaved")

    # A buffer is unsaved work when an edit changed it and it is no scratch
    # buffer, the one rule Quit, QuitAll, :wa, :e, :x, :ls, and the jumps
    # ask: rows are [label, [scratch, edited], [modified, unsaved]].
    t.cases([
      ["an unedited file buffer is not unsaved", [false, false], [false, false]],
      ["an edited file buffer is unsaved", [false, true], [true, true]],
      ["an unedited scratch buffer is not unsaved", [true, false], [false, false]],
      ["an edited scratch buffer is modified but never unsaved", [true, true], [true, false]]
    ]) do |input|
      b = buffer(input[0] == true, input[1] == true)
      [b.modified?, b.unsaved?]
    end

    # A file buffer written back is no longer unsaved.
    saved = buffer(false, true)
    saved.mark_saved
    t.assert_equal(false, saved.unsaved?, "a saved file buffer is not unsaved")

    t.finish
  end
end

DomainBufferUnsavedTest.main if __FILE__ == $0
