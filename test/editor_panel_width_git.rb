require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git status panel takes the sidebar rule clamp(cols - 87, 24, 36)
# cells plus the layout's 1-cell edge (docs/design.md section 8): 24 + 1 at
# 80 columns, 33 + 1 at 120, 36 + 1 at 160, an explicit plugin.git.width of
# at least 12 winning. Checked on the windows and the rows' length at 80 by
# 24, 120 by 36, and 160 by 48.
module EditorPanelWidthGitTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  CHANGES = " M a.txt\0A  b.txt\0"

  # A trusted editor of the size over a.txt in a repository at /project with
  # the git plugin alone, the panel opened under the configuration lines.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, lines)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n#{lines}")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, CHANGES)
    h.open("a.txt")
    h.type(" gs")
    h.wait
    h
  end

  # Every window as [col, columns].
  #: (Carat::Doubles::EditorHarness) -> Array[untyped] # the rows read are mixed
  def self.shape(h)
    layout = h.state.tab.layout
    out = []
    layout.leaves.each do |id|
      w = layout.window_at(id)
      out << [w.col, w.width]
    end
    out
  end

  # The lengths of the panel's rows.
  #: (Carat::Doubles::EditorHarness) -> Array[Integer]
  def self.row_lengths(h)
    s = h.assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      return b.lines.map { |line| line.length } if b.title == "git"
      i += 1
    end
    [0]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_panel_width_git")

    # Scenario: The status panel takes the sidebar width.
    sizes = [[24, 80, 24], [36, 120, 33], [48, 160, 36]]
    sizes.each do |size|
      h = session(size[0], size[1], "")
      w = size[2]
      cols = size[1].to_i
      t.assert_equal([[0, cols - w - 1], [cols - w, w]], shape(h), "the panel is #{w} cells at the right, #{w + 1} with its edge, at #{cols}")
      t.assert_equal([6, w, 7, w], row_lengths(h), "the panel's rows are #{w} cells, its two headings short, at #{cols}")
    end

    # Scenario: The status panel takes the sidebar width, an explicit width wins.
    h = session(36, 120, "plugin.git.width 30\n")
    t.assert_equal([[[0, 89], [90, 30]], [6, 30, 7, 30]], [shape(h), row_lengths(h)], "plugin.git.width 30 wins at 120")
    h = session(36, 120, "plugin.git.width 5\n")
    t.assert_equal([[0, 86], [87, 33]], shape(h), "a width under 12 is no width: the rule applies")

    t.finish
  end
end

EditorPanelWidthGitTest.main if __FILE__ == $0
