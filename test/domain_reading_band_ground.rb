require_relative "../carat/doubles/editor_harness"
require_relative "../carat/plugins/ruby/plugin"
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
# The tokens of a highlighted block are drawn on BAND too, in the band
# layer of their groups, on and off the cursor line.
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

  # A paragraph and a highlighted ruby block holding a blank line.
  DOC = "# Bands\n\nA paragraph line.\n\n```ruby\ndef a\nend\n\ndef b\nend\n```\n"

  # The editor on DOC in a window of rows by cols with the Ruby plugin,
  # its reading view shown, the cursor line on or off, and the cursor on
  # the row that holds "def a" when at_band is set.
  #: (Integer, Integer, untyped, untyped) -> Carat::Doubles::EditorHarness # a table value is mixed
  def self.page(rows, cols, cursorline, at_band)
    files = Carat::Doubles::MemoryFiles.new
    files.put("bands.md", DOC)
    h = Carat::Doubles::EditorHarness.with_plugins(files, rows, cols, [Carat::Plugins::Ruby::Plugin.new])
    h.state.options.cursorline = cursorline
    h.open("bands.md")
    h.type("<Space>dr")
    h.type("#{line_of(h) + 1}G") if at_band
    h
  end

  # The index of the reading view's row that holds "def a".
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.line_of(h)
    i = 0
    while i < h.lines.length
      return i if h.lines[i].include?("def a")
      i += 1
    end
    -1
  end

  # The screen row of the first row of the block, the one that holds "def a".
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.band_row(h)
    i = 0
    while i < h.screen.length
      return i if h.screen[i].to_s.include?("def a")
      i += 1
    end
    -1
  end

  # The band's first and last column in a window of cols columns.
  #: (Integer) -> Integer
  def self.band_first(cols)
    m = (cols - 72) / 2
    m = 2 if m < 2
    m - 2 < 2 ? 2 : m - 2
  end

  #: (Integer) -> Integer
  def self.band_last(cols)
    m = (cols - 72) / 2
    m = 2 if m < 2
    measure = cols - 4 < 72 ? cols - 4 : 72
    last = m + measure + 1
    last > cols - 3 ? cols - 3 : last
  end

  # The cells of the five band rows from the band's first to its last
  # column that are not on the ground of BAND, written row,column, for a
  # theme at 24 bits or at 256 colors.
  #: (Carat::Doubles::EditorHarness, untyped, untyped, Integer) -> Array[String] # a table value is mixed
  def self.off_band(h, theme, at256, cols)
    top = band_row(h)
    ground = at256 ? theme.bg256(H::MARKUP_RAISE) : theme.bg(H::MARKUP_RAISE)
    out = []
    r = top
    while r < top + 5
      c = band_first(cols)
      while c <= band_last(cols)
        hl = h.frame.cell(r, c).hl
        shown = at256 ? theme.bg256(hl) : theme.bg(hl)
        out << "#{r},#{c}" if shown != ground
        c += 1
      end
      r += 1
    end
    out
  end

  # The label of a palette reads on BAND at 3:1 at 24 bits and at 256
  # colors; the theme and the palette are typed, since a literal pair of
  # them would hand the table's untyped values to the signed rows.
  #: (Carat::Testing, Carat::Domain::Theme, Array[Integer]) -> void
  def self.label_held(t, theme, palette)
    faint = T.role_row(palette, S::FAINT)
    band = T.role_row(palette, S::BAND)
    shown = T.contrast(T.shown_256(faint[0], faint[1]), T.shown_256(band[0], band[1]))
    t.assert_equal([true, true], [T.contrast(theme.fg(H::MARKUP_BAND_LABEL), theme.bg(H::MARKUP_BAND_LABEL)) >= 300, shown >= 300], "#{theme.name}: the label is held to 3:1 on BAND at 24 bits and 256 colors")
  end

  #: () -> void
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
    label_held(t, dark, S::CARAT_DARK)
    label_held(t, light, S::CARAT_LIGHT)

    # markdown-reading, scenario "A band's tokens keep the band ground":
    # a highlighted ruby block in both carat palettes, at 24 bits and at
    # 256 colors, with the cursor line off and on and the cursor on the
    # block, in windows of 80, 120, and 160 columns: no cell of the five
    # rows of the block, from the band's first to its last column, is off
    # BAND, and the cell of `def` keeps its group's foreground and
    # attributes.
    t.assert_equal([0x2a2622, 0xf2ede5, 235, 255], [dark.bg(H::MARKUP_RAISE), light.bg(H::MARKUP_RAISE), dark.bg256(H::MARKUP_RAISE), light.bg256(H::MARKUP_RAISE)], "BAND is #2a2622 and #f2ede5, 235 and 255 at 256 colors")
    sizes = [[24, 80], [36, 120], [48, 160]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      [false, true].each do |cursorline|
        h = page(rows, cols, cursorline, cursorline)
        top = band_row(h)
        key = "#{cols} columns, cursor line #{cursorline ? "on" : "off"}"
        t.assert_equal(true, top > 0, "#{key}: the block is on the screen")
        [[dark, false], [dark, true], [light, false], [light, true]].each do |entry|
          theme = entry[0]
          at256 = entry[1]
          t.assert_equal([], off_band(h, theme, at256, cols), "#{key}: #{theme.name} at #{at256 ? "256 colors" : "24 bits"}: every cell of the block's rows is on BAND")
          hl = h.frame.cell(top, (cols - 72) / 2 < 2 ? 2 : (cols - 72) / 2).hl
          group = H.base(hl)
          t.assert_equal([true, theme.fg(group), theme.attr(group)], [group != H::MARKUP_RAISE, theme.fg(hl), theme.attr(hl)], "#{key}: #{theme.name}: the cell of def keeps its group's foreground and attributes")
        end
        if cursorline
          t.assert_equal(H::MARKUP_RAISE + H::CURSOR_LINE_LAYER, h.frame.cell(top, band_first(cols)).hl, "#{key}: the cursor's row is on the cursor line, which keeps BAND")
        end
      end
    end

    # markdown-reading, scenario "A pad row is a row of the band": the
    # cursor stepped with j over the top fill row, the code rows, and the
    # bottom fill row stands on each in turn, every cell of the row from the
    # band's first to its last column keeping BAND with no cursor-line tint.
    pads = page(24, 80, true, false)
    first = line_of(pads) - 1
    pads.type("#{first + 1}G")
    top = band_row(pads) - 1
    off = []
    stepped = []
    7.times do |i|
      stepped << pads.state.window.cursor.row
      c = band_first(80)
      while c <= band_last(80)
        shown = dark.bg(pads.frame.cell(top + i, c).hl)
        off << "#{top + i},#{c}" if shown != dark.bg(H::MARKUP_RAISE)
        c += 1
      end
      pads.type("j")
    end
    t.assert_equal([first, first + 1, first + 2, first + 3, first + 4, first + 5, first + 6], stepped, "j steps through the top fill row, the five code rows, and the bottom fill row")
    t.assert_equal([], off, "every cell of each of the seven rows is on BAND with the cursor line on")

    # A token is drawn on the band ground at 16 colors as the group itself.
    t.assert_equal([dark.bg16(H::KEYWORD), dark.fg16(H::KEYWORD)], [dark.bg16(H::KEYWORD + H::BAND_LAYER), dark.fg16(H::KEYWORD + H::BAND_LAYER)], "at 16 colors a band's token is its group")

    # paint_tokens adds the layer it is given only to an id below the band
    # layer: a band token keeps the band's layer on the cursor line.
    painter = Carat::Adapters::LinePainter.new
    frame = D::Frame.new(rows: 1, cols: 12)
    decoded = D::LineCache.new.fetch("def a end", 4)
    painter.paint_tokens(frame, 0, 0, decoded, 12, 0, [0, 3, H::KEYWORD + H::BAND_LAYER, 4, 1, H::KEYWORD], H::CURSOR_LINE_LAYER, false)
    t.assert_equal([H::KEYWORD + H::BAND_LAYER, H::KEYWORD + H::CURSOR_LINE_LAYER], [frame.cell(0, 1).hl, frame.cell(0, 4).hl], "paint_tokens adds its layer to a group, never to a band token")

    t.finish
  end
end

DomainReadingBandGroundTest.main if __FILE__ == $0
