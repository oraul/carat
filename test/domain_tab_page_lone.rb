require_relative "../carat/domain/buffer"
require_relative "../carat/domain/tab_page"
require_relative "../carat/domain/window"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainTabPageLoneTest
  D = Carat::Domain

  # A tab page of side-by-side windows, one per letter: f shows a file
  # buffer, s a plugin's scratch buffer.
  #: (String) -> Carat::Domain::TabPage
  def self.page_of(kinds)
    file = D::Buffer.new(lines: ["a"], path: "a.txt", line_ending: "\n")
    scratch = D::Buffer.new(lines: ["l"], path: nil, line_ending: "\n")
    scratch.owner = "hello"
    page = D::TabPage.new(window: D::Window.new(buffer: file))
    page.layout.arrange(0, 0, 23, 80)
    ids = [0]
    i = 1
    while i < kinds.length
      ids << page.layout.split(0, true, 0, 1)
      i += 1
    end
    i = 0
    while i < kinds.length
      page.layout.window_at(ids[i]).show(scratch) if kinds[i, 1] == "s"
      i += 1
    end
    page
  end

  #: (String) -> bool
  def self.lone(kinds)
    page_of(kinds).lone_file_window?
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_tab_page_lone")

    # A tab page holds a lone file window when it has one file window and
    # at least one other: rows are [label, the windows, whether it is lone].
    t.table([
      ["a file window alone is not beside side windows", "f", false],
      ["a file window beside a scratch window is lone", "fs", true],
      ["a scratch window before the file window changes nothing", "sf", true],
      ["a file window between two scratch windows is lone", "sfs", true],
      ["two file windows are not lone", "ff", false],
      ["two file windows and a scratch window are not lone", "ffs", false],
      ["scratch windows alone hold no file window", "ss", false]
    ]) do |kinds|
      lone(kinds.to_s)
    end

    t.finish
  end
end

DomainTabPageLoneTest.main if __FILE__ == $0
