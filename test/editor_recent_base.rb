require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Moving the working directory of the MemoryFiles stands in for :cd.
module EditorRecentBaseTest
  # /p with two files and /q with one.
  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/p")
    files.put("lib/alpha.rb", "a = 1\n")
    files.put("lib/beta.rb", "b = 2\n")
    files.put("/q/x.rb", "x = 9\n")
    files
  end

  # An editor started on lib/alpha.rb in /p.
  #: (Carat::Doubles::MemoryFiles) -> Carat::Doubles::EditorHarness
  def self.start(files)
    h = Carat::Doubles::EditorHarness.default(files, 24, 80)
    h.open("lib/alpha.rb")
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_recent_base")

    # Scenario: A buffer shown again after a directory change keeps its path.
    # A buffer keeps the directory it was opened in: shown again after the
    # working directory changed, it is recorded where it was opened.
    files = disk
    h = start(files)
    files.move_to("/q")
    h.type(":e x.rb<CR>:e lib/alpha.rb<CR>")
    t.assert_equal(["lib/alpha.rb", ["/p/lib/alpha.rb", "/q/x.rb"]], [h.buffer.path_text, h.assembly.buffers.recent], "a buffer shown again after a working directory change is recorded against the directory it was opened in")

    # A file opened after the change is recorded against the new directory.
    files = disk
    h = start(files)
    files.move_to("/q")
    h.type(":e x.rb<CR>")
    t.assert_equal(["/q/x.rb", "/p/lib/alpha.rb"], h.assembly.buffers.recent, "a file opened after the change is recorded against the new directory")

    # A buffer that was never opened by a file open keeps the list's base.
    files = disk
    h = start(files)
    lone = Carat::Domain::Buffer.new(lines: ["z"], path: "z.rb", line_ending: "\n")
    h.assembly.buffers.base = "/r"
    h.assembly.buffers.load(lone)
    t.assert_equal(["/r/z.rb", "/p/lib/alpha.rb"], h.assembly.buffers.recent, "a buffer no file open made takes the base of the list")

    t.finish
  end
end

EditorRecentBaseTest.main if __FILE__ == $0
