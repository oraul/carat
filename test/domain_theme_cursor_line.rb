require_relative "../carat/doubles/editor_harness"
require_relative "../carat/testing"
require_relative "domain_theme"
require_relative "domain_reading_band_ground"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The cursor line's index at 256 colors (color-themes, requirement "The
# cursor line has an index of its own at 256 colors"): in carat-dark 233
# and in carat-light 230, apart from BAND's 235 and 255 and from the
# page's 234 and 231, so a cursor-lit blank prose row and an empty band
# row read apart, while the 24-bit values and the 16-color attributes stay
# and the contrast rules of the cursor line hold.
module DomainThemeCursorLineTest
  D = Carat::Domain
  H = D::Highlight
  S = D::Themes
  T = DomainThemeTest
  G = DomainReadingBandGroundTest

  # A role's row of a palette as 24-bit hex, 256 index, 16 index.
  #: (Array[Integer], Integer) -> String
  def self.row(palette, role)
    T.row_of_hex(palette, role)
  end

  # The index of the first reading-view row that is empty, after the one
  # that holds the heading.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.blank_line(h)
    i = 1
    while i < h.lines.length
      return i if h.lines[i].strip.empty? && h.lines[i - 1].include?("Bands")
      i += 1
    end
    -1
  end

  # The 256-color background of the cell at a column of a row of the page
  # with the cursor on a blank prose row, the cursor line on, and of the
  # row above the first code row, the band's fill row, as "blank,pad".
  #: (Integer, Integer, Carat::Domain::Theme) -> String
  def self.screen_grounds(rows, cols, theme)
    h = G.page(rows, cols, true, false)
    blank = blank_line(h)
    h.type("#{blank + 1}G")
    top = G.band_row(h)
    offset = top - G.line_of(h)
    lit = h.frame.cell(offset + blank, G.band_first(cols)).hl
    pad = h.frame.cell(top - 1, G.band_first(cols)).hl
    "#{theme.bg256(lit)},#{theme.bg256(pad)}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_theme_cursor_line")
    lit = H::CURSOR_LINE_LAYER
    dark = S.find("carat-dark", "theme", "")
    light = S.find("carat-light", "theme", "")

    # color-themes, scenario "The cursor line has an index of its own at 256 colours".
    # The CURSOR_LINE rows of the two palettes: the 24-bit color and the
    # 16-color index as before, the 256 index given.
    t.assert_equal(["27231f,233,-1", "f1ebe2,230,-1"], [row(S::CARAT_DARK, S::CURSOR_LINE), row(S::CARAT_LIGHT, S::CURSOR_LINE)], "the cursor line rows give 233 and 230 at 256 colors, 24 bits and 16 colors unchanged")

    # The cursor line's ground at the three depths, apart from BAND's and
    # the page's at 256 colors.
    t.table([
      ["dark cursor line", ["dark"], "27231f,233,-1,#{D::Theme::UNDERLINE}"],
      ["light cursor line", ["light"], "f1ebe2,230,-1,#{D::Theme::UNDERLINE}"]
    ]) do |input|
      theme = input[0] == "dark" ? dark : light
      "#{theme.bg(H::CURSOR_LINE).to_s(16)},#{theme.bg256(H::CURSOR_LINE)},#{theme.bg16(H::CURSOR_LINE)},#{theme.attr16(H::CURSOR_LINE)}"
    end
    t.assert_equal([233, 233, 230, 230], [dark.bg256(H::CURSOR_LINE), dark.bg256(H::NORMAL + lit), light.bg256(H::CURSOR_LINE), light.bg256(H::NORMAL + lit)], "a group on the cursor line is drawn on 233 and 230 at 256 colors")
    # The page's indexes are the nearest ones to BG, which the palette
    # leaves to the nearest, and BAND's are given.
    page_dark = Carat::Adapters::SgrTable.index_256(T.role_row(S::CARAT_DARK, S::BG)[0])
    page_light = T.role_row(S::CARAT_LIGHT, S::BG)[1]
    t.assert_equal([234, 231], [page_dark, page_light], "the page's indexes are 234 and 231")
    t.assert_equal([true, true, true, true], [dark.bg256(H::CURSOR_LINE) != dark.bg256(H::MARKUP_RAISE), dark.bg256(H::CURSOR_LINE) != page_dark, light.bg256(H::CURSOR_LINE) != light.bg256(H::MARKUP_RAISE), light.bg256(H::CURSOR_LINE) != page_light], "the cursor line's index differs from BAND's and the page's")

    # Every text group on the cursor line keeps 4.5:1 and every decoration
    # group 3:1 at 256 colors, as the palettes' contrast rows hold.
    t.assert_equal([[], []], [T.low_contrast(dark, true, lit), T.low_contrast(light, true, lit)], "the cursor line's contrast holds at 256 colors")

    # The reading view at 256 colors with the cursor line on: a cursor-lit
    # blank prose row and a band's fill row read apart, in windows of 80,
    # 120, and 160 columns.
    sizes = [[24, 80], [36, 120], [48, 160]]
    sizes.each do |size|
      key = "#{size[1]} columns"
      t.assert_equal("233,235", screen_grounds(size[0], size[1], dark), "#{key}: carat-dark's cursor-lit blank row is 233, the fill row 235")
      t.assert_equal("230,255", screen_grounds(size[0], size[1], light), "#{key}: carat-light's cursor-lit blank row is 230, the fill row 255")
    end

    t.finish
  end
end

DomainThemeCursorLineTest.main if __FILE__ == $0
