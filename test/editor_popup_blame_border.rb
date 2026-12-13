require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The blame float's anchor under every option.winborder (docs/design.md
# section 9): the plugin asks the host for the frame it draws and stands its
# box that frame's edge and padding left of the cursor, so its first text
# column is the cursor column under single, double, solid, and none alike.
# Checked at 80 by 24, 120 by 36, and 160 by 48, on the placed float.
module EditorPopupBlameBorderTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  SHA = "1a2b3c4d5e6f708192a3b4c5d6e7f80910111213"
  WHOLE = "#{SHA} 2 2 1\nauthor Ann Lee\nauthor-mail <ann>\nauthor-time 1764630000\nauthor-tz +0200\ncommitter Ann Lee\ncommitter-mail <ann>\ncommitter-time 1764630000\ncommitter-tz +0200\nsummary fix the thing\nfilename a.txt\n\ttwo\n"

  # A trusted editor over a.txt at the size, git answering what a blame of
  # line 2 needs.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.editor(rows, cols, style)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/project")
    files.put("/project/a.txt", "one\ntwo words\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\noption.winborder #{style}\n")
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
    t = Carat::Testing.new("editor_popup_blame_border")

    # Scenario "The blame float's first text column is the cursor's under every border style"
    # (the edge is 0 under none and 1 otherwise).
    styles = [["single", 1], ["double", 1], ["solid", 1], ["none", 0]]
    sizes = [[24, 80], [36, 120], [48, 160]]
    styles.each do |pair|
      style = pair[0]
      edge = pair[1]
      sizes.each do |size|
        rows = size[0].to_i
        cols = size[1].to_i
        h = editor(rows, cols, style)
        h.type("j2l gb")
        h.wait
        box = float(h)
        window = h.state.tab.layout_window
        cursor = window.col + window.gutter_width(h.state.options) + window.cursor.col - window.left
        t.assert_equal(cursor, box.window.col, "the first text column of the blame is the cursor column under #{style} at #{cols}")
        t.assert_equal(cursor - edge - 1, box.box_left, "the blame box stands #{edge + 1} cell(s) left of the cursor under #{style} at #{cols}")
      end
    end

    t.finish
  end
end

EditorPopupBlameBorderTest.main if __FILE__ == $0
