require_relative "../carat/doubles/editor_harness"
require_relative "../carat/testing"
require_relative "domain_theme"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The shared groups' Glass warm rows: FloatTitle in the text color, bold;
# PmenuMatch in the accent, regular; MarkupRaw as RAW_FG on RAISE with the
# float layer on RAISE_FLOAT; no `~` past the buffer's end; and the two new
# UI groups StartSparkle and Shadow after SidebarBranch.
module DomainThemeGroupsTest
  D = Carat::Domain
  H = D::Highlight
  S = D::Themes
  T = DomainThemeTest

  # A group's drawn colors and attributes as one string: the 24-bit
  # foreground and background in hex, the attributes, the 256-color
  # foreground and background, the 16-color ones, and the attributes at
  # 16 colors.
  #: (Carat::Domain::Theme, Integer) -> String
  def self.look(theme, id)
    "#{theme.fg(id).to_s(16)},#{theme.bg(id).to_s(16)},#{theme.attr(id)},#{theme.fg256(id)},#{theme.bg256(id)},#{theme.fg16(id)},#{theme.bg16(id)},#{theme.attr16(id)}"
  end

  # The text rows of the editor's frame that start with a tilde, drawn at
  # 10 rows over a file of one line.
  #: () -> Integer
  def self.tilde_rows
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.with(""), rows: 10, cols: 30, plugins: [])
    h.open("a.txt")
    count = 0
    r = 0
    while r < 10
      count += 1 if h.row(r).start_with?("~")
      r += 1
    end
    count
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_theme_groups")
    bold = D::Theme::BOLD

    # Every palette: a float's title in the text color, matched letters in
    # the accent, a code span as RAW_FG on RAISE (RAISE_FLOAT in a float).
    i = 0
    while i < S::NAMES.length
      name = S::NAMES[i]
      palette = S::PALETTES[i]
      theme = S.find(name, "theme", "")
      text = T.role_row(palette, S::FG)[0]
      accent = T.role_row(palette, S::MARK)[0]
      raw = T.role_row(palette, S::RAW_FG)[0]
      raise_bg = T.role_row(palette, S::RAISE)[0]
      raise_float = T.role_row(palette, S::RAISE_FLOAT)[0]
      t.assert_equal([text, bold, bold], [theme.fg(H::FLOAT_TITLE), theme.attr(H::FLOAT_TITLE), theme.attr16(H::FLOAT_TITLE)], "#{name}: FloatTitle is the text color, bold")
      t.assert_equal([accent, 0, bold, text], [theme.fg(H::POPUP_MENU_MATCH), theme.attr(H::POPUP_MENU_MATCH), theme.attr16(H::POPUP_MENU_MATCH), theme.fg(H::POPUP_MENU_MATCH_SELECTED)], "#{name}: PmenuMatch is the accent, regular and bold at 16 colors, PmenuMatchSel the text color")
      t.assert_equal([raw, raise_bg, 0, raise_float], [theme.fg(H::MARKUP_RAW), theme.bg(H::MARKUP_RAW), theme.attr(H::MARKUP_RAW), theme.bg(H::MARKUP_RAW + H::FLOAT_LAYER)], "#{name}: @markup.raw is RAW_FG on RAISE, RAISE_FLOAT in a float")
      i += 1
    end

    # carat-dark and carat-light: the rows as drawn at every depth.
    # Scenario: A float's title and matched letters
    # Scenario: A code span in a float
    dark = S.find("carat-dark", "theme", "")
    light = S.find("carat-light", "theme", "")
    t.table([
      ["dark FloatTitle", [H::FLOAT_TITLE], "ded6ca,2a2622,#{bold},-1,-1,7,0,#{bold}"],
      ["dark PmenuMatch", [H::POPUP_MENU_MATCH], "d97757,2a2622,0,-1,-1,3,0,#{bold}"],
      ["dark @markup.raw", [H::MARKUP_RAW], "ded6ca,2f2b27,0,-1,236,10,-1,0"],
      ["dark @markup.raw in a float", [H::MARKUP_RAW + H::FLOAT_LAYER], "ded6ca,393530,0,-1,-1,10,-1,0"],
      ["dark StartSparkle", [H::START_SPARKLE], "d97757,1f1c19,0,-1,-1,3,0,0"],
      ["dark Shadow", [H::SHADOW], "3a332d,13110f,0,236,232,-1,-1,0"]
    ]) { |input| look(dark, input[0].to_i) }
    t.table([
      ["light FloatTitle", [H::FLOAT_TITLE], "2e2925,fffdf9,#{bold},-1,-1,0,7,#{bold}"],
      ["light PmenuMatch", [H::POPUP_MENU_MATCH], "a94f2c,fffdf9,0,-1,-1,4,7,#{bold}"],
      ["light @markup.raw", [H::MARKUP_RAW], "2e2925,eae3d8,0,-1,254,2,-1,0"],
      ["light @markup.raw in a float", [H::MARKUP_RAW + H::FLOAT_LAYER], "2e2925,eae3d8,0,-1,254,2,-1,0"],
      ["light StartSparkle", [H::START_SPARKLE], "a94f2c,f8f4ee,0,-1,231,4,15,0"],
      ["light Shadow", [H::SHADOW], "c9bdad,e4dcd1,0,250,253,-1,-1,0"]
    ]) { |input| look(light, input[0].to_i) }

    # Scenario: Two new UI groups
    # They follow SidebarBranch, so the syntax groups
    # start at 77, and no plugin token may carry either.
    t.assert_equal([75, 76, 77, "StartSparkle", "Shadow", "Comment"], [H::START_SPARKLE, H::SHADOW, H::SYNTAX_FIRST, H::NAMES[H::START_SPARKLE], H::NAMES[H::SHADOW], H::NAMES[H::SYNTAX_FIRST]], "StartSparkle and Shadow are the ids 75 and 76 after SidebarBranch, Comment the first syntax group")
    t.assert_equal([-1, -1, H::SIDEBAR_BRANCH + 1], [H.token_id("StartSparkle"), H.token_id("Shadow"), H::START_SPARKLE], "no plugin token may name StartSparkle or Shadow")

    # Scenario: Rows past the end draw nothing
    # No row past the buffer's end draws a tilde.
    t.assert_equal(0, tilde_rows, "the rows past the end of a one-line buffer draw nothing")

    t.finish
  end
end

DomainThemeGroupsTest.main if __FILE__ == $0
