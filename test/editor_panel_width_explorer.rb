require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The explorer opens at clamp(cols - 87, 24, 36) cells plus the layout's
# 1-cell edge (docs/design.md section 8): 24 + 1 at 80 columns, 33 + 1 at
# 120, 36 + 1 at 160, an explicit plugin.explorer.width winning. Checked on
# the windows at 80 by 24, 120 by 36, and 160 by 48.
module EditorPanelWidthExplorerTest
  # An editor on a.md of the size with the registry's plugins and the
  # configuration lines over the defaults, the tree opened.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, lines)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.md", "alpha\n")
    files.put("b.rb", "puts 1\n")
    config = Carat::Doubles::FixedConfig.with("option.icons ascii\n#{lines}")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: Carat::Plugins::Registry.all)
    h.open("a.md")
    h.type(" e")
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

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_panel_width_explorer")

    # Scenario: Enabled with its options.
    h = session(24, 80, "")
    t.assert_equal("0", h.plugins.option("explorer", "width"), "the explorer's width option reads 0 in the shipped configuration, the rule")

    # Scenario: The width follows the screen.
    sizes = [[24, 80, 24, 49], [36, 120, 33, 80], [48, 160, 36, 117]]
    sizes.each do |size|
      h = session(size[0], size[1], "")
      w = size[2]
      t.assert_equal([[0, w], [w + 1, size[1] - w - 1]], shape(h), "the tree is #{w} cells and the file window starts at col #{w + 1} at #{size[1]}")
    end

    # Scenario: An explicit width wins.
    h = session(36, 120, "plugin.explorer.width 30\n")
    t.assert_equal([[0, 30], [31, 89]], shape(h), "plugin.explorer.width 30 wins at 120")
    h = session(36, 120, "plugin.explorer.width 40\n")
    t.assert_equal([[0, 40], [41, 79]], shape(h), "plugin.explorer.width 40 wins over the rule at 120")

    # Scenario: Disabled by the configuration.
    h = session(24, 80, "plugin.explorer.enabled false\n")
    t.assert_equal([[0, 80]], shape(h), "plugin.explorer.enabled false opens no tree window")

    t.finish
  end
end

EditorPanelWidthExplorerTest.main if __FILE__ == $0
