require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The blame float of the git plugin (docs/design.md section 9): its labels
# are padded to 7 cells plus 2, so the values of the four rows start in one
# column, 9 cells after the first text column, and its box stands two cells
# left of the cursor, its first text column the cursor column. Checked at
# 80 by 24, 120 by 36, and 160 by 48, on the rows of the float and on the
# cells it draws.
module EditorPopupBlameTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  SHA = "1a2b3c4d5e6f708192a3b4c5d6e7f80910111213"
  WHOLE = "#{SHA} 2 2 1\nauthor Ann Lee\nauthor-mail <ann>\nauthor-time 1764630000\nauthor-tz +0200\ncommitter Ann Lee\ncommitter-mail <ann>\ncommitter-time 1764630000\ncommitter-tz +0200\nsummary fix the thing\nfilename a.txt\n\ttwo\n"
  ROWS = ["commit   1a2b3c4d", "author   Ann Lee", "date     2025-12-02", "summary  fix the thing"]
  VALUES = ["1", "A", "2", "f"]

  # A trusted editor over a.txt at the size, git answering what a blame of
  # line 2 needs.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.editor(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/project")
    files.put("/project/a.txt", "one\ntwo words\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows, cols: cols, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script("#{SAFE} --no-optional-locks rev-parse --show-toplevel", "/project\n")
    h.processes.script("#{SAFE} --literal-pathspecs -C /project --no-optional-locks ls-files --error-unmatch -z -- a.txt", "a.txt\0")
    h.processes.script("#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$", "")
    h.processes.script("#{SAFE} -C /project --no-optional-locks rev-parse --verify --quiet HEAD", "0123456789abcdef\n")
    h.processes.script("#{SAFE} -C /project --no-optional-locks cat-file -t HEAD:./a.txt", "blob\n")
    h.processes.script("#{SAFE} -C /project --no-optional-locks blame --porcelain --no-textconv -L 2,2 -- a.txt", WHOLE)
    h.open("a.txt")
    h
  end

  # The float of the current tab page.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::FloatWindow
  def self.float(h)
    floats = h.state.tab.floats
    floats.at(floats.count - 1)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_popup_blame")

    # Scenario "The blame values share a column".
    sizes = [[24, 80], [36, 120], [48, 160]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      h = editor(rows, cols)
      h.type("j2l gb")
      h.wait
      box = float(h)
      lines = box.window.buffer.lines
      t.assert_equal(ROWS, lines, "the labels are padded to 7 cells plus 2 at #{cols}")
      window = h.state.tab.layout_window
      cursor = window.col + window.gutter_width(h.state.options) + window.cursor.col - window.left
      t.assert_equal([cursor, cursor - 2], [box.window.col, box.box_left], "the blame box is two cells left of the cursor at #{cols}")
      i = 0
      while i < 4
        text = h.screen[box.window.row + i].to_s
        t.assert_equal(VALUES[i], text[box.window.col + 9, 1].to_s, "the value of row #{i} starts 9 cells after the label column at #{cols}")
        t.assert_equal(" ", text[box.window.col + 8, 1].to_s, "the cell before the value of row #{i} is a space at #{cols}")
        i += 1
      end
    end

    t.finish
  end
end

EditorPopupBlameTest.main if __FILE__ == $0
