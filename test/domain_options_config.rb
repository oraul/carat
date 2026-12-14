require_relative "../carat/domain/keymap"
require_relative "../carat/domain/options"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainOptionsConfigTest
  D = Carat::Domain

  # The options of text read as the project file, and its problems.
  #: (String) -> Array[untyped] # the rows read are mixed
  def self.options_of(text)
    config = D::Config.new
    config.read(".caratrc", text, false)
    options = D::Options.from_config(config)
    [[options.number, options.relativenumber, options.tabstop, options.shiftwidth, options.expandtab, options.autoindent, options.scrolloff, options.timeoutlen, options.undolevels], config.report]
  end

  VIM = [false, false, 8, 8, false, false, 0, 1000, 1000]

  # The key codes of keys in notation, with a Space leader.
  #: (String) -> Array[Integer]
  def self.codes(text)
    D::KeyNotation.parse(text, " ").codes
  end

  # Every action name the keymap lines of config bind, so a check of the
  # lines against them finds no unknown action.
  #: (Carat::Domain::Config) -> Hash[String, untyped] # the rows read are mixed
  def self.known_of(config)
    known = D::Keymap.no_actions
    i = 0
    while i < config.count
      line = config.line_at(i)
      known[line.words[1].to_s] = true if line.scope == "keymap" && line.words.length == 2
      i += 1
    end
    known
  end

  # The keymap of a reading view's buffer: the configuration's
  # keymap.reading lines the known actions pass.
  #: (Carat::Domain::Config, Hash[String, bool]) -> Carat::Domain::Keymap
  def self.reading_of(config, known)
    keymap = D::Keymap.new
    keymap.add_scoped(config, D::Keymap::READING, known)
    keymap
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_options_config")

    # Rows are [label, project lines, [members, problems]]; the members are
    # number, relativenumber, tabstop, shiftwidth, expandtab, autoindent,
    # scrolloff, timeoutlen, and undolevels.
    t.table([
      ["no line keeps Vim's defaults", "", [VIM, []]],
      ["flags", "option.number true\noption.relativenumber true\noption.expandtab true\noption.autoindent true\n", [[true, true, 8, 8, true, true, 0, 1000, 1000], []]],
      ["numbers", "option.tabstop 4\noption.shiftwidth 0\noption.scrolloff 3\noption.timeoutlen 100\noption.undolevels 5\n", [[false, false, 4, 0, false, false, 3, 100, 5], []]],
      ["a later line wins", "option.tabstop 4\noption.tabstop 3\noption.number true\noption.number false\n", [[false, false, 3, 8, false, false, 0, 1000, 1000], []]],
      ["the options read later are checked", "option.ignorecase true\noption.smartcase false\noption.hlsearch true\noption.incsearch true\noption.wrap false\noption.clipboard unnamedplus\n", [VIM, []]],
      ["an unknown option", "option.tabsize 4\noption.tab.stop 4\n", [VIM, [".caratrc:1: unknown option tabsize", ".caratrc:2: unknown option tab.stop"]]],
      ["a word for a number", "option.tabstop wide\n", [VIM, [".caratrc:1: option.tabstop takes a number"]]],
      ["no value", "option.tabstop\n", [VIM, [".caratrc:1: option.tabstop takes a number"]]],
      ["a flag that is not true or false", "option.number yes\noption.wrap 1\n", [VIM, [".caratrc:1: option.number takes true or false", ".caratrc:2: option.wrap takes true or false"]]],
      ["two words for one", "option.clipboard a b\n", [VIM, [".caratrc:1: option.clipboard takes one word"]]],
      ["a bad line keeps the value before it", "option.tabstop 4\noption.tabstop -1\n", [[false, false, 4, 8, false, false, 0, 1000, 1000], [".caratrc:2: option.tabstop takes a number"]]],
      ["other scopes are not options", "keymap.normal j cursor.down\nplugin.hello.greeting Hi\n", [VIM, []]],
      ["a huge tabstop keeps the value before it", "option.tabstop 4\noption.tabstop 999999999\n", [[false, false, 4, 8, false, false, 0, 1000, 1000], [".caratrc:2: option.tabstop takes a number from 1 to 9999"]]],
      ["a tabstop one above the limit", "option.tabstop 10000\n", [VIM, [".caratrc:1: option.tabstop takes a number from 1 to 9999"]]],
      ["a zero tabstop", "option.tabstop 0\n", [VIM, [".caratrc:1: option.tabstop takes a number from 1 to 9999"]]],
      ["a huge shiftwidth", "option.shiftwidth 999999999\noption.shiftwidth 10000\n", [VIM, [".caratrc:1: option.shiftwidth takes a number from 0 to 9999", ".caratrc:2: option.shiftwidth takes a number from 0 to 9999"]]],
      ["the limits themselves", "option.tabstop 9999\noption.shiftwidth 9999\n", [[false, false, 9999, 9999, false, false, 0, 1000, 1000], []]],
      ["the smallest values", "option.tabstop 1\noption.shiftwidth 0\n", [[false, false, 1, 0, false, false, 0, 1000, 1000], []]],
      # Scenarios: Numbers past the limits, The limits themselves.
      ["numbers past the limits keep the values before them", "option.scrolloff 3\noption.scrolloff 999999999\noption.timeoutlen 10001\noption.undolevels 999999999\noption.undolevels 10001\n", [[false, false, 8, 8, false, false, 3, 1000, 1000], [".caratrc:2: option.scrolloff takes a number from 0 to 9999", ".caratrc:3: option.timeoutlen takes a number from 0 to 10000", ".caratrc:4: option.undolevels takes a number from 0 to 10000", ".caratrc:5: option.undolevels takes a number from 0 to 10000"]]],
      ["the line, wait, and undo limits themselves", "option.scrolloff 9999\noption.timeoutlen 10000\noption.undolevels 10000\n", [[false, false, 8, 8, false, false, 9999, 10000, 10000], []]],
      ["the smallest line, wait, and undo numbers", "option.scrolloff 0\noption.timeoutlen 0\noption.undolevels 0\n", [[false, false, 8, 8, false, false, 0, 0, 0], []]]
    ]) do |text|
      options_of(text.to_s)
    end

    shipped = D::Config.new
    shipped.read_defaults("config/default.caratrc", D::DEFAULT_CARATRC)
    options = D::Options.from_config(shipped)
    t.assert_equal([[true, false, 2, 2, true, true, 5, 500, 1000], "unicode", "carat-dark", []], [[options.number, options.relativenumber, options.tabstop, options.shiftwidth, options.expandtab, options.autoindent, options.scrolloff, options.timeoutlen, options.undolevels], options.icons, options.theme, shipped.report], "the shipped defaults set Carat's options cleanly")

    # The scroll option: rows are [label, project lines, [scroll, problems]].
    t.table([
      ["scroll is 0 by default, half the window", "", [0, []]],
      ["scroll takes a number", "option.scroll 4\n", [4, []]],
      ["scroll refuses a word", "option.scroll half\n", [0, [".caratrc:1: option.scroll takes a number"]]],
      ["scroll past the limit keeps the value before it", "option.scroll 4\noption.scroll 10000\n", [4, [".caratrc:2: option.scroll takes a number from 0 to 9999"]]],
      ["scroll at the limit", "option.scroll 9999\n", [9999, []]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      [D::Options.from_config(config).scroll, config.report]
    end
    t.assert_equal(0, options.scroll, "the shipped scroll is 0")
    t.assert_equal([false, true, true, true], [options.ignorecase, options.smartcase, options.hlsearch, options.incsearch], "the shipped search options")

    # The search options: rows are [label, project lines, [ignorecase,
    # smartcase, hlsearch, incsearch]].
    t.table([
      ["Neovim's search defaults", "", [false, false, true, true]],
      ["the search options are stored", "option.ignorecase true\noption.smartcase true\noption.hlsearch false\noption.incsearch false\n", [true, true, false, false]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      read = D::Options.from_config(config)
      [read.ignorecase, read.smartcase, read.hlsearch, read.incsearch]
    end

    # The hidden option: rows are [label, project lines, [hidden,
    # problems]]; on in Options.new and in the shipped configuration.
    t.assert_equal([true, true], [D::Options.new.hidden, options.hidden], "hidden is on in the shipped options")
    t.table([
      ["hidden is on by default", "", [true, []]],
      ["hidden is stored", "option.hidden false\n", [false, []]],
      ["hidden takes true or false", "option.hidden maybe\n", [true, [".caratrc:1: option.hidden takes true or false"]]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      [D::Options.from_config(config).hidden, config.report]
    end

    # The start screen options: rows are [label, project lines,
    # [startscreen, reducedmotion, problems]].
    t.table([
      ["the start screen on, with its animation, by default", "", [true, false, []]],
      ["both are stored", "option.startscreen false\noption.reducedmotion true\n", [false, true, []]],
      ["each takes true or false", "option.startscreen yes\noption.reducedmotion 1\n", [true, false, [".caratrc:1: option.startscreen takes true or false", ".caratrc:2: option.reducedmotion takes true or false"]]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      read = D::Options.from_config(config)
      [read.startscreen, read.reducedmotion, config.report]
    end
    t.assert_equal([true, false], [options.startscreen, options.reducedmotion], "the shipped start screen options")

    # The cursorline option: rows are [label, project lines, [cursorline,
    # problems]].
    t.table([
      ["off by default, as in Neovim", "", [false, []]],
      ["turned on", "option.cursorline true\n", [true, []]],
      ["a later line wins", "option.cursorline true\noption.cursorline false\n", [false, []]],
      ["takes true or false", "option.cursorline yes\n", [false, [".caratrc:1: option.cursorline takes true or false"]]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      read = D::Options.from_config(config)
      [read.cursorline, config.report]
    end
    t.assert_equal(true, options.cursorline, "the shipped configuration turns the cursor line on")

    # The indent guides' options, A character too wide or too long among
    # them: rows are [label, project lines,
    # [indentguides, the guide character, the code drawn, problems]].
    # Scenario: A value that is not a flag (yes is refused, the setting kept).
    t.table([
      ["the guides are off by default, as Neovim draws none", "", [false, "┊", 0x250a, []]],
      ["the guides turned on", "option.indentguides true\n", [true, "┊", 0x250a, []]],
      ["another character", "option.indentguides.char ▏\n", [false, "▏", 0x258f, []]],
      ["an ASCII character", "option.indentguides.char :\n", [false, ":", 58, []]],
      ["the ASCII fallback: | for a character outside ASCII with the ascii icon set", "option.icons ascii\n", [false, "┊", 124, []]],
      ["an ASCII character is kept with the ascii icon set", "option.icons ascii\noption.indentguides.char :\n", [false, ":", 58, []]],
      ["a value that is not a guide setting keeps the guides' earlier setting", "option.indentguides true\noption.indentguides yes\n", [true, "┊", 0x250a, [".caratrc:2: option.indentguides takes true, false, or scope"]]],
      ["a character too long is refused, the one before kept", "option.indentguides.char ab\n", [false, "┊", 0x250a, [".caratrc:1: option.indentguides.char takes one character one column wide"]]],
      ["a character too wide is refused, the one before kept", "option.indentguides.char :\noption.indentguides.char 日\n", [false, ":", 58, [".caratrc:2: option.indentguides.char takes one character one column wide"]]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      read = D::Options.from_config(config)
      [read.indentguides, read.indentguides_char, read.guide_code, config.report]
    end
    # The guides' scope, per value: rows are [label, project lines,
    # [indentguides, indentguides_scope, the value read back, problems]].
    t.table([
      ["fresh options draw no guide and no scope", "", [false, false, "false", []]],
      ["true draws every guide", "option.indentguides true\n", [true, false, "true", []]],
      ["false draws none", "option.indentguides false\n", [false, false, "false", []]],
      ["scope draws the cursor's block alone", "option.indentguides scope\n", [true, true, "scope", []]],
      ["scope after true turns the scope on", "option.indentguides true\noption.indentguides scope\n", [true, true, "scope", []]],
      ["true after scope turns the scope off", "option.indentguides scope\noption.indentguides true\n", [true, false, "true", []]],
      ["false after scope turns both off", "option.indentguides scope\noption.indentguides false\n", [false, false, "false", []]],
      ["another word is refused, the scope before kept", "option.indentguides scope\noption.indentguides blocks\n", [true, true, "scope", [".caratrc:2: option.indentguides takes true, false, or scope"]]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      read = D::Options.from_config(config)
      [read.indentguides, read.indentguides_scope, read.value_of("indentguides"), config.report]
    end
    # Scenario: The shipped configuration turns them on (the cursor's block
    # alone, in the guide character).
    t.assert_equal([true, true, "scope", "┊"], [options.indentguides, options.indentguides_scope, options.value_of("indentguides"), options.indentguides_char], "the shipped configuration draws the cursor's block guide alone, in ┊")

    # The whitespace marks' options: rows are [label, project lines, [list,
    # listchars, the codes drawn for the tab's three marks, trail, and
    # nbsp, problems]]. The rows from "an unknown key" on prove:
    # Scenario: A listchars value that does not read is refused
    refused = ".caratrc:1: option.listchars takes tab:xy, trail:x, and nbsp:x, comma-separated, each one column wide"
    t.table([
      ["the marks are off by default, with Neovim's listchars", "", [false, "tab:> ,trail:-,nbsp:+", [62, 32, 0, 45, 43], []]],
      ["the marks turned on", "option.list true\n", [true, "tab:> ,trail:-,nbsp:+", [62, 32, 0, 45, 43], []]],
      ["a tab with a last mark", "option.listchars tab:<->\n", [false, "tab:<->", [60, 45, 62, 0, 0], []]],
      ["a later item of a key wins", "option.listchars trail:a,nbsp:n,trail:b\n", [false, "trail:a,nbsp:n,trail:b", [0, 0, 0, 98, 110], []]],
      ["an empty value draws no mark", "option.listchars \"\"\n", [false, "", [0, 0, 0, 0, 0], []]],
      ["the ASCII marks: Neovim's for marks outside ASCII with the ascii icon set", "option.icons ascii\noption.listchars \"tab:→ ,trail:·,nbsp:␣\"\n", [false, "tab:→ ,trail:·,nbsp:␣", [62, 32, 0, 45, 43], []]],
      ["an ASCII mark is kept with the ascii icon set", "option.icons ascii\noption.listchars tab:→x→,trail:~,nbsp:·\n", [false, "tab:→x→,trail:~,nbsp:·", [62, 120, 62, 126, 43], []]],
      ["an unknown key is refused", "option.listchars eol:$\n", [false, "tab:> ,trail:-,nbsp:+", [62, 32, 0, 45, 43], [refused]]],
      ["a tab of one character is refused", "option.listchars tab:>\n", [false, "tab:> ,trail:-,nbsp:+", [62, 32, 0, 45, 43], [refused]]],
      ["a tab of four characters is refused", "option.listchars tab:<-->\n", [false, "tab:> ,trail:-,nbsp:+", [62, 32, 0, 45, 43], [refused]]],
      ["a trail of two characters is refused", "option.listchars trail:ab\n", [false, "tab:> ,trail:-,nbsp:+", [62, 32, 0, 45, 43], [refused]]],
      ["an empty nbsp is refused", "option.listchars nbsp:\n", [false, "tab:> ,trail:-,nbsp:+", [62, 32, 0, 45, 43], [refused]]],
      ["an item without a colon is refused", "option.listchars tab\n", [false, "tab:> ,trail:-,nbsp:+", [62, 32, 0, 45, 43], [refused]]],
      ["an empty item is refused", "option.listchars trail:-,,nbsp:+\n", [false, "tab:> ,trail:-,nbsp:+", [62, 32, 0, 45, 43], [refused]]],
      ["a mark two columns wide is refused, the value before kept", "option.listchars trail:~\noption.listchars trail:日\n", [false, "trail:~", [0, 0, 0, 126, 0], [refused.sub(":1:", ":2:")]]],
      ["list takes true or false", "option.list yes\n", [false, "tab:> ,trail:-,nbsp:+", [62, 32, 0, 45, 43], [".caratrc:1: option.list takes true or false"]]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      read = D::Options.from_config(config)
      [read.list, read.listchars, [read.listchar_code("tab", 0), read.listchar_code("tab", 1), read.listchar_code("tab", 2), read.listchar_code("trail", 0), read.listchar_code("nbsp", 0)], config.report]
    end
    # Scenario: The shipped list options.
    t.assert_equal([false, "tab:→ ,trail:·,nbsp:␣", [0x2192, 32, 0, 0xb7, 0x2423]], [options.list, options.listchars, [options.listchar_code("tab", 0), options.listchar_code("tab", 1), options.listchar_code("tab", 2), options.listchar_code("trail", 0), options.listchar_code("nbsp", 0)]], "The shipped list options: list off, the marks → ·, and ␣")

    # The scope guide in ASCII: the cursor's block is drawn in the solid │,
    # | with the ascii icon set, whatever the guide character.
    ascii = D::Options.new
    ascii.icons = "ascii"
    ascii_kept = D::Options.new
    ascii_kept.icons = "ascii"
    ascii_kept.indentguides_char = ":"
    t.assert_equal([0x2502, 124, 124], [D::Options.new.scope_guide_code, ascii.scope_guide_code, ascii_kept.scope_guide_code], "the scope guide is │, | with the ascii icon set")

    # option.keyhints.delay: the key hints' wait, 0 to 10000, 300 by default.
    delays = []
    reports = []
    ["", "option.keyhints.delay 0\n", "option.keyhints.delay 10000\n", "option.keyhints.delay 10001\n", "option.keyhints.delay soon\n"].each do |text|
      config = D::Config.new
      config.read(".caratrc", text, false)
      delays << D::Options.from_config(config).keyhints_delay
      reports << config.report.length
    end
    t.assert_equal([[300, 0, 10000, 300, 300], [0, 0, 0, 1, 1]], [delays, reports], "keyhints.delay takes 0 to 10000 and keeps the earlier value otherwise")

    # option.layout.*: the slot sizes, 0 to 500, 0 by default.
    t.table([
      ["the slots keep the view's size by default", "", [[0, 0, 0], []]],
      ["each slot takes its size", "option.layout.left_width 24\noption.layout.right_width 40\noption.layout.panel_height 500\n", [[24, 40, 500], []]],
      ["a size above 500 is refused", "option.layout.panel_height 501\n", [[0, 0, 0], [".caratrc:1: option.layout.panel_height takes a number from 0 to 500"]]],
      ["a word is refused", "option.layout.left_width wide\n", [[0, 0, 0], [".caratrc:1: option.layout.left_width takes a number"]]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      read = D::Options.from_config(config)
      [[read.slot_size(:left), read.slot_size(:right), read.slot_size(:bottom)], config.report]
    end

    # option.breadcrumbs: when file windows show a winbar. Rows are
    # [label, project lines, [mode, problems]].
    t.table([
      ["auto by default", "", ["auto", []]],
      ["always is stored", "option.breadcrumbs always\n", ["always", []]],
      ["never is stored", "option.breadcrumbs never\n", ["never", []]],
      ["a later line wins", "option.breadcrumbs never\noption.breadcrumbs auto\n", ["auto", []]],
      ["an unknown mode is refused and keeps auto", "option.breadcrumbs sometimes\n", ["auto", [".caratrc:1: unknown breadcrumbs mode sometimes"]]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      read = D::Options.from_config(config)
      [read.breadcrumbs, config.report]
    end
    t.assert_equal("auto", options.breadcrumbs, "the shipped configuration shows breadcrumbs with two or more file windows")

    # option.showtabline: when the tab row shows (config-files scenarios):
    # "A value from a line"
    # "A value out of range"
    # Rows are [label, project lines, [value, problems]]; Options.new keeps
    # 1, the shipped file says 2.
    t.table([
      ["1 by default for an Options built in code", "", [1, []]],
      ["0 is stored", "option.showtabline 0\n", [0, []]],
      ["2 is stored", "option.showtabline 2\n", [2, []]],
      ["a later line wins", "option.showtabline 0\noption.showtabline 1\n", [1, []]],
      ["3 is refused and keeps the value before it", "option.showtabline 0\noption.showtabline 3\n", [0, [".caratrc:2: option.showtabline takes a number from 0 to 2"]]],
      ["a negative number is refused", "option.showtabline -1\n", [1, [".caratrc:1: option.showtabline takes a number"]]],
      ["a word is refused", "option.showtabline always\n", [1, [".caratrc:1: option.showtabline takes a number"]]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      read = D::Options.from_config(config)
      [read.showtabline, config.report]
    end
    t.assert_equal(2, options.showtabline, "The shipped default is 2: the shipped configuration always shows the tab row")

    # option.winborder: the float border. Rows are [label, project lines,
    # [style, problems]]. Scenarios: The shipped border is rounded (the
    # assertion after the table), An unknown border style.
    t.table([
      ["rounded by default", "", ["rounded", []]],
      ["single is stored", "option.winborder single\n", ["single", []]],
      ["double is stored", "option.winborder double\n", ["double", []]],
      ["solid is stored", "option.winborder solid\n", ["solid", []]],
      ["none is stored", "option.winborder none\n", ["none", []]],
      ["an unknown border style is refused and keeps the one before", "option.winborder rounded\noption.winborder thick\n", ["rounded", [".caratrc:2: unknown border style thick"]]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      read = D::Options.from_config(config)
      [read.winborder, config.report]
    end
    t.assert_equal("rounded", options.winborder, "the shipped border is rounded")

    # option.jumptab: what a jump does with the tab it leaves. Rows are
    # [label, project lines, [mode, problems]]. Scenario: An unknown
    # jumptab mode is refused and keeps the earlier value.
    t.table([
      ["keep, Vim's, without a configuration", "", ["keep", []]],
      ["replace is stored", "option.jumptab replace\n", ["replace", []]],
      ["keep is stored after replace", "option.jumptab replace\noption.jumptab keep\n", ["keep", []]],
      ["An unknown jumptab mode is refused and keeps the earlier value", "option.jumptab sometimes\n", ["keep", [".caratrc:1: unknown jumptab mode sometimes"]]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      read = D::Options.from_config(config)
      [read.jumptab, config.report]
    end
    t.assert_equal("replace", options.jumptab, "the shipped configuration lets a jump take the tab it leaves")

    # option.gt: what gt and gT move between. Rows are [label, project
    # lines, [mode, follows buffers, problems]].
    t.table([
      ["tabpages, Vim's, without a configuration", "", ["tabpages", false, []]],
      ["buffers is stored", "option.gt buffers\n", ["buffers", true, []]],
      ["tabpages is stored after buffers", "option.gt buffers\noption.gt tabpages\n", ["tabpages", false, []]],
      ["An unknown gt mode is refused and keeps the earlier value", "option.gt pages\n", ["tabpages", false, [".caratrc:1: unknown gt mode pages"]]]
    ]) do |text|
      config = D::Config.new
      config.read(".caratrc", text.to_s, false)
      read = D::Options.from_config(config)
      [read.gt, read.gt_follows_buffers?, config.report]
    end
    t.assert_equal([D::Options::GT_BUFFERS, true], [options.gt, options.gt_follows_buffers?], "the shipped configuration moves gt and gT between the buffer tabs")

    # The rule :set shares with a line: problem gives a line's message or
    # "" for a value it stores, assign stores it, and value_of words the
    # value back as a line does. Rows are [label, [name, word], [problem,
    # value after assign when there is none]].
    t.cases([
      ["a number in range is stored", ["tabstop", "4"], ["", "4"]],
      ["a number out of range is the line's message", ["tabstop", "0"], ["option.tabstop takes a number from 1 to 9999", "8"]],
      ["showtabline past 2", ["showtabline", "3"], ["option.showtabline takes a number from 0 to 2", "1"]],
      ["undolevels past its limit", ["undolevels", "10001"], ["option.undolevels takes a number from 0 to 10000", "1000"]],
      ["a flag", ["number", "true"], ["", "true"]],
      ["a known word", ["winborder", "single"], ["", "single"]],
      ["an unknown word", ["icons", "emoji"], ["unknown icon set emoji", "unicode"]],
      ["listchars that does not read", ["listchars", "eol:$"], ["option.listchars takes tab:xy, trail:x, and nbsp:x, comma-separated, each one column wide", "tab:> ,trail:-,nbsp:+"]],
      ["empty listchars draws no mark", ["listchars", ""], ["", ""]],
      ["a name that is no member has no value", ["wrap", "true"], ["", ""]]
    ]) do |pair|
      name = pair[0].to_s
      word = pair[1].to_s
      read = D::Options.new
      message = read.problem(name, "option.#{name}", word)
      read.assign(name, word) if message.empty?
      [message, read.value_of(name)]
    end
    shipped = D::Options.shipped
    t.assert_equal(["2", "true", "rounded", "1000"], [shipped.value_of("tabstop"), shipped.value_of("number"), shipped.value_of("winborder"), shipped.value_of("undolevels")], "Options.shipped reads config/default.caratrc alone")

    # keymap.reading lines bind in normal mode of a reading view's buffer
    # and in no editor mode, as keymap.pick lines do in a pick list's.
    # markdown-reading, scenario "The shipped reading keys".
    defaults = D::Config.new
    defaults.read_defaults("config/default.caratrc", D::DEFAULT_CARATRC)
    known = known_of(defaults)
    reading = reading_of(defaults, known)
    editor = D::Keymap.new
    editor.add_checked(defaults, known)
    t.table([
      ["q leaves the view", "q", ["docs.toggle_reading", "none"]],
      ["i opens the source", "i", ["docs.edit_source", "mode.insert"]],
      ["a opens the source after the cursor", "a", ["docs.edit_source_after", "mode.insert_after"]],
      ["o opens the source on a new line", "o", ["docs.edit_source_below", "mode.insert_open_below"]],
      ["a key the scope does not bind", "x", ["", "operator.delete_char"]]
    ]) do |keys|
      from_reading = reading.lookup(D::Mode::NORMAL, codes(keys.to_s))
      from_editor = editor.lookup(D::Mode::NORMAL, codes(keys.to_s))
      [from_reading.value.to_s, from_editor.kind == :none ? "none" : from_editor.value.to_s]
    end
    t.assert_equal([], defaults.report, "the shipped reading lines read cleanly")

    # markdown-reading, scenario "A reading line binds only in the reading view".
    own = D::Config.new
    own.read(".caratrc", "keymap.reading <leader>x docs.toggle_reading\nkeymap.reading q none\nkeymap.reading zq foo.bar\nkeymap.leader <Space>\n", true)
    own_known = D::Keymap.no_actions
    own_known["docs.toggle_reading"] = true
    own_editor = D::Keymap.new
    own_editor.add_checked(own, own_known)
    own_reading = reading_of(own, own_known)
    t.assert_equal([".caratrc:3: unknown action foo.bar"], own.report, "a bad keymap.reading line is reported with its file and line")
    t.assert_equal([:match, :none, :none], [own_reading.lookup(D::Mode::NORMAL, codes("<leader>x")).kind, own_editor.lookup(D::Mode::NORMAL, codes("<leader>x")).kind, own_reading.lookup(D::Mode::INSERT, codes("<leader>x")).kind], "a reading line binds in the reading keymap alone, in normal mode only")
    t.assert_equal([:none, :match], [reading_of(own, own_known).lookup(D::Mode::NORMAL, codes("q")).kind, reading_of(defaults, known).lookup(D::Mode::NORMAL, codes("q")).kind], "none removes a reading binding")

    # markdown-reading, scenario "A project file's reading line".
    project = D::Config.new
    project.read(".caratrc", "keymap.reading zq docs.toggle_reading\nkeymap.reading zw :w<CR>\nkeymap.reading zc mode.cmdline\nkeymap.reading zs file.save\n", false)
    project_editor = D::Keymap.new
    project_editor.add_checked(project, known)
    project_reading = reading_of(project, known)
    t.assert_equal([".caratrc:2: key sequences are not read from a project file", ".caratrc:3: mode.cmdline is not bound in reading mode from a project file", ".caratrc:4: file.save is not bound from a project file"], project.report, "a project file's reading line binds an action it may bind and is refused the rest, as its other lines are")
    t.assert_equal([:match, :none, :none, :none], [project_reading.lookup(D::Mode::NORMAL, codes("zq")).kind, project_reading.lookup(D::Mode::NORMAL, codes("zw")).kind, project_reading.lookup(D::Mode::NORMAL, codes("zc")).kind, project_reading.lookup(D::Mode::NORMAL, codes("zs")).kind], "only the allowed project line is bound in the reading keymap")

    t.finish
  end
end

DomainOptionsConfigTest.main if __FILE__ == $0
