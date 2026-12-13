require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The explorer's cursor row stays visible in light at 256 colors: the
# selection fill it takes (PmenuLabelSel on the sidebar layer) shows a
# color two gray steps (20 on a channel) or more from the sidebar's own
# tone in every light palette, the nearest 256-color index of a pale
# selection landing beside the sidebar's otherwise. Checked at 120 by 36
# with the tree open, in carat-light and carat-blue on a light terminal,
# one_light, and light_plus, and in carat-dark, which keeps its distance.
module AdaptersExplorerLightRowTest
  D = Carat::Domain
  H = D::Highlight

  # An editor of 120 by 36 on b.rb with the tree opened and its cursor on
  # a.md, row 2; row 4 is a blank row of the panel.
  #: () -> Carat::Doubles::EditorHarness
  def self.session
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/home/ada/proj")
    files.put("a.md", "alpha\n")
    files.put("b.rb", "puts 1\n")
    files.put("docs/guide.md", "guide\n")
    config = Carat::Doubles::FixedConfig.with("option.icons ascii\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 36, cols: 120, plugins: Carat::Plugins::Registry.all)
    h.open("b.rb")
    h.type(" ek")
    h
  end

  # The 24-bit color of a 256-color index above the basic 16.
  #: (Integer) -> Integer
  def self.rgb_256(index)
    if index >= 232
      gray = 8 + 10 * (index - 232)
      return (gray << 16) | (gray << 8) | gray
    end
    cube = Carat::Adapters::SgrTable::CUBE
    i = index - 16
    (cube[i / 36] << 16) | (cube[(i / 6) % 6] << 8) | cube[i % 6]
  end

  # The background the terminal shows at 256 colors for the cell group id.
  #: (Carat::Domain::Theme, Integer) -> Integer
  def self.shown(theme, id)
    index = theme.bg256(id)
    rgb = theme.bg(id)
    rgb_256(index < 0 ? Carat::Adapters::SgrTable.index_256(rgb) : index)
  end

  # The largest difference of one channel between two 24-bit colors.
  #: (Integer, Integer) -> Integer
  def self.apart(a, b)
    best = 0
    shift = 0
    while shift < 24
      d = ((a >> shift) & 255) - ((b >> shift) & 255)
      d = -d if d < 0
      best = d if d > best
      shift += 8
    end
    best
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_explorer_light_row")
    h = session
    row = h.frame.hl_at(2, 5)
    panel = h.frame.hl_at(4, 5)
    t.assert_equal([H::SIDEBAR_LAYER + H::POPUP_MENU_LABEL_SELECTED, H::SIDEBAR_LAYER], [row, panel], "the cursor row takes the selection fill and a blank row the panel tone")

    # Scenario: The cursor row stays visible in light at 256 colors.
    [["carat-light", D::TerminalBackground::LIGHT], ["carat-blue", D::TerminalBackground::LIGHT], ["one_light", ""], ["light_plus", ""]].each do |pick|
      theme = D::Themes.find(pick[0].to_s, "theme", pick[1].to_s)
      t.assert_equal(true, apart(shown(theme, row), shown(theme, panel)) >= 20, "the cursor row's fill stands 20 or more from the panel tone on a channel at 256 colors in #{pick[0]}")
    end

    # Scenario: The dark palette keeps its distance.
    theme = D::Themes.find("carat-dark", "theme", "")
    t.assert_equal(true, apart(shown(theme, row), shown(theme, panel)) >= 20, "the cursor row's fill stands 20 or more from the panel tone on a channel at 256 colors in carat-dark")

    t.finish
  end
end

AdaptersExplorerLightRowTest.main if __FILE__ == $0
