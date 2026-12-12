require_relative "themes"
require_relative "icons"
require_relative "config"
require_relative "rc_value"
require_relative "utf8"
require_relative "key"
require_relative "display_width"
require_relative "border_style"
require_relative "default_config"

module Carat
  module Domain
    # Typed options with Vim names, plus icons, Carat's own: the icon set
    # plugins draw with, "unicode" (the default), "nerd", or "ascii".
    # timeoutlen is the milliseconds the keymap waits for the rest
    # of an ambiguous binding. scroll is the lines <C-d> and <C-u>
    # scroll, half the window when 0. Only the ones the editor
    # reads are members; local options arrive later. undolevels is how many undo states a buffer
    # keeps. theme names the palette, background says whether the
    # terminal ("terminal") or the palette ("theme") paints the
    # background, and syntax_on is the switch of :syntax on and
    # :syntax off, on from the start as in Neovim. keyhints_delay
    # is the milliseconds a waiting prefix waits before its key
    # hints show, 0 for none. layout_left_width, layout_right_width,
    # and layout_panel_height size the slots of every tab page, 0
    # keeping the size the view asks for. startscreen shows the start
    # screen when the editor starts without a file, and reducedmotion
    # shows its last frame without the animation. cursorline draws the
    # cursor's line in the current window over the CursorLine background.
    # breadcrumbs says when file windows show a winbar: "auto" with two
    # or more file windows, "always", or "never". indentguides draws a
    # guide at each shiftwidth level of file windows' indentation, in
    # indentguides_char, one character one column wide, the cursor's block
    # in the solid SCOPE_GUIDE; with indentguides_scope only that block's
    # guide is drawn (option.indentguides scope). winborder is the
    # border style of floats, Neovim's option (BorderStyle). jumptab is
    # "replace" when a jump takes the tab of the buffer it leaves, or
    # "keep", Vim's behavior. gt is "buffers" when gt and gT move between
    # the buffer tabs, or "tabpages", Vim's behavior. showtabline is 0
    # when the tab row never shows, 1 when it shows with two or more tab
    # pages or files, 2 when it always does, Neovim's option. list draws
    # the marks of listchars over the tabs, trailing spaces, and no-break
    # spaces of file windows, Neovim's options and default. All but syntax_on
    # come from option lines of the configuration, and :set changes them
    # through problem and assign, as a line does. A Struct record:
    # mutable, with a reader and a writer per member.
    class Options < Struct.new(:number, :relativenumber, :tabstop, :shiftwidth, :expandtab, :autoindent, :scroll, :scrolloff, :icons, :timeoutlen, :undolevels, :theme, :background, :syntax_on, :ignorecase, :smartcase, :hlsearch, :incsearch, :hidden, :startscreen, :reducedmotion, :cursorline, :keyhints_delay, :layout_left_width, :layout_right_width, :layout_panel_height, :breadcrumbs, :indentguides, :indentguides_scope, :indentguides_char, :winborder, :jumptab, :gt, :showtabline, :list, :listchars, keyword_init: true)
      # @rbs @number: bool
      # @rbs @relativenumber: bool
      # @rbs @tabstop: Integer
      # @rbs @shiftwidth: Integer
      # @rbs @expandtab: bool
      # @rbs @autoindent: bool
      # @rbs @scroll: Integer
      # @rbs @scrolloff: Integer
      # @rbs @icons: String
      # @rbs @timeoutlen: Integer
      # @rbs @undolevels: Integer
      # @rbs @theme: String
      # @rbs @background: String
      # @rbs @syntax_on: bool
      # @rbs @ignorecase: bool
      # @rbs @smartcase: bool
      # @rbs @hlsearch: bool
      # @rbs @incsearch: bool
      # @rbs @hidden: bool
      # @rbs @startscreen: bool
      # @rbs @reducedmotion: bool
      # @rbs @cursorline: bool
      # @rbs @keyhints_delay: Integer
      # @rbs @layout_left_width: Integer
      # @rbs @layout_right_width: Integer
      # @rbs @layout_panel_height: Integer
      # @rbs @breadcrumbs: String
      # @rbs @indentguides: bool
      # @rbs @indentguides_scope: bool
      # @rbs @indentguides_char: String
      # @rbs @winborder: String
      # @rbs @jumptab: String
      # @rbs @gt: String
      # @rbs @showtabline: Integer
      # @rbs @list: bool
      # @rbs @listchars: String

      # Vim's defaults, the unicode icon set, the default theme painting its
      # own background, syntax highlighting on, and Neovim's search
      # defaults: hlsearch and incsearch on, ignorecase and smartcase off;
      # hidden on, a modified buffer staying loaded when a window shows
      # another, as in Neovim;
      # the start screen on, with its animation; cursorline and the
      # indent guides and the whitespace marks off, as in Neovim, which
      # draws no guides.
      #: () -> void
      def initialize
        super(number: false, relativenumber: false, tabstop: 8, shiftwidth: 8, expandtab: false, autoindent: false, scroll: 0, scrolloff: 0, icons: "unicode", timeoutlen: 1000, undolevels: 1000, theme: Themes::DEFAULT, background: "theme", syntax_on: true, ignorecase: false, smartcase: false, hlsearch: true, incsearch: true, hidden: true, startscreen: true, reducedmotion: false, cursorline: false, keyhints_delay: KEYHINTS_DELAY, layout_left_width: 0, layout_right_width: 0, layout_panel_height: 0, breadcrumbs: "auto", indentguides: false, indentguides_scope: false, indentguides_char: GUIDE_CHAR, winborder: BorderStyle::DEFAULT, jumptab: JUMPTAB_KEEP, gt: GT_TAB_PAGES, showtabline: SHOWTABLINE_ONLY, list: false, listchars: LISTCHARS)
      end

      # The options a configuration line may set, by name, with the kind
      # of value each takes. Those that are not members are checked and
      # kept for the changes that read them.
      KINDS = {
        "number" => "bool", "relativenumber" => "bool", "expandtab" => "bool", "autoindent" => "bool",
        "ignorecase" => "bool", "smartcase" => "bool", "hlsearch" => "bool", "incsearch" => "bool", "hidden" => "bool", "wrap" => "bool",
        "startscreen" => "bool", "reducedmotion" => "bool", "cursorline" => "bool", "list" => "bool",
        "tabstop" => "integer", "shiftwidth" => "integer", "scroll" => "integer", "scrolloff" => "integer", "timeoutlen" => "integer", "undolevels" => "integer", "keyhints.delay" => "integer", "showtabline" => "integer",
        "layout.left_width" => "integer", "layout.right_width" => "integer", "layout.panel_height" => "integer",
        "clipboard" => "string", "icons" => "string", "theme" => "string", "background" => "string", "breadcrumbs" => "string", "indentguides" => "string", "indentguides.char" => "string", "winborder" => "string", "jumptab" => "string", "gt" => "string", "listchars" => "string"
      }

      # The key hints' default wait in milliseconds and the longest one; 0
      # turns the hints off.
      KEYHINTS_DELAY = 300
      KEYHINTS_DELAY_MAX = 10_000

      # The modes of breadcrumbs: the winbar shows with two or more file
      # windows, on every file window, or never.
      BREADCRUMBS = ["auto", "always", "never"]

      # The words of option.indentguides: every guide, none, or the guide of
      # the cursor's block alone.
      GUIDE_MODES = ["true", "false", "scope"]

      # The modes of jumptab: a jump to a buffer with no tab takes the tab
      # of the buffer it leaves, or keeps it beside the target, as Vim.
      JUMPTAB_REPLACE = "replace"
      JUMPTAB_KEEP = "keep"
      JUMPTABS = [JUMPTAB_REPLACE, JUMPTAB_KEEP]

      # The modes of gt: gt and gT move between the buffer tabs, or between
      # the tab pages, as Vim.
      GT_BUFFERS = "buffers"
      GT_TAB_PAGES = "tabpages"
      GTS = [GT_BUFFERS, GT_TAB_PAGES]

      # The values of showtabline, Neovim's option: the tab row never
      # shows, shows only with two or more tab pages or files, or always.
      # An Options built in code keeps the middle one, the rule before the
      # option; the shipped configuration says 2, as Neovim's tabline
      # plugins do.
      SHOWTABLINE_NEVER = 0
      SHOWTABLINE_ONLY = 1
      SHOWTABLINE_ALWAYS = 2

      # The indent guides' default character and the one drawn in its
      # place with the ascii icon set.
      GUIDE_CHAR = "┊"
      GUIDE_ASCII = 124
      # The code point of the solid guide of the cursor's block, │, drawn
      # as GUIDE_ASCII with the ascii icon set.
      SCOPE_GUIDE = 0x2502

      # Neovim's default listchars, and the marks drawn in place of one
      # outside ASCII with the ascii icon set, Neovim's default characters:
      # > and a blank for a tab (> for its last cell), - for a trailing
      # space, + for a no-break space.
      LISTCHARS = "tab:> ,trail:-,nbsp:+"
      TAB_ASCII = 62
      FILL_ASCII = 32
      TRAIL_ASCII = 45
      NBSP_ASCII = 43

      # The largest slot size, in columns or rows.
      SLOT_SIZE_MAX = 500

      # The largest tabstop or shiftwidth, Vim's limit for tabstop: a
      # larger one would make one Tab or >> build a string of that many
      # spaces.
      WIDTH_MAX = 9999

      # The largest scroll or scrolloff, in lines, the largest timeoutlen,
      # in milliseconds, and the most undo states a buffer keeps: far above
      # any useful value, so a project file cannot ask for a huge one.
      LINES_MAX = 9999
      TIMEOUTLEN_MAX = 10_000
      UNDOLEVELS_MAX = 10_000

      # The width a tab takes for display and block columns: tabstop, or 8
      # when tabstop is not positive.
      #: () -> Integer
      def tab_width
        tabstop > 0 ? tabstop : 8
      end

      # Whether a jump to a buffer with no tab takes the tab of the buffer
      # it leaves (jumptab replace), the one place the rule reads it.
      #: () -> bool
      def jump_takes_tab?
        jumptab == JUMPTAB_REPLACE
      end

      # Whether gt and gT move between the buffer tabs (gt buffers), the
      # one place the rule reads it.
      #: () -> bool
      def gt_follows_buffers?
        gt == GT_BUFFERS
      end

      # The code point indent guides are drawn with: the guide character,
      # or | in its place when the icon set is ascii and the character is
      # not.
      #: () -> Integer
      def guide_code
        text = indentguides_char
        code = Utf8.code_at(text, 0, Utf8.size_at(text, 0, text.bytesize))
        return GUIDE_ASCII if code > 127 && icons == "ascii"
        code
      end

      # The code point the guides of the cursor's block are drawn with: the
      # solid SCOPE_GUIDE, or | in its place when the icon set is ascii.
      #: () -> Integer
      def scope_guide_code
        return GUIDE_ASCII if icons == "ascii"
        SCOPE_GUIDE
      end

      # Whether a word can be the guide character: one character, one
      # display column wide, not a control.
      #: (String) -> bool
      def self.guide_char?(word)
        n = word.bytesize
        return false if n == 0
        size = Utf8.size_at(word, 0, n)
        return false if size != n
        code = Utf8.code_at(word, 0, size)
        return false if code < 32 || DisplayWidth.control?(code)
        DisplayWidth.of(code) == 1
      end

      # The code point of mark slot (0, 1, or 2; a tab's first, middle, and
      # last) of a listchars key ("tab", "trail", or "nbsp"), the key's
      # last item winning, or 0 when the key or the slot is not given; one
      # outside ASCII is the key's ASCII mark with the ascii icon set.
      #: (String, Integer) -> Integer
      def listchar_code(key, slot)
        text = listchars
        n = text.bytesize
        at = listchar_value(text, key)
        return 0 if at < 0
        i = 0
        while at < n && text.getbyte(at) != Key::COMMA
          size = Utf8.size_at(text, at, n)
          if i == slot
            code = Utf8.code_at(text, at, size)
            return code unless code > 127 && icons == "ascii"
            return TRAIL_ASCII if key == "trail"
            return NBSP_ASCII if key == "nbsp"
            return slot == 1 ? FILL_ASCII : TAB_ASCII
          end
          i += 1
          at += size
        end
        0
      end

      # Builds options from the option lines of a configuration, applied
      # in order so a later line wins. An unknown option, a value of the
      # wrong kind, a number out of its range, or an unknown icon set,
      # theme, background, or mode is noted on the configuration and keeps
      # the value before it.
      #: (Config) -> Options
      def self.from_config(config)
        options = Options.new
        i = 0
        n = config.count
        while i < n
          line = config.line_at(i)
          options.apply(config, line) if line.scope == "option"
          i += 1
        end
        options
      end

      # The size option of a slot's side (:left, :right, or :bottom).
      #: (Symbol) -> Integer
      def slot_size(side)
        return layout_left_width if side == :left
        return layout_right_width if side == :right
        layout_panel_height
      end

      # Applies one option line, noting its problem on the configuration.
      #: (Config, RcLine) -> void
      def apply(config, line)
        name = line.name
        kind = KINDS[name]
        if kind.nil?
          config.note(line, "unknown option #{name}")
          return nil
        end
        words = line.words
        unless RcValue.valid?(words, kind)
          config.note(line, "#{line.key} #{RcValue.expectation(kind)}")
          return nil
        end
        word = words[0].to_s
        message = problem(name, line.key, word)
        if message.empty?
          assign(name, word)
        else
          config.note(line, message)
        end
        nil
      end

      # What a line setting the option to a word of its kind notes, named
      # by key, or "" when the word can be stored: a number out of its
      # range, an unknown word, or listchars or a guide character that
      # does not read. :set checks its values here too, so it never stores
      # one a line would refuse.
      #: (String, String, String) -> String
      def problem(name, key, word)
        case name
        when "listchars" then listchars?(word) ? "" : "#{key} takes tab:xy, trail:x, and nbsp:x, comma-separated, each one column wide"
        when "indentguides" then GUIDE_MODES.include?(word) ? "" : "#{key} takes true, false, or scope"
        when "indentguides.char" then Options.guide_char?(word) ? "" : "#{key} takes one character one column wide"
        when "tabstop" then range_problem(key, word, 1, WIDTH_MAX)
        when "shiftwidth" then range_problem(key, word, 0, WIDTH_MAX)
        when "scroll", "scrolloff" then range_problem(key, word, 0, LINES_MAX)
        when "timeoutlen" then range_problem(key, word, 0, TIMEOUTLEN_MAX)
        when "undolevels" then range_problem(key, word, 0, UNDOLEVELS_MAX)
        when "keyhints.delay" then range_problem(key, word, 0, KEYHINTS_DELAY_MAX)
        when "layout.left_width", "layout.right_width", "layout.panel_height" then range_problem(key, word, 0, SLOT_SIZE_MAX)
        when "showtabline" then range_problem(key, word, SHOWTABLINE_NEVER, SHOWTABLINE_ALWAYS)
        when "icons" then word_problem(word, Icons.set?(word), "icon set")
        when "theme" then word_problem(word, Themes.known?(word), "theme")
        when "background" then word_problem(word, Themes.background?(word), "background")
        when "breadcrumbs" then word_problem(word, BREADCRUMBS.include?(word), "breadcrumbs mode")
        when "jumptab" then word_problem(word, JUMPTABS.include?(word), "jumptab mode")
        when "gt" then word_problem(word, GTS.include?(word), "gt mode")
        when "winborder" then word_problem(word, BorderStyle.style?(word), "border style")
        else ""
        end
      end

      # Stores a word of the option's kind that problem accepts: a flag
      # as true or false, a number, or the word itself. An option that is
      # no member (wrap, clipboard) is not stored.
      #: (String, String) -> void
      def assign(name, word)
        flag = word == "true"
        case name
        when "number" then self.number = flag
        when "relativenumber" then self.relativenumber = flag
        when "expandtab" then self.expandtab = flag
        when "autoindent" then self.autoindent = flag
        when "ignorecase" then self.ignorecase = flag
        when "smartcase" then self.smartcase = flag
        when "hlsearch" then self.hlsearch = flag
        when "incsearch" then self.incsearch = flag
        when "hidden" then self.hidden = flag
        when "startscreen" then self.startscreen = flag
        when "reducedmotion" then self.reducedmotion = flag
        when "cursorline" then self.cursorline = flag
        when "indentguides"
          self.indentguides = word != "false"
          self.indentguides_scope = word == "scope"
        when "list" then self.list = flag
        when "listchars" then self.listchars = word
        when "indentguides.char" then self.indentguides_char = word
        when "tabstop" then self.tabstop = word.to_i
        when "shiftwidth" then self.shiftwidth = word.to_i
        when "scroll" then self.scroll = word.to_i
        when "scrolloff" then self.scrolloff = word.to_i
        when "timeoutlen" then self.timeoutlen = word.to_i
        when "undolevels" then self.undolevels = word.to_i
        when "keyhints.delay" then self.keyhints_delay = word.to_i
        when "layout.left_width", "layout.right_width", "layout.panel_height" then set_slot_size(name, word.to_i)
        when "showtabline" then self.showtabline = word.to_i
        when "icons" then self.icons = word
        when "theme" then self.theme = word
        when "background" then self.background = word
        when "breadcrumbs" then self.breadcrumbs = word
        when "jumptab" then self.jumptab = word
        when "gt" then self.gt = word
        when "winborder" then self.winborder = word
        end
        nil
      end

      # The option's value as a configuration line words it: "true" or
      # "false", a number, or the word; "" for a name that is no member.
      #: (String) -> String
      def value_of(name)
        case name
        when "number" then number.to_s
        when "relativenumber" then relativenumber.to_s
        when "expandtab" then expandtab.to_s
        when "autoindent" then autoindent.to_s
        when "ignorecase" then ignorecase.to_s
        when "smartcase" then smartcase.to_s
        when "hlsearch" then hlsearch.to_s
        when "incsearch" then incsearch.to_s
        when "hidden" then hidden.to_s
        when "startscreen" then startscreen.to_s
        when "reducedmotion" then reducedmotion.to_s
        when "cursorline" then cursorline.to_s
        when "indentguides" then indentguides_scope ? "scope" : indentguides.to_s
        when "list" then list.to_s
        when "listchars" then listchars
        when "indentguides.char" then indentguides_char
        when "tabstop" then tabstop.to_s
        when "shiftwidth" then shiftwidth.to_s
        when "scroll" then scroll.to_s
        when "scrolloff" then scrolloff.to_s
        when "timeoutlen" then timeoutlen.to_s
        when "undolevels" then undolevels.to_s
        when "keyhints.delay" then keyhints_delay.to_s
        when "layout.left_width" then layout_left_width.to_s
        when "layout.right_width" then layout_right_width.to_s
        when "layout.panel_height" then layout_panel_height.to_s
        when "showtabline" then showtabline.to_s
        when "icons" then icons
        when "theme" then theme
        when "background" then background
        when "breadcrumbs" then breadcrumbs
        when "jumptab" then jumptab
        when "gt" then gt
        when "winborder" then winborder
        else ""
        end
      end

      # The options of the shipped configuration alone, the defaults :set
      # resets to and compares with.
      #: () -> Options
      def self.shipped
        config = Config.new
        config.read_defaults("config/default.caratrc", DEFAULT_CARATRC)
        from_config(config)
      end

      private

      # A number word's problem: "" when it lies from low to high, else
      # the range under the key.
      #: (String, String, Integer, Integer) -> String
      def range_problem(key, word, low, high)
        value = word.to_i
        return "" if value >= low && value <= high
        "#{key} takes a number from #{low} to #{high}"
      end

      # A word's problem: "" when it is known, else the word as an unknown
      # what.
      #: (String, bool, String) -> String
      def word_problem(word, known, what)
        return "" if known
        "unknown #{what} #{word}"
      end

      # The byte index where the characters of key's last item start in a
      # listchars value, or -1 when no item names it.
      #: (String, String) -> Integer
      def listchar_value(text, key)
        n = text.bytesize
        found = -1
        start = 0
        while start < n
          stop = item_stop(text, start)
          colon = item_colon(text, start, stop)
          found = colon + 1 if colon < stop && text.byteslice(start, colon - start).to_s == key
          start = stop + 1
        end
        found
      end

      # Whether a word reads as listchars: comma-separated items of tab
      # with two or three characters, trail and nbsp with one, each
      # character one a guide could be (one column wide, not a control);
      # the empty word draws no mark.
      #: (String) -> bool
      def listchars?(word)
        n = word.bytesize
        start = 0
        while start < n
          stop = item_stop(word, start)
          colon = item_colon(word, start, stop)
          return false if colon >= stop
          key = word.byteslice(start, colon - start).to_s
          count = 0
          at = colon + 1
          while at < stop
            size = Utf8.size_at(word, at, stop)
            return false unless Options.guide_char?(word.byteslice(at, size).to_s)
            count += 1
            at += size
          end
          if key == "tab"
            return false if count < 2 || count > 3
          elsif key == "trail" || key == "nbsp"
            return false if count != 1
          else
            return false
          end
          start = stop + 1
        end
        true
      end

      # The byte index of the comma ending the listchars item that starts
      # at start, or the text's end for the last item.
      #: (String, Integer) -> Integer
      def item_stop(text, start)
        n = text.bytesize
        stop = start
        stop += 1 while stop < n && text.getbyte(stop) != Key::COMMA
        stop
      end

      # The byte index of the colon of the listchars item from start up to
      # stop, or stop when the item has none.
      #: (String, Integer, Integer) -> Integer
      def item_colon(text, start, stop)
        colon = start
        colon += 1 while colon < stop && text.getbyte(colon) != Key::COLON
        colon
      end

      #: (String, Integer) -> void
      def set_slot_size(name, size)
        if name == "layout.left_width"
          self.layout_left_width = size
        elsif name == "layout.right_width"
          self.layout_right_width = size
        else
          self.layout_panel_height = size
        end
      end
    end
  end
end
