require_relative "../carat/testing"
require_relative "domain_theme"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The reading view's code band is drawn on BAND, a ground of its own, in
# every palette: @markup.raise is the text color on it, its label faint on
# it, a row of it carries no cursor-line tint (the group owns its ground,
# so the cursor-line layer keeps BAND), and at 16 colors there is no band.
module DomainReadingBandGroundTest
  D = Carat::Domain
  H = D::Highlight
  S = D::Themes
  T = DomainThemeTest

  # A group's drawn background at the three depths and its attributes at
  # 16 colors, as one string.
  #: (Carat::Domain::Theme, Integer) -> String
  def self.ground(theme, id)
    "#{theme.bg(id).to_s(16)},#{theme.bg256(id)},#{theme.bg16(id)},#{theme.attr16(id)}"
  end

  def self.main
    t = Carat::Testing.new("domain_reading_band_ground")
    lit = H::CURSOR_LINE_LAYER

    # Scenario: The band's ground and its cursor row
    # Every palette: the raise is the text color on BAND, the label faint
    # on BAND, and the cursor line's layer keeps BAND for both.
    i = 0
    while i < S::NAMES.length
      name = S::NAMES[i]
      palette = S::PALETTES[i]
      theme = S.find(name, "theme", "")
      band = T.role_row(palette, S::BAND)[0]
      text = T.role_row(palette, S::FG)[0]
      faint = T.role_row(palette, S::FAINT)[0]
      t.assert_equal([text, band, 0, faint, band], [theme.fg(H::MARKUP_RAISE), theme.bg(H::MARKUP_RAISE), theme.attr(H::MARKUP_RAISE), theme.fg(H::MARKUP_BAND_LABEL), theme.bg(H::MARKUP_BAND_LABEL)], "#{name}: the raise is the text color on BAND, its label faint on BAND")
      t.assert_equal([band, band], [theme.bg(H::MARKUP_RAISE + lit), theme.bg(H::MARKUP_BAND_LABEL + lit)], "#{name}: a band row on the cursor line keeps BAND, with no cursor-line tint")
      i += 1
    end

    # carat-dark and carat-light: the ground at 24 bits, 256 colors, and
    # 16 colors, and the attributes at 16 colors, where no band is drawn.
    dark = S.find("carat-dark", "theme", "")
    light = S.find("carat-light", "theme", "")
    t.table([
      ["dark raise", [H::MARKUP_RAISE], "2a2622,235,-1,0"],
      ["dark label", [H::MARKUP_BAND_LABEL], "2a2622,235,-1,0"],
      ["dark raise on the cursor line", [H::MARKUP_RAISE + lit], "2a2622,235,-1,0"]
    ]) { |input| ground(dark, input[0].to_i) }
    t.table([
      ["light raise", [H::MARKUP_RAISE], "f2ede5,255,-1,0"],
      ["light label", [H::MARKUP_BAND_LABEL], "f2ede5,255,-1,0"],
      ["light raise on the cursor line", [H::MARKUP_RAISE + lit], "f2ede5,255,-1,0"]
    ]) { |input| ground(light, input[0].to_i) }

    # The cursor line's tint is another color than BAND in the two carat
    # palettes, so keeping BAND there is a choice the layer makes.
    t.assert_equal([true, true], [T.role_row(S::CARAT_DARK, S::CURSOR_LINE)[0] != T.role_row(S::CARAT_DARK, S::BAND)[0], T.role_row(S::CARAT_LIGHT, S::CURSOR_LINE)[0] != T.role_row(S::CARAT_LIGHT, S::BAND)[0]], "carat-dark and carat-light tint the cursor line apart from BAND")

    # The label reads on BAND at 3:1 in the two carat palettes, at 24 bits
    # and at 256 colors, as the reading marks are held.
    pair = [[dark, S::CARAT_DARK], [light, S::CARAT_LIGHT]]
    pair.each do |entry|
      theme = entry[0]
      palette = entry[1]
      faint = T.role_row(palette, S::FAINT)
      band = T.role_row(palette, S::BAND)
      shown = T.contrast(T.shown_256(faint[0], faint[1]), T.shown_256(band[0], band[1]))
      t.assert_equal([true, true], [T.contrast(theme.fg(H::MARKUP_BAND_LABEL), theme.bg(H::MARKUP_BAND_LABEL)) >= 300, shown >= 300], "#{theme.name}: the label is held to 3:1 on BAND at 24 bits and 256 colors")
    end

    t.finish
  end
end

DomainReadingBandGroundTest.main if __FILE__ == $0
