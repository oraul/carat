require_relative "highlight"
require_relative "terminal_background"
require_relative "theme"

module Carat
  module Domain
    # The palettes Carat ships, chosen by the option.theme line: Carat's
    # own carat-dark, the default, and carat-light, then carat-blue, the
    # blue palettes they were, then one_dark and dark_plus for a dark
    # terminal and one_light and light_plus for a light one. A palette is a color per
    # role: rows of the role, its 24-bit color, its 256-color index (-1
    # for the nearest one, given only where the nearest would lose
    # contrast or hue), and its index among the 16 basic colors (-1 for
    # none), given by hand as Vim themes give ctermfg. GROUPS says which
    # role colors each group, the same for every palette, with the
    # group's attributes and its attributes at 16 colors, so each
    # palette's own colors, its syntax colors included, reach every group.
    # The background option decides who paints the background:
    # "terminal" leaves Normal and the palette's text color to the
    # terminal, "theme" paints them under every cell. Every text group
    # meets WCAG AA contrast on the palette's background and on its
    # cursor line, which test/domain_theme.rb checks. They are Ruby rather
    # than configuration lines because the configuration only names one;
    # user themes are in the backlog.
    module Themes
      DEFAULT = "carat-dark"
      NAMES = ["carat-dark", "carat-light", "carat-blue", "one_dark", "one_light", "dark_plus", "light_plus"]
      BACKGROUNDS = ["terminal", "theme"]

      # The color roles of a palette.
      BG = 0
      FG = 1
      DIM = 2
      FAINT = 3
      PANEL = 4
      PANEL_FG = 5
      PANEL_NC = 6
      FLOAT = 7
      SELECTION = 8
      CURSOR_LINE = 9
      SEARCH = 10
      INC_SEARCH = 11
      ON_ACCENT = 12
      RED = 13
      ORANGE = 14
      YELLOW = 15
      GREEN = 16
      CYAN = 17
      BLUE = 18
      PURPLE = 19
      DIFF_ADD = 20
      DIFF_CHANGE = 21
      DIFF_DELETE = 22
      DIFF_TEXT = 23
      COMMENT = 24
      KEYWORD = 25
      CONTROL = 26
      FUNCTION = 27
      TYPE = 28
      STRING = 29
      NUMBER = 30
      CONSTANT = 31
      OPERATOR = 32
      PREPROC = 33
      SPECIAL = 34
      IDENTIFIER = 35
      ESCAPE = 36
      # Text on a strong accent (the mode pills):
      # the palette's background color, kept when the terminal paints its
      # own background.
      ON_STRONG = 37
      # The accents of the status bar's language server slot and
      # diagnostics counts, picked per palette to read on its PANEL
      # background: at 16 colors, under xterm's default colors, an accent
      # no basic color reads in takes the bar's own text color.
      PANEL_YELLOW = 38
      PANEL_GREEN = 39
      PANEL_RED = 40
      PANEL_BLUE = 41
      PANEL_CYAN = 42
      # The indent guides, apart from the text roles so they recede
      # behind the text: every guide, and the guide of the cursor's block.
      # The whitespace marks of option.list take GUIDE too.
      GUIDE = 43
      GUIDE_SCOPE = 44
      # The float border, apart from the text roles so it frames a float
      # without reading as text, and the text on the search tint, black at
      # 16 colors where the tint is a bright basic color.
      BORDER = 45
      ON_SEARCH = 46
      # The status bar's quiet text, apart from DIM so it reads on PANEL at
      # 4.5:1 or more, where DIM is held to the editor's background.
      PANEL_DIM = 47
      # The bar of a selected list row, drawn on SELECTION: the palette's
      # blue, or a lighter one where the blue reads below 3:1 on its
      # selection (dark_plus).
      MARK = 48
      # The text of TabLineName, bold on PANEL_NC: the palette's text
      # color, black at 16 colors where PANEL_NC is the basic light gray
      # and the text color would not read on it.
      TAB_NAME = 49
      # The ground of a code span, the same inside a float, the depth step
      # under a modal float and the glyph drawn on it, the text of a code
      # span, the ground of the reading view's code band, and the fill of
      # the quiet NORMAL pill: seven roles of every palette.
      RAISE = 50
      RAISE_FLOAT = 51
      SHADOW = 52
      SHADOW_FG = 53
      RAW_FG = 54
      BAND = 55
      PILL = 56
      ROLES = 57
      NONE = -1

      BOLD = Theme::BOLD
      ITALIC = Theme::ITALIC
      UNDERLINE = Theme::UNDERLINE
      REVERSE = Theme::REVERSE

      # Rows of a group id, its foreground role, its background role
      # (NONE for the terminal's own, or the palette's with the theme's
      # background), its attributes, and its attributes at 16 colors.
      GROUPS = [
        Highlight::NORMAL, FG, BG, 0, 0,
        Highlight::LINE_NUMBER, FAINT, NONE, 0, 0,
        Highlight::STATUS, PANEL_FG, PANEL, BOLD, BOLD,
        Highlight::MESSAGE_ERROR, RED, NONE, BOLD, BOLD,
        Highlight::NON_TEXT, FAINT, NONE, 0, 0,
        Highlight::STATUS_NC, DIM, PANEL_NC, 0, 0,
        Highlight::TAB_LINE, DIM, PANEL_NC, 0, 0,
        Highlight::TAB_LINE_SELECTED, FG, BG, BOLD, BOLD,
        Highlight::TAB_LINE_FILL, NONE, PANEL_NC, 0, 0,
        Highlight::VISUAL, NONE, SELECTION, 0, REVERSE,
        Highlight::SIGN_COLUMN, YELLOW, NONE, 0, 0,
        Highlight::SEARCH, ON_SEARCH, SEARCH, 0, 0,
        Highlight::INC_SEARCH, ON_ACCENT, INC_SEARCH, BOLD, BOLD,
        Highlight::CURRENT_SEARCH, ON_ACCENT, INC_SEARCH, BOLD, BOLD,
        Highlight::CURSOR_LINE, NONE, CURSOR_LINE, 0, UNDERLINE,
        Highlight::CURSOR_LINE_NUMBER, FG, NONE, BOLD, BOLD,
        Highlight::COLOR_COLUMN, NONE, CURSOR_LINE, 0, REVERSE,
        Highlight::END_OF_BUFFER, FAINT, NONE, 0, 0,
        Highlight::WINDOW_SEPARATOR, BORDER, NONE, 0, 0,
        Highlight::DIRECTORY, BLUE, NONE, 0, 0,
        Highlight::TITLE, BLUE, NONE, BOLD, BOLD,
        Highlight::MESSAGE_WARNING, YELLOW, NONE, 0, 0,
        Highlight::MESSAGE_MODE, FG, NONE, BOLD, BOLD,
        Highlight::QUESTION, GREEN, NONE, 0, 0,
        Highlight::MATCH_PAREN, NONE, SELECTION, BOLD, BOLD | UNDERLINE,
        Highlight::POPUP_MENU, FG, FLOAT, 0, 0,
        Highlight::POPUP_MENU_SELECTED, FG, SELECTION, 0, REVERSE,
        Highlight::POPUP_MENU_SCROLLBAR, NONE, FLOAT, 0, 0,
        Highlight::POPUP_MENU_THUMB, NONE, FAINT, 0, REVERSE,
        Highlight::NORMAL_FLOAT, FG, FLOAT, 0, 0,
        Highlight::FLOAT_BORDER, BORDER, FLOAT, 0, 0,
        Highlight::DIFF_ADD, NONE, DIFF_ADD, 0, 0,
        Highlight::DIFF_CHANGE, NONE, DIFF_CHANGE, 0, 0,
        Highlight::DIFF_DELETE, RED, DIFF_DELETE, 0, 0,
        Highlight::DIFF_TEXT, NONE, DIFF_TEXT, BOLD, BOLD,
        Highlight::WHITESPACE, GUIDE, NONE, 0, 0,
        Highlight::DIAGNOSTIC_ERROR, RED, NONE, 0, 0,
        Highlight::DIAGNOSTIC_WARN, YELLOW, NONE, 0, 0,
        Highlight::DIAGNOSTIC_INFO, BLUE, NONE, 0, 0,
        Highlight::DIAGNOSTIC_HINT, CYAN, NONE, 0, 0,
        Highlight::STATUS_MODE_NORMAL, PANEL_FG, PILL, BOLD, BOLD,
        Highlight::STATUS_MODE_INSERT, ON_STRONG, GREEN, BOLD, BOLD,
        Highlight::STATUS_MODE_VISUAL, ON_STRONG, PURPLE, BOLD, BOLD,
        Highlight::STATUS_MODE_REPLACE, ON_STRONG, RED, BOLD, BOLD,
        Highlight::STATUS_MODE_COMMAND, ON_STRONG, CYAN, BOLD, BOLD,
        Highlight::STATUS_LSP_STARTING, PANEL_YELLOW, PANEL, 0, 0,
        Highlight::STATUS_LSP_READY, PANEL_GREEN, PANEL, 0, 0,
        Highlight::STATUS_LSP_ERROR, PANEL_RED, PANEL, BOLD, BOLD,
        Highlight::STATUS_DIAGNOSTIC_ERROR, PANEL_RED, PANEL, 0, 0,
        Highlight::STATUS_DIAGNOSTIC_WARN, PANEL_YELLOW, PANEL, 0, 0,
        Highlight::STATUS_DIAGNOSTIC_INFO, PANEL_BLUE, PANEL, 0, 0,
        Highlight::STATUS_DIAGNOSTIC_HINT, PANEL_CYAN, PANEL, 0, 0,
        Highlight::INDENT_GUIDE, GUIDE, NONE, 0, 0,
        Highlight::INDENT_GUIDE_SCOPE, GUIDE_SCOPE, NONE, 0, 0,
        Highlight::FLOAT_TITLE, FG, FLOAT, BOLD, BOLD,
        Highlight::POPUP_MENU_MATCH, MARK, FLOAT, 0, BOLD,
        Highlight::POPUP_MENU_MATCH_SELECTED, FG, SELECTION, BOLD | UNDERLINE, REVERSE | BOLD | UNDERLINE,
        Highlight::POPUP_MENU_EXTRA, DIM, FLOAT, 0, 0,
        Highlight::POPUP_MENU_EXTRA_SELECTED, FG, SELECTION, 0, REVERSE,
        Highlight::ADDED, GREEN, NONE, 0, 0,
        Highlight::CHANGED, CYAN, NONE, 0, 0,
        Highlight::REMOVED, RED, NONE, 0, 0,
        Highlight::LINE_NUMBER_FIFTH, DIM, NONE, 0, 0,
        Highlight::MESSAGE_DIM, DIM, NONE, 0, 0,
        Highlight::FOLDED, DIM, NONE, 0, 0,
        Highlight::POPUP_MENU_MARK_SELECTED, MARK, SELECTION, BOLD, REVERSE | BOLD,
        Highlight::POPUP_MENU_LABEL_SELECTED, FG, SELECTION, BOLD, REVERSE | BOLD,
        Highlight::STATUS_DIM, PANEL_DIM, PANEL, 0, 0,
        Highlight::TAB_LINE_NAME, TAB_NAME, PANEL_NC, BOLD, BOLD,
        Highlight::DIAGNOSTIC_UNDERLINE, FG, NONE, UNDERLINE, UNDERLINE,
        Highlight::START_GEM_LEFT, FUNCTION, KEYWORD, 0, 0,
        Highlight::START_GEM_RIGHT, KEYWORD, FUNCTION, 0, 0,
        Highlight::SIDEBAR_PROJECT, FG, NONE, 0, 0,
        Highlight::SIDEBAR_DOT, FAINT, NONE, 0, 0,
        Highlight::SIDEBAR_BRANCH, DIM, NONE, 0, 0,
        Highlight::START_SPARKLE, MARK, NONE, 0, 0,
        Highlight::SHADOW, SHADOW_FG, SHADOW, 0, 0,
        Highlight::COMMENT, COMMENT, NONE, ITALIC, ITALIC,
        Highlight::CONSTANT, CONSTANT, NONE, 0, 0,
        Highlight::STRING, STRING, NONE, 0, 0,
        Highlight::CHARACTER, STRING, NONE, 0, 0,
        Highlight::NUMBER, NUMBER, NONE, 0, 0,
        Highlight::BOOLEAN, CONSTANT, NONE, 0, 0,
        Highlight::FLOAT, NUMBER, NONE, 0, 0,
        Highlight::IDENTIFIER, IDENTIFIER, NONE, 0, 0,
        Highlight::FUNCTION, FUNCTION, NONE, 0, 0,
        Highlight::STATEMENT, KEYWORD, NONE, 0, 0,
        Highlight::CONDITIONAL, CONTROL, NONE, 0, 0,
        Highlight::REPEAT, CONTROL, NONE, 0, 0,
        Highlight::LABEL, KEYWORD, NONE, 0, 0,
        Highlight::OPERATOR, OPERATOR, NONE, 0, 0,
        Highlight::KEYWORD, KEYWORD, NONE, 0, 0,
        Highlight::EXCEPTION, CONTROL, NONE, 0, 0,
        Highlight::PRE_PROC, PREPROC, NONE, 0, 0,
        Highlight::INCLUDE, PREPROC, NONE, 0, 0,
        Highlight::DEFINE, KEYWORD, NONE, 0, 0,
        Highlight::MACRO, PREPROC, NONE, 0, 0,
        Highlight::TYPE, TYPE, NONE, 0, 0,
        Highlight::STORAGE_CLASS, KEYWORD, NONE, 0, 0,
        Highlight::STRUCTURE, KEYWORD, NONE, 0, 0,
        Highlight::TYPEDEF, TYPE, NONE, 0, 0,
        Highlight::SPECIAL, SPECIAL, NONE, 0, 0,
        Highlight::SPECIAL_CHAR, ESCAPE, NONE, 0, 0,
        Highlight::DELIMITER, FG, NONE, 0, 0,
        Highlight::SPECIAL_COMMENT, COMMENT, NONE, ITALIC, ITALIC,
        Highlight::TODO, ON_SEARCH, SEARCH, BOLD, BOLD,
        Highlight::ERROR, RED, NONE, UNDERLINE, UNDERLINE,
        Highlight::ICON_DEFAULT, DIM, NONE, 0, 0,
        Highlight::ICON_FOLDER, FAINT, NONE, 0, 0,
        Highlight::ICON_SYMLINK, DIM, NONE, 0, 0,
        Highlight::ICON_RUBY, DIM, NONE, 0, 0,
        Highlight::ICON_JSON, DIM, NONE, 0, 0,
        Highlight::ICON_MARKDOWN, DIM, NONE, 0, 0,
        Highlight::ICON_TOML, DIM, NONE, 0, 0,
        Highlight::ICON_MAKEFILE, DIM, NONE, 0, 0,
        Highlight::ICON_SHELL, DIM, NONE, 0, 0,
        Highlight::ICON_C, DIM, NONE, 0, 0,
        Highlight::ICON_YAML, DIM, NONE, 0, 0,
        Highlight::ICON_GIT, DIM, NONE, 0, 0,
        Highlight::ICON_LOCK, DIM, NONE, 0, 0,
        Highlight::MARKUP_HEADING, FG, NONE, BOLD, BOLD,
        Highlight::MARKUP_STRONG, FG, NONE, BOLD, BOLD,
        Highlight::MARKUP_ITALIC, FG, NONE, ITALIC, ITALIC,
        Highlight::MARKUP_RAW, RAW_FG, RAISE, 0, 0,
        Highlight::MARKUP_LINK, FG, NONE, UNDERLINE, UNDERLINE,
        Highlight::MARKUP_RAW_BLOCK, DIM, NONE, 0, 0,
        Highlight::MARKUP_TITLE, FG, NONE, BOLD, BOLD,
        Highlight::MARKUP_MINOR, DIM, NONE, 0, 0,
        Highlight::MARKUP_MARK, FAINT, NONE, 0, 0,
        Highlight::MARKUP_RAISE, RAW_FG, BAND, 0, 0,
        Highlight::MARKUP_STRIKE, DIM, NONE, 0, 0,
        Highlight::MARKUP_BAND_LABEL, FAINT, BAND, 0, 0,
        Highlight::MARKUP_QUOTE, DIM, NONE, ITALIC, ITALIC,
        Highlight::MARKUP_TABLE_HEAD, DIM, NONE, 0, BOLD
      ]

      # The dark variant of carat-blue, Carat's blue palettes kept as a
      # theme of their own: a blue-black background, a sapphire accent,
      # and ruby, amethyst, and gold for the syntax.
      CARAT_BLUE_DARK = [
        BG, 0x1b1d26, -1, 0,
        FG, 0xc8ccd8, -1, 7,
        TAB_NAME, 0xc8ccd8, -1, 0,
        DIM, 0x9298ab, -1, 8,
        FAINT, 0x6c7286, -1, 8,
        GUIDE, 0x30364b, -1, 8,
        GUIDE_SCOPE, 0x46506e, -1, 8,
        BORDER, 0x3b4157, -1, 8,
        ON_SEARCH, 0xc8ccd8, -1, 0,
        PANEL, 0x2e3346, -1, 7,
        PANEL_FG, 0xe2e5ee, -1, 0,
        PANEL_DIM, 0xa4aabd, -1, 0,
        MARK, 0x7fa6ff, -1, 12,
        PANEL_NC, 0x15171e, 233, 7,
        FLOAT, 0x15171e, -1, 0,
        SELECTION, 0x323a55, -1, -1,
        CURSOR_LINE, 0x21242f, -1, -1,
        SEARCH, 0x4a4129, -1, 11,
        INC_SEARCH, 0xf0a35e, -1, 9,
        ON_ACCENT, 0x1b1d26, -1, 0,
        ON_STRONG, 0x1b1d26, -1, 0,
        PANEL_YELLOW, 0xe8c46a, -1, 0,
        PANEL_GREEN, 0x8fd18b, -1, 0,
        PANEL_RED, 0xf27a8a, -1, 1,
        PANEL_BLUE, 0x7fa6ff, -1, 4,
        PANEL_CYAN, 0x5fcfd0, -1, 0,
        RED, 0xf27a8a, -1, 9,
        ORANGE, 0xf0a35e, -1, 11,
        YELLOW, 0xe8c46a, -1, 11,
        GREEN, 0x8fd18b, -1, 10,
        CYAN, 0x5fcfd0, -1, 14,
        BLUE, 0x7fa6ff, -1, 12,
        PURPLE, 0xc99bff, -1, 13,
        DIFF_ADD, 0x22332a, -1, 2,
        DIFF_CHANGE, 0x222c44, -1, 4,
        DIFF_DELETE, 0x3a2229, -1, 1,
        DIFF_TEXT, 0x2e3d63, -1, 6,
        COMMENT, 0x9298ab, -1, 8,
        KEYWORD, 0xc99bff, -1, 13,
        CONTROL, 0xc99bff, -1, 13,
        FUNCTION, 0x7fa6ff, -1, 12,
        TYPE, 0xe8c46a, -1, 11,
        STRING, 0x8fd18b, -1, 10,
        NUMBER, 0xf0a35e, -1, 11,
        CONSTANT, 0xf0a35e, -1, 11,
        OPERATOR, 0x5fcfd0, -1, 14,
        PREPROC, 0xc99bff, -1, 13,
        SPECIAL, 0x7fa6ff, -1, 12,
        IDENTIFIER, 0xf27a8a, -1, 9,
        ESCAPE, 0x5fcfd0, -1, 14,
        RAISE, 0x292b34, -1, -1,
        RAISE_FLOAT, 0x23252d, -1, -1,
        SHADOW, 0x111218, -1, -1,
        SHADOW_FG, 0x30364b, -1, -1,
        RAW_FG, 0xc8ccd8, -1, 10,
        BAND, 0x22242e, -1, -1,
        PILL, 0x323a55, -1, 12
      ]

      # The light variant of carat-blue: the same roles on a cool white,
      # its accents dark enough for text.
      CARAT_BLUE_LIGHT = [
        BG, 0xfbfbfd, -1, 15,
        FG, 0x2f3340, -1, 0,
        TAB_NAME, 0x2f3340, -1, 0,
        DIM, 0x5c6173, -1, 8,
        FAINT, 0x7a8094, -1, 8,
        GUIDE, 0xd8dce8, -1, 8,
        GUIDE_SCOPE, 0xa9b4d6, -1, 8,
        BORDER, 0xc9cdd9, -1, 8,
        ON_SEARCH, 0x2f3340, -1, 0,
        PANEL, 0xe3e6ef, -1, 7,
        PANEL_FG, 0x2f3340, -1, 0,
        PANEL_DIM, 0x5c6173, -1, 0,
        MARK, 0x2c58d0, -1, 4,
        PANEL_NC, 0xeceef3, -1, 7,
        FLOAT, 0xeceef3, -1, 7,
        SELECTION, 0xc2ccef, -1, -1,
        CURSOR_LINE, 0xf2f3f7, -1, -1,
        SEARCH, 0xf7e3a1, -1, 11,
        INC_SEARCH, 0xf2b06e, -1, 9,
        ON_ACCENT, 0x2f3340, -1, 0,
        ON_STRONG, 0xfbfbfd, -1, 15,
        PANEL_YELLOW, 0x7a5f00, -1, 0,
        PANEL_GREEN, 0x2b7330, 22, 0,
        PANEL_RED, 0xbf1f3c, -1, 1,
        PANEL_BLUE, 0x2c58d0, -1, 4,
        PANEL_CYAN, 0x0a6c84, -1, 0,
        RED, 0xbf1f3c, -1, 1,
        ORANGE, 0x985600, -1, 3,
        YELLOW, 0x7a5f00, -1, 3,
        GREEN, 0x2b7330, -1, 2,
        CYAN, 0x0a6c84, -1, 6,
        BLUE, 0x2c58d0, -1, 4,
        PURPLE, 0x962cad, -1, 5,
        DIFF_ADD, 0xe0f2e0, -1, 10,
        DIFF_CHANGE, 0xe2eafb, -1, 14,
        DIFF_DELETE, 0xfdecee, -1, 9,
        DIFF_TEXT, 0xc6d6f7, -1, 12,
        COMMENT, 0x5c6173, -1, 8,
        KEYWORD, 0x962cad, -1, 5,
        CONTROL, 0x962cad, -1, 5,
        FUNCTION, 0x2c58d0, -1, 4,
        TYPE, 0x7a5f00, -1, 3,
        STRING, 0x2b7330, -1, 2,
        NUMBER, 0x985600, -1, 3,
        CONSTANT, 0x985600, -1, 3,
        OPERATOR, 0x0a6c84, -1, 6,
        PREPROC, 0x962cad, -1, 5,
        SPECIAL, 0x2c58d0, -1, 4,
        IDENTIFIER, 0xbf1f3c, -1, 1,
        ESCAPE, 0x0a6c84, -1, 6,
        RAISE, 0xebebee, -1, -1,
        RAISE_FLOAT, 0xdddfe5, -1, -1,
        SHADOW, 0xe7e7ea, -1, -1,
        SHADOW_FG, 0xc9cdd9, -1, -1,
        RAW_FG, 0x2f3340, -1, 2,
        BAND, 0xf0f0f3, -1, -1,
        PILL, 0xc2ccef, -1, 4
      ]

      # Carat's own palettes, Glass warm: a warm near-black and a warm
      # paper, a clay accent, and sage, honey, and rose for the syntax,
      # every value checked for contrast in test/domain_theme.rb and
      # for colour blindness. A 256-color index is given where the
      # nearest one would lose contrast or hue.
      CARAT_DARK = [
        BG, 0x1f1c19, -1, 0,
        FG, 0xded6ca, -1, 7,
        TAB_NAME, 0xded6ca, -1, 0,
        DIM, 0xa89f92, -1, 8,
        FAINT, 0x7a7166, 243, 8,
        GUIDE, 0x3b352f, -1, 8,
        GUIDE_SCOPE, 0x5a5148, 240, 8,
        BORDER, 0x55493f, -1, 8,
        ON_SEARCH, 0xe8e0d4, 254, 0,
        PANEL, 0x2e2925, 237, 7,
        PANEL_FG, 0xded6ca, -1, 0,
        PANEL_DIM, 0xb3a99b, -1, 0,
        MARK, 0xd97757, -1, 3,
        PANEL_NC, 0x181613, 233, 7,
        FLOAT, 0x2a2622, -1, 0,
        SELECTION, 0x3d322b, 238, -1,
        CURSOR_LINE, 0x27231f, 233, -1,
        SEARCH, 0x5e4829, 58, 11,
        INC_SEARCH, 0xd97757, -1, 3,
        ON_ACCENT, 0x1f1c19, -1, 0,
        ON_STRONG, 0x1f1c19, -1, 0,
        PANEL_YELLOW, 0xe2b86b, -1, 0,
        PANEL_GREEN, 0x9ab874, 107, 0,
        PANEL_RED, 0xd07b8d, 210, 1,
        PANEL_BLUE, 0x8fbcb2, -1, 4,
        PANEL_CYAN, 0x8db4d6, -1, 0,
        RED, 0xc7798e, 204, 9,
        ORANGE, 0xe09b6b, 216, 11,
        YELLOW, 0xe2b86b, -1, 11,
        GREEN, 0x9ab874, 107, 10,
        CYAN, 0x8db4d6, -1, 14,
        BLUE, 0x8fbcb2, -1, 12,
        PURPLE, 0xa57fae, 140, 13,
        DIFF_ADD, 0x283023, 22, 2,
        DIFF_CHANGE, 0x252c33, -1, 4,
        DIFF_DELETE, 0x382322, 52, 1,
        DIFF_TEXT, 0x33404d, 23, 6,
        COMMENT, 0x988e83, 246, 8,
        KEYWORD, 0xb38677, 138, 13,
        CONTROL, 0xb38677, 138, 13,
        FUNCTION, 0x8fbcb2, -1, 12,
        TYPE, 0xe2b86b, -1, 11,
        STRING, 0x9ab874, 107, 10,
        NUMBER, 0x9ab874, 107, 10,
        CONSTANT, 0x9ab874, 107, 10,
        OPERATOR, 0xb0a596, 248, 14,
        PREPROC, 0xb38677, 138, 13,
        SPECIAL, 0x8fbcb2, -1, 12,
        IDENTIFIER, 0xded6ca, -1, 7,
        ESCAPE, 0x8db4d6, -1, 14,
        RAISE, 0x2f2b27, 236, -1,
        RAISE_FLOAT, 0x393530, -1, -1,
        SHADOW, 0x13110f, 232, -1,
        SHADOW_FG, 0x3a332d, 236, -1,
        RAW_FG, 0xded6ca, -1, 10,
        BAND, 0x2a2622, 235, -1,
        PILL, 0x3d322b, 238, 4
      ]

      CARAT_LIGHT = [
        BG, 0xf8f4ee, 231, 15,
        FG, 0x2e2925, -1, 0,
        TAB_NAME, 0x2e2925, -1, 0,
        DIM, 0x6b6157, -1, 8,
        FAINT, 0x8a8075, -1, 8,
        GUIDE, 0xe4ddd2, -1, 8,
        GUIDE_SCOPE, 0xc9bdad, 248, 8,
        BORDER, 0xd2c6b6, 250, 8,
        ON_SEARCH, 0x2e2925, -1, 0,
        PANEL, 0xe8e1d6, 253, 7,
        PANEL_FG, 0x2e2925, -1, 0,
        PANEL_DIM, 0x5f564c, -1, 0,
        MARK, 0xa94f2c, -1, 4,
        PANEL_NC, 0xefe9df, 255, 7,
        FLOAT, 0xfffdf9, -1, 7,
        SELECTION, 0xdec5b1, 223, -1,
        CURSOR_LINE, 0xf1ebe2, 230, -1,
        SEARCH, 0xf4dfa4, 228, 11,
        INC_SEARCH, 0xa94f2c, 130, 3,
        ON_ACCENT, 0xf8f4ee, 231, 0,
        ON_STRONG, 0xf8f4ee, 231, 15,
        PANEL_YELLOW, 0x7a5a00, 58, 0,
        PANEL_GREEN, 0x3f5d01, 22, 0,
        PANEL_RED, 0x8a1444, 125, 1,
        PANEL_BLUE, 0x276a5f, -1, 4,
        PANEL_CYAN, 0x2b6690, 25, 0,
        RED, 0x911649, 125, 1,
        ORANGE, 0x9c5420, 94, 3,
        YELLOW, 0x7f5f00, 58, 3,
        GREEN, 0x436108, 22, 2,
        CYAN, 0x2d6a94, 25, 6,
        BLUE, 0x2c7468, 23, 4,
        PURPLE, 0x662c6b, 96, 5,
        DIFF_ADD, 0xe5edd6, 194, 10,
        DIFF_CHANGE, 0xdde8ef, 189, 14,
        DIFF_DELETE, 0xf6dfdc, -1, 9,
        DIFF_TEXT, 0xc8dbe8, 153, 12,
        COMMENT, 0x6f665c, -1, 8,
        KEYWORD, 0x603a29, 95, 5,
        CONTROL, 0x603a29, 95, 5,
        FUNCTION, 0x2c7468, 23, 4,
        TYPE, 0x7f5f00, 58, 3,
        STRING, 0x436108, 22, 2,
        NUMBER, 0x436108, 22, 2,
        CONSTANT, 0x436108, 22, 2,
        OPERATOR, 0x5f564c, -1, 6,
        PREPROC, 0x603a29, 95, 5,
        SPECIAL, 0x2c7468, 23, 4,
        IDENTIFIER, 0x2e2925, -1, 0,
        ESCAPE, 0x2d6a94, -1, 6,
        RAISE, 0xeae3d8, 254, -1,
        RAISE_FLOAT, 0xeae3d8, 254, -1,
        SHADOW, 0xe4dcd1, 253, -1,
        SHADOW_FG, 0xc9bdad, 250, -1,
        RAW_FG, 0x2e2925, -1, 2,
        BAND, 0xf2ede5, 255, -1,
        PILL, 0xdec5b1, 223, 4
      ]

      # Atom's One Dark, its grays, red, comments, and purple a step
      # lighter for contrast.
      ONE_DARK = [
        BG, 0x282c34, -1, 0,
        FG, 0xabb2bf, -1, 7,
        TAB_NAME, 0xabb2bf, -1, 0,
        DIM, 0x959ca8, -1, 8,
        FAINT, 0x737a8a, -1, 8,
        GUIDE, 0x737a8a, -1, 8,
        GUIDE_SCOPE, 0x959ca8, -1, 8,
        BORDER, 0x737a8a, -1, 8,
        ON_SEARCH, 0x282c34, -1, 0,
        PANEL, 0x3e4452, -1, 7,
        PANEL_FG, 0xd7dae0, -1, 0,
        PANEL_DIM, 0xb0b6c2, -1, 0,
        MARK, 0x61afef, -1, 12,
        PANEL_NC, 0x21252b, -1, 7,
        FLOAT, 0x21252b, -1, 0,
        SELECTION, 0x3e4452, -1, -1,
        CURSOR_LINE, 0x2c313c, -1, -1,
        SEARCH, 0xe5c07b, -1, 11,
        INC_SEARCH, 0xd19a66, -1, 9,
        ON_ACCENT, 0x282c34, -1, 0,
        ON_STRONG, 0x282c34, -1, 0,
        PANEL_YELLOW, 0xe5c07b, -1, 0,
        PANEL_GREEN, 0x98c379, 150, 0,
        PANEL_RED, 0xf5a3a8, -1, 1,
        PANEL_BLUE, 0x8cc4f5, -1, 4,
        PANEL_CYAN, 0x8fd3dc, -1, 0,
        RED, 0xe8757e, -1, 9,
        ORANGE, 0xd19a66, -1, 11,
        YELLOW, 0xe5c07b, -1, 11,
        GREEN, 0x98c379, -1, 10,
        CYAN, 0x56b6c2, -1, 14,
        BLUE, 0x61afef, -1, 12,
        PURPLE, 0xc97fe0, -1, 13,
        DIFF_ADD, 0x2f3b2e, -1, 2,
        DIFF_CHANGE, 0x2c3445, -1, 4,
        DIFF_DELETE, 0x3a2a2e, -1, 1,
        DIFF_TEXT, 0x34405a, 17, 6,
        COMMENT, 0x959ca8, -1, 8,
        KEYWORD, 0xc97fe0, -1, 13,
        CONTROL, 0xc97fe0, -1, 13,
        FUNCTION, 0x61afef, -1, 12,
        TYPE, 0xe5c07b, -1, 11,
        STRING, 0x98c379, -1, 10,
        NUMBER, 0xd19a66, -1, 11,
        CONSTANT, 0xd19a66, -1, 11,
        OPERATOR, 0x56b6c2, -1, 14,
        PREPROC, 0xc97fe0, -1, 13,
        SPECIAL, 0x61afef, -1, 12,
        IDENTIFIER, 0xe8757e, -1, 9,
        ESCAPE, 0x56b6c2, -1, 14,
        RAISE, 0x32373f, -1, -1,
        RAISE_FLOAT, 0x2c3037, -1, -1,
        SHADOW, 0x191b20, -1, -1,
        SHADOW_FG, 0x737a8a, -1, -1,
        RAW_FG, 0xabb2bf, -1, 10,
        # Not 5% toward the text color: the faint label would fall to 2.98:1.
        BAND, 0x2c3038, -1, -1,
        PILL, 0x3e4452, -1, 12
      ]

      # Atom's One Light, its yellow, orange, green, cyan, and blue a step
      # darker for contrast, on its float background and cursor line too.
      ONE_LIGHT = [
        BG, 0xfafafa, -1, 15,
        FG, 0x383a42, -1, 0,
        TAB_NAME, 0x383a42, -1, 0,
        DIM, 0x696c77, -1, 8,
        FAINT, 0x84868e, -1, 8,
        GUIDE, 0x84868e, -1, 8,
        GUIDE_SCOPE, 0x696c77, -1, 8,
        BORDER, 0x84868e, -1, 8,
        ON_SEARCH, 0x383a42, -1, 0,
        PANEL, 0xe5e5e6, -1, 7,
        PANEL_FG, 0x383a42, -1, 0,
        PANEL_DIM, 0x5c5f6a, -1, 0,
        MARK, 0x2f63d6, -1, 4,
        PANEL_NC, 0xf0f0f1, -1, 7,
        FLOAT, 0xf0f0f1, -1, 7,
        SELECTION, 0xe5e5e6, 253, -1,
        CURSOR_LINE, 0xf0f0f1, -1, -1,
        SEARCH, 0xf2dc96, -1, 11,
        INC_SEARCH, 0xeeb36c, -1, 9,
        ON_ACCENT, 0x383a42, -1, 0,
        ON_STRONG, 0xfafafa, -1, 15,
        PANEL_YELLOW, 0x7a5700, -1, 0,
        PANEL_GREEN, 0x2f6b2e, 22, 0,
        PANEL_RED, 0xb8103c, -1, 1,
        PANEL_BLUE, 0x2453b8, -1, 4,
        PANEL_CYAN, 0x0b6276, -1, 0,
        RED, 0xca1243, 125, 1,
        ORANGE, 0x986801, -1, 3,
        YELLOW, 0x8a6300, -1, 3,
        GREEN, 0x3c7a3b, 22, 2,
        CYAN, 0x0e7490, 24, 6,
        BLUE, 0x2f63d6, -1, 4,
        PURPLE, 0xa626a4, -1, 5,
        DIFF_ADD, 0xe2f2e1, 194, 10,
        DIFF_CHANGE, 0xe4ecfb, 189, 14,
        DIFF_DELETE, 0xfdeeee, 224, 9,
        DIFF_TEXT, 0xc8d8f8, -1, 12,
        COMMENT, 0x696c77, -1, 8,
        KEYWORD, 0xa626a4, -1, 5,
        CONTROL, 0xa626a4, -1, 5,
        FUNCTION, 0x2f63d6, -1, 4,
        TYPE, 0x8a6300, -1, 3,
        STRING, 0x3c7a3b, 22, 2,
        NUMBER, 0x926401, -1, 3,
        CONSTANT, 0x926401, -1, 3,
        OPERATOR, 0x0e7490, 24, 6,
        PREPROC, 0xa626a4, -1, 5,
        SPECIAL, 0x2f63d6, -1, 4,
        IDENTIFIER, 0xc0392b, 124, 1,
        ESCAPE, 0x0e7490, 24, 6,
        RAISE, 0xeaebeb, -1, -1,
        RAISE_FLOAT, 0xe1e1e3, -1, -1,
        SHADOW, 0xe7e7e8, -1, -1,
        SHADOW_FG, 0x84868e, -1, -1,
        RAW_FG, 0x383a42, -1, 2,
        BAND, 0xefeff0, -1, -1,
        PILL, 0xe5e5e6, -1, 4
      ]

      # Visual Studio Code's Dark+, its status bar and cursor line a step
      # darker and its red a step lighter for contrast.
      DARK_PLUS = [
        BG, 0x1e1e1e, -1, 0,
        FG, 0xd4d4d4, -1, 7,
        TAB_NAME, 0xd4d4d4, -1, 0,
        DIM, 0x8f8f8f, -1, 8,
        FAINT, 0x737373, -1, 8,
        GUIDE, 0x737373, -1, 8,
        GUIDE_SCOPE, 0x8f8f8f, -1, 8,
        BORDER, 0x737373, -1, 8,
        ON_SEARCH, 0xffffff, -1, 15,
        PANEL, 0x0068ad, -1, 4,
        PANEL_FG, 0xffffff, -1, 15,
        PANEL_DIM, 0xe0ecf5, -1, 15,
        MARK, 0x9cdcfe, -1, 12,
        PANEL_NC, 0x252526, -1, 7,
        FLOAT, 0x252526, -1, 0,
        SELECTION, 0x264f78, -1, -1,
        CURSOR_LINE, 0x262626, -1, -1,
        SEARCH, 0x613214, -1, 3,
        INC_SEARCH, 0x9e5a0a, -1, 1,
        ON_ACCENT, 0xffffff, -1, 15,
        ON_STRONG, 0x1e1e1e, -1, 0,
        PANEL_YELLOW, 0xffe58f, -1, 11,
        PANEL_GREEN, 0xc0f5bc, -1, 10,
        PANEL_RED, 0xffdcdc, -1, 15,
        PANEL_BLUE, 0xd6ebff, -1, 15,
        PANEL_CYAN, 0xc4f7f0, -1, 14,
        RED, 0xf65c5c, -1, 9,
        ORANGE, 0xce9178, -1, 11,
        YELLOW, 0xcca700, -1, 11,
        GREEN, 0x89d185, -1, 10,
        CYAN, 0x4ec9b0, -1, 14,
        BLUE, 0x569cd6, -1, 12,
        PURPLE, 0xc586c0, -1, 13,
        DIFF_ADD, 0x373d29, -1, 2,
        DIFF_CHANGE, 0x24364b, 17, 4,
        DIFF_DELETE, 0x3c1212, 52, 1,
        DIFF_TEXT, 0x1f4a6f, -1, 6,
        COMMENT, 0x6a9955, 71, 2,
        KEYWORD, 0x569cd6, -1, 12,
        CONTROL, 0xc586c0, -1, 13,
        FUNCTION, 0xdcdcaa, -1, 11,
        TYPE, 0x4ec9b0, -1, 14,
        STRING, 0xce9178, -1, 3,
        NUMBER, 0xb5cea8, -1, 10,
        CONSTANT, 0x4fc1ff, -1, 12,
        OPERATOR, 0xd4d4d4, -1, 7,
        PREPROC, 0xc586c0, -1, 13,
        SPECIAL, 0xd7ba7d, -1, 11,
        IDENTIFIER, 0x9cdcfe, -1, 14,
        ESCAPE, 0xd7ba7d, -1, 11,
        RAISE, 0x2d2d2d, -1, -1,
        RAISE_FLOAT, 0x333334, -1, -1,
        SHADOW, 0x131313, -1, -1,
        SHADOW_FG, 0x737373, -1, -1,
        RAW_FG, 0xd4d4d4, -1, 3,
        BAND, 0x262626, -1, -1,
        PILL, 0x264f78, -1, 12
      ]

      # Visual Studio Code's Light+, its status bar, red, numbers, and types
      # a step darker for contrast, on its float background and cursor line
      # too.
      LIGHT_PLUS = [
        BG, 0xffffff, -1, 15,
        FG, 0x000000, -1, 0,
        TAB_NAME, 0x000000, -1, 0,
        DIM, 0x1f6b82, -1, 8,
        FAINT, 0x858585, -1, 8,
        GUIDE, 0x858585, -1, 8,
        GUIDE_SCOPE, 0x1f6b82, -1, 8,
        BORDER, 0x858585, -1, 8,
        ON_SEARCH, 0x000000, -1, 0,
        PANEL, 0x0068ad, -1, 4,
        PANEL_FG, 0xffffff, -1, 15,
        PANEL_DIM, 0xe0ecf5, -1, 15,
        MARK, 0x0000ff, -1, 4,
        PANEL_NC, 0xf3f3f3, -1, 7,
        FLOAT, 0xf3f3f3, -1, 7,
        SELECTION, 0xadd6ff, -1, -1,
        CURSOR_LINE, 0xf3f3f3, -1, -1,
        SEARCH, 0xf8c9ab, -1, 11,
        INC_SEARCH, 0xf5a970, -1, 9,
        ON_ACCENT, 0x000000, -1, 0,
        ON_STRONG, 0xffffff, -1, 15,
        PANEL_YELLOW, 0xffe58f, -1, 11,
        PANEL_GREEN, 0xc0f5bc, -1, 10,
        PANEL_RED, 0xffdcdc, -1, 15,
        PANEL_BLUE, 0xd6ebff, -1, 15,
        PANEL_CYAN, 0xc4f7f0, -1, 14,
        RED, 0xb52a2a, -1, 1,
        ORANGE, 0xa31515, -1, 3,
        YELLOW, 0x8a6400, -1, 3,
        GREEN, 0x008000, 22, 2,
        CYAN, 0x247790, 24, 6,
        BLUE, 0x0000ff, -1, 4,
        PURPLE, 0xaf00db, -1, 5,
        DIFF_ADD, 0xdff3d0, -1, 10,
        DIFF_CHANGE, 0xdde7f7, -1, 14,
        DIFF_DELETE, 0xfce4e4, -1, 9,
        DIFF_TEXT, 0xb8cff0, -1, 12,
        COMMENT, 0x008000, 22, 2,
        KEYWORD, 0x0000ff, -1, 4,
        CONTROL, 0xaf00db, -1, 5,
        FUNCTION, 0x795e26, -1, 3,
        TYPE, 0x247790, 24, 6,
        STRING, 0xa31515, -1, 1,
        NUMBER, 0x097f54, 23, 2,
        CONSTANT, 0x0070c1, -1, 4,
        OPERATOR, 0x000000, -1, 0,
        PREPROC, 0xaf00db, -1, 5,
        SPECIAL, 0x811f3f, -1, 1,
        IDENTIFIER, 0x001080, -1, 4,
        ESCAPE, 0xc10000, -1, 1,
        RAISE, 0xebebeb, -1, -1,
        RAISE_FLOAT, 0xe0e0e0, -1, -1,
        SHADOW, 0xe6e6e6, -1, -1,
        SHADOW_FG, 0x858585, -1, -1,
        RAW_FG, 0x000000, -1, 1,
        BAND, 0xeeeeee, -1, -1,
        # Not its pale selection: the bar is blue under white text, so the
        # quiet fill is a deeper blue than the bar.
        PILL, 0x004f85, -1, 4
      ]

      # The palettes in the order of NAMES, the one table find looks a
      # name up in; carat-blue's is its dark array, its light one
      # CARAT_BLUE_LIGHT, which find reaches for a light report.
      PALETTES = [CARAT_DARK, CARAT_LIGHT, CARAT_BLUE_DARK, ONE_DARK, ONE_LIGHT, DARK_PLUS, LIGHT_PLUS]

      # Whether a name selects a palette.
      #: (String) -> bool
      def self.known?(name)
        NAMES.include?(name)
      end

      # Whether a word is a value of the option.background line.
      #: (String) -> bool
      def self.background?(word)
        BACKGROUNDS.include?(word)
      end

      # The theme of a palette, by name, for a background and the
      # background the terminal reported: "theme" paints the palette's
      # background and text color, any other leaves them to the terminal.
      # carat-dark and carat-light are one family, so a light report draws
      # carat-light and a dark one carat-dark, whichever of the two the
      # name gives; with no report, or a word that is none, the name's own
      # palette is drawn. The other palettes are drawn as named. An unknown
      # name is carat-dark, the default.
      #: (String, String, String) -> Theme
      def self.find(name, background, reported)
        picked = known?(name) ? name : DEFAULT
        if picked == "carat-dark" || picked == "carat-light"
          picked = "carat-light" if reported == TerminalBackground::LIGHT
          picked = "carat-dark" if reported == TerminalBackground::DARK
        end
        index = 0
        i = 0
        while i < NAMES.length
          index = i if NAMES[i] == picked
          i += 1
        end
        palette = PALETTES[index]
        palette = CARAT_BLUE_LIGHT if picked == "carat-blue" && reported == TerminalBackground::LIGHT
        from_palette(NAMES[index], palette, background == "theme")
      end

      # Resolves every group's roles against a palette. Without a painted
      # background the roles BG and FG are the terminal's own; with it a
      # group's missing foreground or background is the palette's. Each
      # group's cursor-line id takes its foreground, the palette's text
      # color where it has the terminal's, and attributes and, unless the
      # group has a background of its own, the CursorLine background, or
      # at 16 colors CursorLine's attributes. Each group's
      # float id takes its foreground, NormalFloat's when it has none, its
      # attributes, and, unless it has a background of its own,
      # NormalFloat's background at every depth, but the code span's, which
      # takes RAISE_FLOAT. Each group's sidebar id
      # takes its foreground and attributes and, unless it has a
      # background of its own, PanelNC's background, but at 16 colors.
      #: (String, Array[Integer], bool) -> Theme
      def self.from_palette(name, palette, painted)
        rgbs = Array.new(ROLES, -1)
        indexes256 = Array.new(ROLES, -1)
        indexes16 = Array.new(ROLES, -1)
        i = 0
        while i + 3 < palette.length
          role = palette[i]
          rgbs[role] = palette[i + 1]
          indexes256[role] = palette[i + 2]
          indexes16[role] = palette[i + 3]
          i += 4
        end
        text = rgbs[FG]
        text256 = indexes256[FG]
        unless painted
          rgbs[BG] = -1
          rgbs[FG] = -1
          indexes256[BG] = -1
          indexes256[FG] = -1
          indexes16[BG] = -1
          indexes16[FG] = -1
        end
        fgs = Array.new(Highlight::LIMIT, -1)
        bgs = Array.new(Highlight::LIMIT, -1)
        fgs256 = Array.new(Highlight::LIMIT, -1)
        bgs256 = Array.new(Highlight::LIMIT, -1)
        fgs16 = Array.new(Highlight::LIMIT, -1)
        bgs16 = Array.new(Highlight::LIMIT, -1)
        attrs = Array.new(Highlight::LIMIT, 0)
        attrs16 = Array.new(Highlight::LIMIT, 0)
        i = 0
        while i + 4 < GROUPS.length
          id = GROUPS[i]
          fg = GROUPS[i + 1]
          bg = GROUPS[i + 2]
          fg = FG if fg < 0 && painted
          bg = BG if bg < 0 && painted
          if fg >= 0
            fgs[id] = rgbs[fg]
            fgs256[id] = indexes256[fg]
            fgs16[id] = indexes16[fg]
          end
          if bg >= 0
            bgs[id] = rgbs[bg]
            bgs256[id] = indexes256[bg]
            bgs16[id] = indexes16[bg]
          end
          attrs[id] = GROUPS[i + 3]
          attrs16[id] = GROUPS[i + 4]
          i += 5
        end
        line16 = attrs16[Highlight::CURSOR_LINE]
        # At 16 colors the underline stands in for the CursorLine
        # background: a group keeps the colors it has off the line, the
        # painted Normal's included. At the other depths a cell with the
        # terminal's foreground over a palette color takes the palette's
        # text color, so the terminal's background keeps the contrast too.
        i = 0
        while i + 4 < GROUPS.length
          id = GROUPS[i]
          lit = id + Highlight::CURSOR_LINE_LAYER
          own = GROUPS[i + 2] >= 0 && GROUPS[i + 2] != BG
          bgs[lit] = own ? bgs[id] : rgbs[CURSOR_LINE]
          bgs256[lit] = own ? bgs256[id] : indexes256[CURSOR_LINE]
          bgs16[lit] = bgs16[id]
          terminal_fg = fgs[id] < 0 && bgs[lit] >= 0
          fgs[lit] = terminal_fg ? text : fgs[id]
          fgs256[lit] = terminal_fg ? text256 : fgs256[id]
          fgs16[lit] = fgs16[id]
          attrs[lit] = attrs[id]
          attrs16[lit] = own ? attrs16[id] : attrs16[id] | line16
          i += 5
        end
        float = Highlight::NORMAL_FLOAT
        i = 0
        while i + 4 < GROUPS.length
          id = GROUPS[i]
          inside = id + Highlight::FLOAT_LAYER
          has_fg = GROUPS[i + 1] >= 0 && GROUPS[i + 1] != FG
          fgs[inside] = has_fg ? fgs[id] : fgs[float]
          fgs256[inside] = has_fg ? fgs256[id] : fgs256[float]
          fgs16[inside] = has_fg ? fgs16[id] : fgs16[float]
          own = GROUPS[i + 2] >= 0 && GROUPS[i + 2] != BG
          bgs[inside] = own ? bgs[id] : bgs[float]
          bgs256[inside] = own ? bgs256[id] : bgs256[float]
          bgs16[inside] = own ? bgs16[id] : bgs16[float]
          attrs[inside] = attrs[id]
          attrs16[inside] = attrs16[id]
          i += 5
        end
        # A code span inside a float takes RAISE_FLOAT, since RAISE would
        # barely show on the float's own ground.
        code = Highlight::MARKUP_RAW + Highlight::FLOAT_LAYER
        bgs[code] = rgbs[RAISE_FLOAT]
        bgs256[code] = indexes256[RAISE_FLOAT]
        bgs16[code] = indexes16[RAISE_FLOAT]
        # A cell in a sidebar window takes its group's foreground (the
        # palette's text color where it has the terminal's) and
        # attributes and, unless the group has a background of its own,
        # PanelNC's background. At 16 colors the layer changes nothing:
        # the basic set has no darker background that keeps every text
        # color readable, so the sidebar's edge is the separator glyph.
        i = 0
        while i + 4 < GROUPS.length
          id = GROUPS[i]
          side = id + Highlight::SIDEBAR_LAYER
          own = GROUPS[i + 2] >= 0 && GROUPS[i + 2] != BG
          bgs[side] = own ? bgs[id] : rgbs[PANEL_NC]
          bgs256[side] = own ? bgs256[id] : indexes256[PANEL_NC]
          bgs16[side] = bgs16[id]
          terminal_fg = fgs[id] < 0 && bgs[side] >= 0
          fgs[side] = terminal_fg ? text : fgs[id]
          fgs256[side] = terminal_fg ? text256 : fgs256[id]
          fgs16[side] = fgs16[id]
          attrs[side] = attrs[id]
          attrs16[side] = attrs16[id]
          i += 5
        end
        # A token in a code band takes its group's foreground (the
        # palette's text color where it has the terminal's) and
        # attributes and, unless the group has a background of its own,
        # BAND, at 24 bits and 256 colors. At 16 colors no band is drawn,
        # so the layer is the group.
        i = 0
        while i + 4 < GROUPS.length
          id = GROUPS[i]
          banded = id + Highlight::BAND_LAYER
          own = GROUPS[i + 2] >= 0 && GROUPS[i + 2] != BG
          bgs[banded] = own ? bgs[id] : rgbs[BAND]
          bgs256[banded] = own ? bgs256[id] : indexes256[BAND]
          bgs16[banded] = bgs16[id]
          terminal_fg = fgs[id] < 0 && bgs[banded] >= 0
          fgs[banded] = terminal_fg ? text : fgs[id]
          fgs256[banded] = terminal_fg ? text256 : fgs256[id]
          fgs16[banded] = fgs16[id]
          attrs[banded] = attrs[id]
          attrs16[banded] = attrs16[id]
          i += 5
        end
        Theme.new(name: name, fgs: fgs, bgs: bgs, fgs256: fgs256, bgs256: bgs256, fgs16: fgs16, bgs16: bgs16, attrs: attrs, attrs16: attrs16)
      end
    end
  end
end
