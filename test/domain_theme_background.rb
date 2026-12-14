require_relative "../carat/domain/themes"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainThemeBackgroundTest
  D = Carat::Domain
  H = D::Highlight
  DARK = D::TerminalBackground::DARK
  LIGHT = D::TerminalBackground::LIGHT
  UNKNOWN = D::TerminalBackground::UNKNOWN

  # The name of the palette Themes.find draws for an option name, an
  # option.background word, and a reported background, with whether it
  # paints its background.
  #: (String, String, String) -> String
  def self.picked(name, background, reported)
    theme = D::Themes.find(name, background, reported)
    "#{theme.name}|#{theme.paints_background?}"
  end

  #: (Array[untyped], Integer) -> String # a table value is mixed
  def self.part(input, index)
    input[index].to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_theme_background")

    # Scenarios "The reported background picks the carat palette", "No
    # report keeps the named palette", and "The other palettes ignore the
    # report" (color-themes): rows are [label, [option.theme,
    # option.background, reported], "palette|paints"].
    t.table([
      ["The reported background picks the carat palette: a light report gives carat-light", ["carat-dark", "theme", LIGHT], "carat-light|true"],
      ["The reported background picks the carat palette: a dark report gives carat-dark", ["carat-dark", "theme", DARK], "carat-dark|true"],
      ["The reported background picks the carat palette: carat-light under a dark report is carat-dark", ["carat-light", "theme", DARK], "carat-dark|true"],
      ["The reported background picks the carat palette: carat-light under a light report", ["carat-light", "theme", LIGHT], "carat-light|true"],
      ["No report keeps the named palette: carat-dark", ["carat-dark", "theme", UNKNOWN], "carat-dark|true"],
      ["No report keeps the named palette: carat-light", ["carat-light", "theme", UNKNOWN], "carat-light|true"],
      ["No report keeps the named palette: a word that is no report", ["carat-light", "theme", "sepia"], "carat-light|true"],
      ["No report keeps the named palette: an unknown name is carat-dark", ["nope", "theme", UNKNOWN], "carat-dark|true"],
      ["The reported background picks the carat palette: an unknown name is carat-dark, then the report", ["nope", "theme", LIGHT], "carat-light|true"],
      ["The other palettes ignore the report: one_dark under a light report", ["one_dark", "theme", LIGHT], "one_dark|true"],
      ["The other palettes ignore the report: one_light under a dark report", ["one_light", "theme", DARK], "one_light|true"],
      ["The other palettes ignore the report: dark_plus under a light report", ["dark_plus", "theme", LIGHT], "dark_plus|true"],
      ["The other palettes ignore the report: light_plus under a dark report", ["light_plus", "theme", DARK], "light_plus|true"],
      ["option.background terminal still leaves the colors to the terminal: a light report", ["carat-dark", "terminal", LIGHT], "carat-light|false"],
      ["option.background terminal still leaves the colors to the terminal: no report", ["carat-dark", "terminal", UNKNOWN], "carat-dark|false"]
    ]) { |input| picked(part(input, 0), part(input, 1), part(input, 2)) }

    # A light report paints carat-light's own background and text color.
    light = D::Themes.find("carat-light", "theme", UNKNOWN)
    reported = D::Themes.find("carat-dark", "theme", LIGHT)
    t.assert_equal([light.bg(H::NORMAL), light.fg(H::NORMAL), light.bg256(H::NORMAL)], [reported.bg(H::NORMAL), reported.fg(H::NORMAL), reported.bg256(H::NORMAL)], "The reported background picks the carat palette: the light report paints carat-light's Normal")
    dark = D::Themes.find("carat-dark", "theme", UNKNOWN)
    t.assert_true(dark.bg(H::NORMAL) != reported.bg(H::NORMAL), "The reported background picks the carat palette: the light report paints another background than carat-dark's")

    t.finish
  end
end

DomainThemeBackgroundTest.main if __FILE__ == $0
