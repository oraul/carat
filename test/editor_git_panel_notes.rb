require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git panel's note rows, the No changes sentence of a clean tree and
# the sentence of a failed status, are empty states (docs/design.md
# section 6: an empty surface says one dim sentence and nothing else fills
# the space): one dim token over the whole line, so the cursor stands on
# the row without the cursor-row fill, the bar, or a bold label, the edge
# cell staying on the panel tone. Checked at 80 by 24, 120 by 36, and 160
# by 48, the panel at the sidebar width 24, 33, and 36.
# Scenario: A note row takes no cursor-row fill.
module EditorGitPanelNotesTest
  H = Carat::Domain::Highlight
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"

  # A trusted editor of the size over a.txt in a repository at /project with
  # the git plugin alone, the panel opened over the status; a status of nil
  # runs past its deadline.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, status)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(CONFIG, "")
    if status.nil?
      h.processes.time_out(STATUS)
    else
      h.processes.script(STATUS, status)
    end
    h.open("a.txt")
    h.type(" gs")
    h.wait
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_panel_notes")
    sizes = [[24, 80, 24], [36, 120, 33], [48, 160, 36]]
    side = H::SIDEBAR_LAYER

    # Scenario: The No changes row takes no cursor-row fill.
    sizes.each do |size|
      h = session(size[0], size[1], "")
      edge = size[1] - size[2] - 1
      at = edge + 1
      t.assert_equal(["No changes"], [h.assembly.buffers.buffer_at(h.assembly.buffers.count - 1).lines[0]], "a clean tree lists No changes at #{size[1]}")
      t.assert_equal([side, side + H::COMMENT, side], [h.frame.hl_at(1, edge), h.frame.hl_at(1, at), h.frame.hl_at(1, size[1] - 1)], "the No changes row is dim on the panel tone, no bar and no fill, at #{size[1]}")
    end

    # Scenario: A failed status row takes no cursor-row fill.
    h = session(36, 120, nil)
    edge = 120 - 33 - 1
    t.assert_equal([side, side], [h.frame.hl_at(1, edge), h.frame.hl_at(1, 119)], "a failed status row takes no bar and no fill")
    t.assert_equal(H::COMMENT, H.base(h.frame.hl_at(1, edge + 1)), "a failed status row is dim")

    t.finish
  end
end

EditorGitPanelNotesTest.main if __FILE__ == $0
