require_relative "../carat/domain/options"
require_relative "../carat/testing"
require_relative "domain_theme"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainThemeBlueTest
  D = Carat::Domain
  H = D::Highlight
  T = DomainThemeTest
  DARK = D::TerminalBackground::DARK
  LIGHT = D::TerminalBackground::LIGHT

  # The theme of carat-blue for a report and a background word.
  #: (String, String) -> Carat::Domain::Theme
  def self.blue(reported, background)
    D::Themes.find("carat-blue", background, reported)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_theme_blue")

    # Scenario: carat-blue is a shipped theme. One name that is known, one
    # more than the six, whose two arrays hold the 50 roles of today and the seven new ones.
    t.assert_equal([7, true, "carat-blue", "carat-blue"], [D::Themes::NAMES.length, D::Themes.known?("carat-blue"), blue("", "theme").name, blue(LIGHT, "theme").name], "carat-blue is a shipped theme: one more name, known, whichever variant is drawn")
    t.assert_equal([228, 228], [D::Themes::CARAT_BLUE_DARK.length, D::Themes::CARAT_BLUE_LIGHT.length], "carat-blue is a shipped theme: two arrays of today's 50 roles and the seven new ones")
    t.assert_equal(true, D::Themes::PALETTES[D::Themes::NAMES.index("carat-blue").to_i].equal?(D::Themes::CARAT_BLUE_DARK), "carat-blue is a shipped theme: the lookup holds the dark array beside its name")

    # carat-blue keeps today's values, every one unchanged: the rows below
    # are today's CARAT_DARK and CARAT_LIGHT.
    dark = D::Themes::CARAT_BLUE_DARK
    light = D::Themes::CARAT_BLUE_LIGHT
    t.table([
      ["dark BG", [D::Themes::BG], "1b1d26,-1,0"],
      ["dark FG", [D::Themes::FG], "c8ccd8,-1,7"],
      ["dark PANEL", [D::Themes::PANEL], "2e3346,-1,7"],
      ["dark MARK", [D::Themes::MARK], "7fa6ff,-1,12"],
      ["dark PANEL_NC", [D::Themes::PANEL_NC], "15171e,233,7"],
      ["dark FLOAT", [D::Themes::FLOAT], "15171e,-1,0"],
      ["dark SELECTION", [D::Themes::SELECTION], "323a55,-1,-1"],
      ["dark CURSOR_LINE", [D::Themes::CURSOR_LINE], "21242f,-1,-1"],
      ["dark RED", [D::Themes::RED], "f27a8a,-1,9"],
      ["dark BLUE", [D::Themes::BLUE], "7fa6ff,-1,12"],
      ["dark COMMENT", [D::Themes::COMMENT], "9298ab,-1,8"],
      ["dark KEYWORD", [D::Themes::KEYWORD], "c99bff,-1,13"],
      ["dark STRING", [D::Themes::STRING], "8fd18b,-1,10"]
    ]) { |input| row_of_hex(dark, input[0].to_i) }
    t.table([
      ["light BG", [D::Themes::BG], "fbfbfd,-1,15"],
      ["light FG", [D::Themes::FG], "2f3340,-1,0"],
      ["light PANEL", [D::Themes::PANEL], "e3e6ef,-1,7"],
      ["light MARK", [D::Themes::MARK], "2c58d0,-1,4"],
      ["light PANEL_NC", [D::Themes::PANEL_NC], "eceef3,-1,7"],
      ["light FLOAT", [D::Themes::FLOAT], "eceef3,-1,7"],
      ["light SELECTION", [D::Themes::SELECTION], "c2ccef,-1,-1"],
      ["light CURSOR_LINE", [D::Themes::CURSOR_LINE], "f2f3f7,-1,-1"],
      ["light RED", [D::Themes::RED], "bf1f3c,-1,1"],
      ["light BLUE", [D::Themes::BLUE], "2c58d0,-1,4"],
      ["light COMMENT", [D::Themes::COMMENT], "5c6173,-1,8"],
      ["light KEYWORD", [D::Themes::KEYWORD], "962cad,-1,5"],
      ["light STRING", [D::Themes::STRING], "2b7330,-1,2"]
    ]) { |input| row_of_hex(light, input[0].to_i) }

    # The variant follows the report by task 1's rule: a light report gives
    # today's light array, a dark report or none today's dark one, and the
    # terminal's background option still leaves BG to the terminal.
    t.assert_equal([0xfbfbfd, 0x1b1d26, 0x1b1d26, -1, -1], [blue(LIGHT, "theme").bg(H::NORMAL), blue(DARK, "theme").bg(H::NORMAL), blue("", "theme").bg(H::NORMAL), blue(LIGHT, "terminal").bg(H::NORMAL), blue("", "terminal").bg(H::NORMAL)], "carat-blue's variant follows the report: light, dark, none, and the terminal's own background")
    t.assert_equal([0x2c58d0, 0x7fa6ff], [blue(LIGHT, "theme").fg(H::POPUP_MENU_MARK_SELECTED), blue("", "theme").fg(H::POPUP_MENU_MARK_SELECTED)], "carat-blue's variant follows the report: the accent of each variant")

    # The contrast rules every palette passes, on the light variant, which
    # the loops over the names of test/domain_theme.rb do not reach (they
    # draw the dark one).
    [false, true].each do |at256|
      depth = at256 ? "256 colors" : "24 bits"
      theme = blue(LIGHT, "theme")
      t.assert_equal([], T.low_contrast(theme, at256, 0), "carat-blue light at #{depth}")
      t.assert_equal([], T.low_contrast(theme, at256, H::CURSOR_LINE_LAYER), "carat-blue light on the cursor line at #{depth}")
      t.assert_equal([], T.float_low_contrast(theme, at256), "carat-blue light in a float at #{depth}")
      t.assert_equal([], T.selected_low_contrast(theme, at256), "carat-blue light's selected menu row at #{depth}")
      t.assert_equal([], T.guide_order(theme, at256, 0), "carat-blue light's guides order below Comment at #{depth}")
      t.assert_equal([], T.border_low(theme, at256, 0), "carat-blue light's border stays apart from the float at #{depth}")
    end
    D::Themes::BACKGROUNDS.each do |background|
      t.assert_equal([], T.selected_16(blue(LIGHT, background)), "carat-blue light's selected menu row at 16 colors on the #{background}'s background")
    end

    # Scenario: carat-blue is a shipped theme, in a configuration line.
    config = D::Config.new
    config.read(".caratrc", "option.theme carat-blue\n", false)
    options = D::Options.from_config(config)
    t.assert_equal(["carat-blue", []], [options.theme, config.report], "carat-blue is a shipped theme: option.theme names it and no problem is reported")

    t.finish
  end

  # A role's row of a palette, which the table passes by role number; the
  # 24-bit color is in hex.
  #: (Array[Integer], Integer) -> String
  def self.row_of_hex(palette, role)
    row = T.role_row(palette, role)
    "#{row[0].to_s(16)},#{row[1]},#{row[2]}"
  end
end

DomainThemeBlueTest.main if __FILE__ == $0
