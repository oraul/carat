require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module AdaptersFramePresenterTest
  D = Carat::Domain
  INPUT = Carat::Domain::InputState.new
  UI = Carat::Domain::PluginUi.new
  CACHE = Carat::Domain::LineCache.new
  SLOTS = Carat::Domain::StatusSlots.new
  LISTED = Carat::Domain::BufferList.new(tabs: Carat::Domain::TabList.new(window: Carat::Domain::Window.new(buffer: Carat::Domain::Buffer.new(lines: [""], path: nil, line_ending: "\n"))))
  ARRANGE = Carat::UseCases::ArrangeView.new(logs: Carat::Domain::ContainerListener::LogViews.new, cache: CACHE, buffers: LISTED)
  LAST = Carat::Domain::LastSearch.new
  PROMPT = Carat::Domain::SearchPrompt.new
  P = Carat::Adapters::FramePresenter.new(logs: Carat::Domain::ContainerListener::LogViews.new, input: INPUT, plugin_ui: UI, cache: CACHE, last_search: LAST, search_prompt: PROMPT, palette: Carat::Domain::Palette.new, start_screen: Carat::Domain::StartScreen.new, status_bar: Carat::Adapters::StatusBar.new(plugin_ui: UI, slots: SLOTS), tab_bar: Carat::Adapters::TabBar.new(buffers: LISTED), winbar: Carat::Adapters::Winbar.new(symbols: Carat::Domain::SymbolRequest.new), float_painter: Carat::Adapters::FloatPainter.new(cache: CACHE, notices: Carat::Domain::Notices.new(message_history: Carat::Domain::MessageHistory.new)))

  # Draws the state at a size as the editor does: the size goes into the
  # state, ArrangeView lays the windows out, and the presenter reads it.
  #: (Carat::Domain::EditorState, Integer, Integer) -> Carat::Domain::Frame
  def self.draw(state, rows, cols)
    state.resize(rows, cols)
    ARRANGE.call(state)
    P.call(state)
  end

  # The sample page of the reading council, as a Markdown file: its quote
  # is written `Tip:` so the row reads as the mockup does.
  SAMPLE = [
    "# Buffer guide",
    "",
    "carat keeps each open file in a **buffer**. This page shows how buffers, windows and tabs relate, with a `code span`, a [link](#quick-facts) and a list.",
    "",
    "## Quick facts",
    "",
    "- A buffer holds the text of one file.",
    "- A window shows one buffer; several windows can show the same one.",
    "  - Nested: closing a window never closes its buffer.",
    "- Tabs hold layouts of windows.",
    "",
    "1. Open a file with `<leader>ff`.",
    "2. Split it with `^s`.",
    "",
    "> Tip: `:ls` lists every buffer, the current one marked.",
    "",
    "## Commands",
    "",
    "| Command | Does | Key |",
    "| --- | --- | --- |",
    "| `:e FILE` | Opens a file | `<leader>ff` |",
    "| `:bd` | Closes a buffer | `<leader>bd` |",
    "| `:ls` | Lists buffers | none |",
    "",
    "~~~ruby",
    "def line(n)",
    "  @lines.fetch(n, \"\")",
    "end",
    "~~~",
    "",
    "## Flow",
    "",
    "~~~mermaid",
    "flowchart LR",
    "  open[Open file] --> already{Already open?}",
    "  already -- yes --> show[Show its buffer]",
    "  already -- no --> read[Read from disk]",
    "  read --> show",
    "~~~",
    "",
    "---",
    "",
    "That is all for buffers."
  ].join("\n") + "\n"

  # The rows of the council's mockup A, from the winbar row to the last
  # row of the code block, the cursor on the title (the rows after the
  # code block are the diagram, which a later sprint draws).
  MOCKUP = [
      " sample.md › Buffer guide",
      "",
      "    Buffer guide",
      "",
      "    carat keeps each open file in a buffer. This page shows how buffers,",
      "    windows and tabs relate, with a code span, a link and a list.",
      "",
      "",
      "    Quick facts",
      "",
      "    •  A buffer holds the text of one file.",
      "    •  A window shows one buffer; several windows can show the same one.",
      "       ◦  Nested: closing a window never closes its buffer.",
      "    •  Tabs hold layouts of windows.",
      "",
      "    1. Open a file with <leader>ff.",
      "    2. Split it with ^s.",
      "",
      "       Tip: :ls lists every buffer, the current one marked.",
      "",
      "",
      "    Commands",
      "",
      "    Command   Does              Key",
      "    ──────────────────────────────────────",
      "    :e FILE   Opens a file      <leader>ff",
      "    :bd       Closes a buffer   <leader>bd",
      "    :ls       Lists buffers     none",
      "",
      "",
      "    def line(n)",
      "      @lines.fetch(n, \"\")",
      "    end",
      ""
  ]

  # The status bar row of the mockup, its trailing cell of padding left
  # out as a frame's row text leaves it.
  MOCKUP_STATUS = " NORMAL    reading                                                          Top"

  # The whole editor on the sample in an 80 by 47 frame (the 46 rows of
  # the mockup and the message row), the Ruby plugin loaded, the reading
  # view shown and the cursor on the title's first letter.
  #: () -> Carat::Doubles::EditorHarness
  def self.sample_page
    files = Carat::Doubles::MemoryFiles.new
    files.put("sample.md", SAMPLE)
    h = Carat::Doubles::EditorHarness.with_plugins(files, 47, 80, [Carat::Plugins::Ruby::Plugin.new])
    h.open("sample.md")
    h.type("<Space>dr")
    h.type("^")
    h
  end

  # The sample page with option.breadcrumbs never: the reading view shows
  # no winbar and no blank row.
  #: () -> Carat::Doubles::EditorHarness
  def self.never_page
    files = Carat::Doubles::MemoryFiles.new
    files.put("sample.md", SAMPLE)
    h = Carat::Doubles::EditorHarness.with_plugins(files, 47, 80, [Carat::Plugins::Ruby::Plugin.new])
    h.state.options.breadcrumbs = "never"
    h.open("sample.md")
    h.type("<Space>dr")
    h
  end

  # The highlight of count cells of a frame row from column from.
  #: (Carat::Domain::Frame, Integer, Integer, Integer) -> Array[Integer]
  def self.cells_of(frame, row, from, count)
    out = [0]
    out.clear
    c = from
    while c < from + count
      out << frame.cell(row, c).hl
      c += 1
    end
    out
  end

  # Whether the screen shows the file name once and no [reading].
  #: (Carat::Doubles::EditorHarness) -> bool
  def self.names_once?(h)
    names = 0
    i = 0
    while i < h.screen.length
      row = h.screen[i].to_s
      return false if row.include?("[reading]")
      names += 1 if row.include?("sample.md")
      i += 1
    end
    names == 1
  end

  # The first rows of the harness' screen, count of them, joined.
  #: (Carat::Doubles::EditorHarness, Integer) -> Array[String]
  def self.top_rows(h, count)
    out = [""]
    out.clear
    i = 0
    while i < count
      out << h.screen[i].to_s
      i += 1
    end
    out
  end

  # A state over one window showing the lines; the plugins' segments and
  # prompt start empty. The window rows these checks pin are those of no
  # winbar; test/editor_breadcrumbs.rb draws the winbars.
  #: (Array[String], String) -> Carat::Domain::EditorState
  def self.state_for(lines, path)
    buffer = Carat::Domain::Buffer.new(lines: lines, path: path, line_ending: "\n")
    options = Carat::Domain::Options.new
    options.number = true
    options.tabstop = 4
    options.breadcrumbs = "never"
    UI.segments.clear
    UI.owners.clear
    UI.priorities.clear
    UI.close_prompt
    Carat::Domain::EditorState.new(message_history: Carat::Domain::MessageHistory.new, tabs: Carat::Domain::TabList.new(window: Carat::Domain::Window.new(buffer: buffer)), options: options)
  end

  # Rows 0 and 1, joined by a bar, of a frame of one buffer "one" in
  # a.txt under showtabline, with that many files listed (a.txt, then b.txt),
  # a.txt modified or not.
  #: (Integer, Integer, Integer) -> String
  def self.tabline_rows(showtabline, files, modified)
    s = state_for(["one"], "a.txt")
    s.options.icons = "unicode"
    s.options.showtabline = showtabline
    other = D::Buffer.new(lines: ["zz"], path: "b.txt", line_ending: "\n")
    s.buffer.mark_unsaved if modified == 1
    LISTED.add(s.buffer) if files > 0
    LISTED.add(other) if files > 1
    f = draw(s, 7, 30)
    LISTED.remove(other) if files > 1
    LISTED.remove(s.buffer) if files > 0
    "#{f.row_text(0)}|#{f.row_text(1)}"
  end

  # Delete, the C1 controls, and the format code points show as markers and
  # never reach a cell raw.
  #: (Carat::Domain::Frame) -> bool
  def self.control_free?(frame)
    r = 0
    while r < frame.rows
      c = 0
      while c < frame.cols
        code = frame.cell(r, c).code
        return false if code != 0 && Carat::Domain::DisplayWidth.control?(code)
        return false if Carat::Domain::DisplayWidth.format_char?(code)
        c += 1
      end
      r += 1
    end
    true
  end

  # Every cell's code point is ASCII.
  #: (Carat::Domain::Frame) -> bool
  def self.ascii_frame?(frame)
    r = 0
    while r < frame.rows
      c = 0
      while c < frame.cols
        return false if frame.cell(r, c).code > 127
        c += 1
      end
      r += 1
    end
    true
  end

  # The distinct characters of the cells in WinSeparator, sorted.
  #: (Carat::Domain::Frame) -> Array[String]
  def self.separator_chars(frame)
    chars = []
    r = 0
    while r < frame.rows
      c = 0
      while c < frame.cols
        cell = frame.cell(r, c)
        if cell.hl == Carat::Domain::Highlight::WINDOW_SEPARATOR
          chars << cell.char unless chars.include?(cell.char)
        end
        c += 1
      end
      r += 1
    end
    chars.sort
  end

  # The visual selection: the Visual highlight on the selected cells of the
  # current window, the cell under the cursor left in its own highlight.
  VIS = D::Highlight::VISUAL

  NOR = D::Highlight::NORMAL

  # Renders lines in a visual mode with the anchor and the cursor given and
  # returns the frame; tabstop is 4 and the gutter six cells wide.
  #: (Array[String], Symbol, Array[Integer], Array[Integer]) -> Carat::Domain::Frame
  def self.visual_frame(lines, mode, anchor, head)
    s = state_for(lines, "a.txt")
    s.mode = mode
    s.window.anchor = Carat::Domain::Position.new(row: anchor[0], col: anchor[1])
    s.cursor.move_to(head[0], head[1])
    draw(s, 6, 20)
  end

  # The highlight of count cells of a row from column from.
  #: (Carat::Domain::Frame, Integer, Integer, Integer) -> Array[Integer]
  def self.row_groups(frame, row, from, count)
    out = []
    c = from
    while c < from + count
      out << frame.cell(row, c).hl
      c += 1
    end
    out
  end

  # The highlight of each cell of a row from frame column 6, where the text
  # starts, for count cells.
  #: (Carat::Domain::Frame, Integer, Integer) -> Array[Integer]
  def self.highlights(frame, row, count)
    out = []
    c = 6
    while c < 6 + count
      out << frame.cell(row, c).hl
      c += 1
    end
    out
  end

  # The text cells of the first rows drawn in MatchParen, as "row:column"
  # with the column counted from the start of the text, for a state whose
  # cursor is at (row, col), in a window of height rows with the text
  # scrolled to top.
  #: (Array[String], Integer, Integer, Integer, Integer, Symbol) -> Array[String]
  def self.paired(lines, row, col, rows, top, mode)
    s = state_for(lines, "a.txt")
    s.mode = mode
    s.window.top = top
    s.cursor.move_to(row, col)
    drawn_pairs(s, rows)
  end

  # The MatchParen cells of the first rows of a state, as paired lists them.
  #: (Carat::Domain::EditorState, Integer) -> Array[String]
  def self.drawn_pairs(s, rows)
    f = draw(s, rows, 20)
    out = []
    r = 0
    while r < rows - 2
      c = 6
      while c < 20
        out << (r.to_s + ":" + (c - 6).to_s) if f.cell(r, c).hl == D::Highlight::MATCH_PAREN
        c += 1
      end
      r += 1
    end
    out
  end

  # A pair whose window holds a closed fold on another row.
  #: () -> Array[String]
  def self.folded_pair
    s = state_for(["a (b) c", "x", "y", "z"], "a.txt")
    s.window.folds.create(2, 3)
    s.window.folds.close_at(2)
    s.cursor.move_to(0, 2)
    drawn_pairs(s, 6)
  end

  # Lines whose brackets lie more code points apart than PAIR_BUDGET.
  #: () -> Array[String]
  def self.over_budget
    wide = "x" * 100_001
    ["(", wide, wide, ")"]
  end

  # The MatchParen cells of the named case, by paired.
  #: (String) -> Array[String]
  def self.pair_case(name)
    nm = D::Mode::NORMAL
    far = ["(", "a", "b", "c", "d", ")"]
    case name
    when "the cursor on the opening parenthesis" then paired(["a (b) c", "xyz"], 0, 2, 6, 0, nm)
    when "the cursor on the closing parenthesis" then paired(["a (b) c", "xyz"], 0, 4, 6, 0, nm)
    when "square brackets" then paired(["[a]", "xyz"], 0, 0, 6, 0, nm)
    when "braces across rows, cursor on the closer" then paired(["{", "  a", "}"], 2, 0, 6, 0, nm)
    when "braces across rows, cursor on the opener" then paired(["{", "  a", "}"], 0, 0, 6, 0, nm)
    when "nested pairs of its kind are counted" then paired(["((a))"], 0, 1, 6, 0, nm)
    when "the cursor on text draws no pair" then paired(["a (b) c"], 0, 0, 6, 0, nm)
    when "an unmatched bracket draws none" then paired(["a (b c"], 0, 2, 6, 0, nm)
    when "a partner below the window draws none" then paired(far, 0, 0, 6, 0, nm)
    when "a partner above the window draws none" then paired(far, 5, 0, 6, 2, nm)
    when "a pair on later rows is drawn" then paired(["x", "(", "a", ")"], 1, 0, 6, 0, nm)
    when "visual mode keeps the Visual selection over the pair" then paired(["a (b) c"], 0, 2, 6, 0, D::Mode::VISUAL)
    when "insert mode draws none" then paired(["a (b) c"], 0, 2, 6, 0, D::Mode::INSERT)
    when "a window with a closed fold elsewhere draws none" then folded_pair
    when "a partner past the search budget draws none" then paired(over_budget, 0, 0, 6, 0, nm)
    else ["unknown case " + name]
    end
  end

  # The cursor-line layer of highlight ids.
  LIT = D::Highlight::CURSOR_LINE_LAYER

  # For the first rows of a frame, 1 where the cell at column col is on
  # the cursor-line layer and 0 elsewhere.
  #: (Carat::Domain::Frame, Integer, Integer) -> Array[Integer]
  def self.lit_rows(frame, rows, col)
    out = []
    r = 0
    while r < rows
      out << (frame.cell(r, col).hl >= LIT ? 1 : 0)
      r += 1
    end
    out
  end

  # The cursor line in one case, by name: which of the first rows are lit
  # at a column, after the steps the case takes.
  #: (String) -> Array[Integer]
  def self.cursor_line(name)
    s = state_for(["one", "two", "three"], "a.txt")
    s.options.cursorline = name != "off"
    s.cursor.move_to(1, 0)
    case name
    when "the gutter"
      return lit_rows(draw(s, 6, 14), 4, 0)
    when "the blanks after the text"
      return lit_rows(draw(s, 6, 14), 4, 13)
    when "j"
      s.cursor.move_to(0, 0)
      draw(s, 6, 14)
      draw(s, 6, 14)
      s.cursor.move_to(1, 0)
      draw(s, 6, 14)
      return lit_rows(draw(s, 6, 14), 4, 4)
    when "turned off"
      draw(s, 6, 14)
      draw(s, 6, 14)
      s.options.cursorline = false
      draw(s, 6, 14)
      return lit_rows(draw(s, 6, 14), 4, 4)
    when "stacked", "stacked, top focused"
      draw(s, 9, 14)
      top = s.tab.layout.split(0, false, 0, 5)
      s.tab.focus(top) if name == "stacked, top focused"
      s.window.cursor.move_to(0, 0)
      return lit_rows(draw(s, 9, 14), 8, 4)
    when "side by side"
      draw(s, 6, 21)
      s.tab.layout.split(0, true, 0, 5)
      s.window.cursor.move_to(0, 0)
      f = draw(s, 6, 21)
      return [lit_rows(f, 1, 4)[0], lit_rows(f, 1, 9)[0], lit_rows(f, 1, 15)[0], lit_rows(f, 1, 20)[0]]
    end
    lit_rows(draw(s, 6, 14), 4, 4)
  end

  # The cursor shape of a frame drawn in a mode, by its keymap name.
  #: (String) -> Symbol
  def self.shape_in(mode)
    s = state_for(["one"], "a.txt")
    s.mode = D::Mode.from_name(mode) || D::Mode::NORMAL
    draw(s, 6, 14).cursor_shape
  end

  # The 24-bit color a palette gives the role.
  #: (Array[Integer], Integer) -> Integer
  def self.palette_rgb(palette, role)
    palette_entry(palette, role, 1)
  end

  # The value at offset (1 the 24-bit color, 3 the 16-color index) of a
  # role's row in a palette, -1 for a role it lacks.
  #: (Array[Integer], Integer, Integer) -> Integer
  def self.palette_entry(palette, role, offset)
    i = 0
    while i + 3 < palette.length
      return palette[i + offset] if palette[i] == role
      i += 4
    end
    -1
  end

  # A window over "one", "two", "three" whose first two lines are one
  # closed fold, the cursor on "three".
  #: () -> Carat::Domain::EditorState
  def self.folded_state
    s = state_for(["one", "two", "three"], "a.txt")
    s.window.folds.create(0, 1)
    s.window.folds.close_at(0)
    s.cursor.move_to(2, 0)
    s
  end

  # The closed fold's row: its text in Folded in both carat themes, at
  # 16 colors, under option.icons ascii, under NO_COLOR, and on the
  # cursor line; the rows outside it and an open fold's in Normal.
  #: (Carat::Testing) -> void
  def self.fold_checks(t)
    folded = D::Highlight::FOLDED
    # Scenario: A closed fold's row is in Folded.
    s = folded_state
    f = draw(s, 6, 30)
    t.assert_equal(["   1  +--  2 lines: one·······", "   3  three"], [f.row_text(0), f.row_text(1)], "a closed fold is one row of its fold text, the next line under it")
    t.assert_equal([Array.new(24, folded), D::Highlight::LINE_NUMBER, D::Highlight::NORMAL, D::Highlight::NORMAL], [row_groups(f, 0, 6, 24), f.cell(0, 2).hl, f.cell(1, 6).hl, f.cell(1, 10).hl], "the fold row's text is in Folded from the label to the fill, its number in LineNr, the next line in Normal")
    s.window.folds.open_at(0)
    f = draw(s, 6, 30)
    t.assert_equal(["   1  one", D::Highlight::NORMAL, D::Highlight::NORMAL], [f.row_text(0), f.cell(0, 6).hl, f.cell(1, 6).hl], "an open fold's rows keep Normal")
    # Scenario: The fold row in both carat themes.
    ["carat-dark", "carat-light"].each do |name|
      theme = D::Themes.find(name, "terminal", "")
      palette = D::Themes::PALETTES[D::Themes::NAMES.index(name).to_i]
      s = folded_state
      f = draw(s, 6, 30)
      hl = f.cell(0, 6).hl
      text = f.cell(1, 6).hl
      dim = palette_rgb(palette, D::Themes::DIM)
      basic = palette_entry(palette, D::Themes::DIM, 3)
      t.assert_equal([dim, basic, -1], [theme.fg(hl), theme.fg16(hl), theme.bg(hl)], "the fold row is dim at 24 bits and at 16 colors, on the terminal's background: #{name}")
      t.assert_equal([true, true], [theme.fg(text) != theme.fg(hl), theme.fg16(text) != theme.fg16(hl)], "the fold row differs from the Normal text beside it at 24 bits and at 16 colors: #{name}")
    end
    # Scenario: The fold row under ascii and NO_COLOR.
    s = folded_state
    s.options.icons = "ascii"
    f = draw(s, 6, 30)
    t.assert_equal([folded, folded], [f.cell(0, 6).hl, f.cell(0, 29).hl], "option.icons ascii keeps the fold row in Folded")
    s.options.icons = "unicode"
    P.plain = true
    f = draw(s, 6, 30)
    t.assert_equal([folded, folded], [f.cell(0, 6).hl, f.cell(0, 29).hl], "NO_COLOR keeps the fold row in Folded")
    P.plain = false
    # Scenario: The fold row on the cursor line.
    s = folded_state
    s.options.cursorline = true
    s.cursor.move_to(0, 0)
    f = draw(s, 6, 30)
    t.assert_equal([folded + D::Highlight::CURSOR_LINE_LAYER, folded + D::Highlight::CURSOR_LINE_LAYER, D::Highlight::NORMAL], [f.cell(0, 6).hl, f.cell(0, 29).hl, f.cell(1, 6).hl], "the fold row on the cursor line is Folded on the cursor-line layer")
  end

  # The characters of the split separators, the row's and the column's,
  # of a window split both ways under a border style and an icon set:
  # the cells in WinSeparator, sorted.
  #: (String, String) -> Array[String]
  def self.split_separators(winborder, icons)
    s = state_for(["one", "two", "three"], "a.txt")
    s.options.winborder = winborder
    s.options.icons = icons
    draw(s, 12, 30)
    s.tab.layout.split(0, true, 0, 5)
    s.tab.layout.split(0, false, 0, 5)
    separator_chars(draw(s, 12, 30))
  end

  # The split separators follow option.winborder: the row's and the
  # column's lines of the style and the left tee where they meet, the
  # single line where the style draws none, the ASCII pair and its plus
  # under option.icons ascii.
  # Scenario: Separators follow the border style
  # Scenario: A style with no line keeps the single lines
  #: (Carat::Testing) -> void
  def self.separator_checks(t)
    t.cases([
      ["rounded keeps the Facet look", ["rounded", "unicode"], ["\u2500", "\u2502", "\u251C"]],
      ["single draws the single lines", ["single", "unicode"], ["\u2500", "\u2502", "\u251C"]],
      ["double draws the double lines", ["double", "unicode"], ["\u2550", "\u2551", "\u2560"]],
      ["none keeps a visible line between two windows", ["none", "unicode"], ["\u2500", "\u2502", "\u251C"]],
      ["solid keeps a visible line between two windows", ["solid", "unicode"], ["\u2500", "\u2502", "\u251C"]],
      ["double under ascii draws the ascii pair", ["double", "ascii"], ["+", "-", "|"]],
      ["none under ascii draws the ascii pair", ["none", "ascii"], ["+", "-", "|"]]
    ]) { |pair| split_separators(pair[0].to_s, pair[1].to_s) }
  end

  # glass-warm-chrome, scenarios "The gutter is sign, digits, and two cells" and
  # "A split window keeps its sign column": at 80x24, 120x36, and 160x48
  # the sign column is col 0, the numbers sit right-aligned at cols 1-3, and
  # the code starts at col 6 in a window with no sign, in a window of a
  # split, and at col 7 once the line count has four digits.
  #: (Carat::Testing) -> void
  def self.gutter_checks(t)
    gutter_at(t, 24, 80)
    gutter_at(t, 36, 120)
    gutter_at(t, 48, 160)
  end

  # The gutter checks at one size.
  #: (Carat::Testing, Integer, Integer) -> void
  def self.gutter_at(t, rows, cols)
    s = state_for(["one", "two"], "a.txt")
    f = draw(s, rows, cols)
    t.assert_equal(" |1|  |o", "#{f.cell(0, 0).char}|#{f.cell(0, 3).char}|#{f.cell(0, 4).char}#{f.cell(0, 5).char}|#{f.cell(0, 6).char}", "The gutter is sign 1, digits 3, and 2 cells: the number ends at col 3 and the code starts at col 6 at #{cols} columns")
    t.assert_equal(6, f.cursor_col, "the cursor sits on the code at col 6 at #{cols} columns")
    s.buffer.place_sign("test", 0, 1, "X", D::Highlight::SIGN_COLUMN)
    f = draw(s, rows, cols)
    t.assert_equal("one|X", "#{f.row_text(0)[6, 3]}|#{f.row_text(1)[0, 1]}", "the first sign that arrives shifts nothing at #{cols} columns")
    s.buffer.clear_signs("test")
    s.tab.layout.split(0, true, 0, 5)
    f = draw(s, rows, cols)
    bar = f.row_text(0).index("\u2502").to_i
    t.assert_equal("6 #{bar + 7}", "#{f.row_text(0).index("one").to_i} #{f.row_text(0).rindex("one").to_i}", "A split window keeps its sign column: both windows put the code at x + 6 at #{cols} columns")
    # Scenario: Wide gutter. A buffer of 1000 lines with number on has a gutter seven columns wide.
    big = []
    1000.times { |i| big << "L#{i + 1}" }
    f = draw(state_for(big, "big.txt"), rows, cols)
    t.assert_equal("L1|1", "#{f.row_text(0)[7, 2]}|#{f.row_text(0)[4, 1]}", "four digits widen the gutter to 7 at #{cols} columns")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_frame_presenter")

    separator_checks(t)
    gutter_checks(t)

    # Layout of three lines in a six-row frame.
    s = state_for(["one", "two", "three"], "a.txt")
    f = draw(s, 6, 14)
    t.assert_equal(["   1  one", "   2  two", "   3  three", ""], f.text_rows[0, 4], "window rows with numbers and a blank row past the end")
    t.assert_equal(" NORMAL    a.t", f.row_text(4), "the status bar keeps the pill and cuts the file at 14 columns")
    t.assert_equal("", f.row_text(5), "message row is blank")
    t.assert_equal([D::Highlight::STATUS_MODE_NORMAL, D::Highlight::STATUS], [f.cell(4, 0).hl, f.cell(4, 13).hl], "the pill in the mode's group, the file in the status highlight")
    wide = draw(s, 6, 40)
    t.assert_equal("1:1", wide.row_text(4)[-3, 3], "a wide bar ends with the position")
    t.assert_equal(D::Highlight::STATUS, wide.cell(4, 20).hl, "the status highlight fills the row between")
    narrow = draw(s, 6, 12)
    t.assert_equal(" NORMAL    a", narrow.row_text(4), "the file is cut at the edge of a narrow bar")
    t.assert_equal([D::Highlight::SIGN_COLUMN, D::Highlight::LINE_NUMBER], [f.cell(0, 0).hl, f.cell(0, 1).hl], "the sign column is in SignColumn, the number after it in the line number highlight")
    t.assert_equal(D::Highlight::NORMAL, f.cell(3, 0).hl, "a row past the end draws nothing, so it is in Normal")
    t.assert_equal([0, 6], [f.cursor_row, f.cursor_col], "cursor sits after the gutter")
    t.assert_equal(:block, f.cursor_shape, "block cursor in normal mode")

    s.options.number = false
    f = draw(s, 6, 12)
    t.assert_equal(" one", f.row_text(0), "number off leaves the sign column alone")
    t.assert_equal(1, f.cursor_col, "cursor at column 1, after the sign column, without numbers")

    big = []
    1000.times { |i| big << "L#{i + 1}" }
    s = state_for(big, "big.txt")
    f = draw(s, 6, 20)
    t.assert_equal("    1  L1", f.row_text(0), "gutter widens to the digits of the line count")
    t.assert_equal("1:1", draw(s, 6, 40).row_text(4)[-3, 3], "the start of a long buffer shows the position and no Top")

    # Relative numbers.
    s = state_for(["a", "b", "c"], "a.txt")
    s.options.relativenumber = true
    s.cursor.move_to(1, 0)
    f = draw(s, 6, 12)
    t.assert_equal(["   1  a", "   2  b", "   1  c"], f.text_rows[0, 3], "relative numbers around the cursor with the absolute number on its row")
    s.options.number = false
    f = draw(s, 6, 12)
    t.assert_equal("   0  b", f.row_text(1), "cursor row shows 0 when number is off")

    # Every fifth relative number is LineNrFifth, the others LineNr.
    s = state_for(["a", "b", "c", "d", "e", "f", "g"], "a.txt")
    s.options.relativenumber = true
    s.cursor.move_to(0, 0)
    f = draw(s, 9, 12)
    t.assert_equal([D::Highlight::LINE_NUMBER, D::Highlight::LINE_NUMBER, D::Highlight::LINE_NUMBER, D::Highlight::LINE_NUMBER, D::Highlight::LINE_NUMBER_FIFTH, D::Highlight::LINE_NUMBER], [f.cell(1, 2).hl, f.cell(2, 2).hl, f.cell(3, 2).hl, f.cell(4, 2).hl, f.cell(5, 2).hl, f.cell(6, 2).hl], "Every fifth relative number is LineNrFifth")
    s.options.relativenumber = false
    f = draw(s, 9, 12)
    t.assert_equal(D::Highlight::LINE_NUMBER, f.cell(4, 2).hl, "absolute numbers stay LineNr, even a fifth")

    # Status bar content.
    s = state_for(["ab", "cdef"], "a.txt")
    s.options.icons = "unicode"
    s.buffer.mark_unsaved
    s.cursor.move_to(1, 2)
    f = draw(s, 6, 30)
    t.assert_equal(" NORMAL    a.txt ●", f.row_text(4)[0, 18], "a modified buffer shows the modified icon")
    t.assert_equal("2:3", f.row_text(4)[-3, 3], "the bar shows row:col and no All")
    s = state_for([""], nil)
    f = draw(s, 6, 30)
    t.assert_equal(" NORMAL    [No Name]", f.row_text(4)[0, 20], "unnamed buffer")

    # The cursor line's diagnostic after its code.
    s = state_for(["ab", "cd"], "a.rb")
    published = D::DiagnosticList.new
    published.add(D::Diagnostic.new(row: 0, col: 0, severity: 2, message: "unused"))
    published.add(D::Diagnostic.new(row: 1, col: 0, severity: 1, message: "x" * 80))
    s.buffer.set_diagnostics(published, ["X", "!", "i", "?"])
    f = draw(s, 6, 30)
    t.assert_equal(["!  1  ab  unused", D::Highlight::MESSAGE_DIM, D::Highlight::NORMAL, ""], [f.row_text(0).strip, f.cell(0, 10).hl, f.cell(0, 7).hl, f.row_text(5).strip], "the cursor line's diagnostic after its code in MsgDim, its sign in the gutter, the message row blank")
    s.window.cursor.row = 1
    f = draw(s, 6, 30)
    t.assert_equal(["X  2  cd  " + "x" * 18 + "\u2026", D::Highlight::MESSAGE_DIM, ""], [f.row_text(1), f.cell(1, 28).hl, f.row_text(5).strip], "a long message is cut with an ellipsis at cols - 2")
    s.show("written", false)
    f = draw(s, 6, 30)
    t.assert_equal("written", f.row_text(5).strip, "a pending message wins over the diagnostic")
    t.assert_equal(D::Highlight::MESSAGE_DIM, f.cell(5, 1).hl, "an information message is dim")
    s.clear_message
    s.mode = D::Mode::INSERT
    f = draw(s, 6, 30)
    t.assert_equal("", f.row_text(5).strip, "insert mode draws no indicator over the diagnostic")

    # Message row priorities.
    # Scenario: Message replaces the mode indicator (the icon first).
    # Scenario: An error without a code.
    # Scenario: The error icon follows option.icons.
    # Scenario: An information message is dim.
    # Scenario: The hit-enter line is a question.
    # Scenario: Pending keys are dim.
    # Scenario: NO_COLOR keeps the groups.
    s = state_for(["ab"], "a.txt")
    s.mode = D::Mode::INSERT
    f = draw(s, 6, 30)
    t.assert_equal("", f.row_text(5), "insert mode leaves the message row blank, the pill shows the mode")
    t.assert_equal(:bar, f.cursor_shape, "Shape in insert mode: bar cursor in insert mode")
    s.show("E37: No write since last change (add ! to override)", true)
    f = draw(s, 6, 60)
    # Scenario: Message replaces nothing. The error row reads from column 1 with its icon and the code in their own groups.
    t.assert_equal(" ✖ E37: No write since last change (add ! to override)", f.row_text(5), "an error message in insert mode shows its icon first")
    t.assert_equal([D::Highlight::DIAGNOSTIC_ERROR, D::Highlight::DIAGNOSTIC_ERROR, D::Highlight::MESSAGE_ERROR, D::Highlight::MESSAGE_ERROR, D::Highlight::MESSAGE_ERROR, D::Highlight::MESSAGE_ERROR, D::Highlight::NORMAL, D::Highlight::NORMAL], row_groups(f, 5, 1, 8), "error message: the icon and its space, the code E37: in ErrorMsg, the text in Normal")
    s.show("no such name", true)
    f = draw(s, 6, 60)
    t.assert_equal([" ✖ no such name", D::Highlight::DIAGNOSTIC_ERROR, D::Highlight::NORMAL, D::Highlight::NORMAL], [f.row_text(5), f.cell(5, 1).hl, f.cell(5, 3).hl, f.cell(5, 14).hl], "an error without a code is its icon and its text in Normal")
    ["E:x", "E12x", "e5: y", "E"].each do |text|
      s.show(text, true)
      f = draw(s, 6, 60)
      t.assert_equal([D::Highlight::NORMAL, D::Highlight::NORMAL], [f.cell(5, 3).hl, f.cell(5, 4).hl], "no code in #{text}")
    end
    s.show("E5: ñandú", true)
    f = draw(s, 6, 60)
    t.assert_equal([" ✖ E5: ñandú", D::Highlight::MESSAGE_ERROR, D::Highlight::NORMAL, D::Highlight::NORMAL], [f.row_text(5), f.cell(5, 5).hl, f.cell(5, 7).hl, f.cell(5, 11).hl], "the text after a code keeps its multi-byte letters")
    f = draw(s, 6, 6)
    t.assert_equal(" ✖ E5:", f.row_text(5), "an error row is cut at the screen's width")
    s.options.icons = "ascii"
    t.assert_equal(" X E5: ñandú", draw(s, 6, 60).row_text(5), "option.icons ascii gives the error an X")
    s.options.icons = "unicode"
    P.plain = true
    f = draw(s, 6, 60)
    t.assert_equal([" X E5: ñandú", D::Highlight::DIAGNOSTIC_ERROR, D::Highlight::MESSAGE_ERROR, D::Highlight::NORMAL], [f.row_text(5), f.cell(5, 1).hl, f.cell(5, 3).hl, f.cell(5, 7).hl], "NO_COLOR keeps the groups and draws the icon in ASCII")
    P.plain = false
    s.show("written", false)
    f = draw(s, 6, 60)
    t.assert_equal([" written", D::Highlight::MESSAGE_DIM, D::Highlight::MESSAGE_DIM], [f.row_text(5), f.cell(5, 1).hl, f.cell(5, 7).hl], "an information message is dim from its first to its last cell")
    s.show("one\ntwo", false)
    f = draw(s, 6, 40)
    t.assert_equal([D::Highlight::QUESTION, D::Highlight::QUESTION], [f.cell(5, 1).hl, f.cell(5, 39).hl], "the hit-enter line is a question")
    s.clear_message
    s.mode = D::Mode::NORMAL
    INPUT.pending_keys = [34, 97, 50, 100]
    f = draw(s, 6, 30)
    t.assert_equal(["\"a2d", D::Highlight::MESSAGE_DIM, D::Highlight::MESSAGE_DIM, D::Highlight::MESSAGE_DIM], [f.row_text(5).strip, f.cell(5, 25).hl, f.cell(5, 27).hl, f.cell(5, 28).hl], "the pending keys are dim and end at cols - 2")
    INPUT.take_keys
    # The rows of the command line and the message row in both carat
    # themes: the colors and the bold of each group.
    ["carat-dark", "carat-light"].each do |name|
      theme = D::Themes.find(name, "terminal", "")
      palette = D::Themes::PALETTES[D::Themes::NAMES.index(name).to_i]
      red = palette_rgb(palette, D::Themes::RED)
      fg = theme.fg(D::Highlight::NORMAL)
      dim = palette_rgb(palette, D::Themes::DIM)
      s.show("E37: bad", true)
      f = draw(s, 6, 30)
      t.assert_equal([red, 0, red, D::Theme::BOLD, fg, 0], [theme.fg(f.cell(5, 1).hl), theme.attr(f.cell(5, 1).hl), theme.fg(f.cell(5, 3).hl), theme.attr(f.cell(5, 3).hl), theme.fg(f.cell(5, 8).hl), theme.attr(f.cell(5, 8).hl)], "an error row: a red icon, a bold red code, the text in the foreground: #{name}")
      s.show("written", false)
      f = draw(s, 6, 30)
      t.assert_equal(dim, theme.fg(f.cell(5, 1).hl), "an information message is dim: #{name}")
      s.clear_message
      s.mode = D::Mode::CMDLINE
      s.cmdline = "wq"
      f = draw(s, 6, 30)
      t.assert_equal([dim, fg], [theme.fg(f.cell(5, 1).hl), theme.fg(f.cell(5, 2).hl)], "the colon is dim and the typed text is in the foreground: #{name}")
      s.mode = D::Mode::NORMAL
      INPUT.pending_keys = [34, 97]
      f = draw(s, 6, 30)
      t.assert_equal(dim, theme.fg(f.cell(5, 28).hl), "the pending keys are dim: #{name}")
      INPUT.take_keys
      s.clear_message
    end
    s.clear_message
    fold_checks(t)
    s.mode = D::Mode::CMDLINE
    s.cmdline = "wq"
    f = draw(s, 6, 30)
    t.assert_equal(" :wq", f.row_text(5), "command line with colon")
    t.assert_equal([D::Highlight::MESSAGE_DIM, D::Highlight::NORMAL, D::Highlight::NORMAL], [f.cell(5, 1).hl, f.cell(5, 2).hl, f.cell(5, 3).hl], "the colon is dim and the typed text is Normal")
    t.assert_equal([5, 4], [f.cursor_row, f.cursor_col], "cursor after the command line text")

    # Vertical scrolling with scrolloff.
    lines = []
    20.times { |i| lines << "line #{i + 1}" }
    s = state_for(lines, "a.txt")
    s.options.number = false
    s.options.scrolloff = 2
    row = 0
    while row <= 10
      s.cursor.move_to(row, 0)
      draw(s, 8, 20)
      row += 1
    end
    f = draw(s, 8, 20)
    t.assert_equal(" line 8", f.row_text(0), "first window row shows line 8 after moving to row 10")
    t.assert_equal(3, f.cursor_row, "cursor row is third from the bottom of the six window rows")
    t.assert_equal(7, s.window.top, "window top is 7")
    t.assert_equal("50%", draw(s, 8, 40).row_text(6)[-3, 3], "position shows a percentage")
    s.cursor.move_to(19, 0)
    f = draw(s, 8, 20)
    t.assert_equal(" line 20", f.row_text(5), "last line at the bottom when the cursor reaches it")
    t.assert_equal("20:1", draw(s, 8, 40).row_text(6)[-4, 4].strip, "the end of the buffer shows the position and no Bot")
    s.cursor.move_to(0, 0)
    f = draw(s, 8, 20)
    t.assert_equal(" line 1", f.row_text(0), "scrolls back up to the start")

    # Horizontal scrolling.
    s = state_for(["a" * 29 + "X" + "b" * 10], "a.txt")
    s.options.number = false
    s.cursor.move_to(0, 30)
    f = draw(s, 4, 12)
    t.assert_true(f.cursor_col >= 0 && f.cursor_col < 12, "cursor is inside the frame")
    t.assert_equal("X", f.row_text(0)[f.cursor_col - 1, 1], "the row shows the text around the cursor")
    t.assert_equal(true, f.row_text(0)[0, 1] != "a" || s.window.left > 0, "row no longer starts at column 0")
    s.cursor.move_to(0, 0)
    f = draw(s, 4, 12)
    t.assert_equal(0, s.window.left, "scrolls back to column 0")

    # Tabs and wide characters.
    s = state_for(["a\tb"], "a.txt")
    s.options.number = false
    f = draw(s, 4, 12)
    t.assert_equal(" a   b", f.row_text(0), "tab expands to the next multiple of tabstop")
    s.cursor.move_to(0, 2)
    f = draw(s, 4, 12)
    t.assert_equal(5, f.cursor_col, "cursor after a tab is placed by display width")
    s = state_for(["日x"], "a.txt")
    s.options.number = false
    s.cursor.move_to(0, 1)
    f = draw(s, 4, 12)
    t.assert_equal(3, f.cursor_col, "cursor after a wide character is at column 2")
    t.assert_equal(2, f.cell(0, 1).width, "wide character cell has width 2")
    t.assert_equal("", f.cell(0, 2).char, "the cell after a wide character is a continuation")
    s = state_for(["a\x01b"], "a.txt")
    s.options.number = false
    f = draw(s, 4, 12)
    t.assert_equal(" a^Ab", f.row_text(0), "control characters show as caret notation")

    markers = [
      ["U+007F shows as <7f>", "a\u007Fb", " a<7f>b"],
      ["U+0080 shows as <80>", "a\u0080b", " a<80>b"],
      ["U+009B shows as <9b>", "a\u009Bb", " a<9b>b"],
      ["U+009D shows as <9d>", "a\u009Db", " a<9d>b"],
    ]
    t.table(markers) do |line|
      s = state_for([line.to_s], "a.txt")
      s.options.number = false
      draw(s, 4, 12).row_text(0)
    end
    widths = [
      ["U+007F marker is four cells wide and the frame holds no control", "a\u007Fb", [6, "b", 1, true]],
      ["U+0080 marker is four cells wide and the frame holds no control", "a\u0080b", [6, "b", 1, true]],
      ["U+009B marker is four cells wide and the frame holds no control", "a\u009Bb", [6, "b", 1, true]],
      ["U+009D marker is four cells wide and the frame holds no control", "a\u009Db", [6, "b", 1, true]],
    ]
    t.table(widths) do |line|
      s = state_for([line.to_s], "a.txt")
      s.options.number = false
      f = draw(s, 4, 12)
      [P.display_width(line, 4), f.row_text(0)[6, 1], f.cell(0, 2).width, control_free?(f)]
    end
    # Scenario: Override and zero-width marks as hexadecimal markers
    format_markers = [
      ["U+202E shows as <202e>", "a\u202Eb", " a<202e>b"],
      ["U+200B shows as <200b>", "a\u200Bb", " a<200b>b"],
      ["U+FEFF shows as <feff>", "a\uFEFFb", " a<feff>b"],
      ["U+061C shows as <061c>", "a\u061Cb", " a<061c>b"],
      ["U+2029 shows as <2029>", "a\u2029b", " a<2029>b"],
      ["U+2066 shows as <2066>", "a\u2066b", " a<2066>b"],
      ["U+200A, below the zero-width range, stays raw", "a\u200Ab", " a\u200Ab"],
      ["U+2070, past the invisible operators, stays raw", "a\u2070b", " a\u2070b"]
    ]
    t.table(format_markers) do |line|
      s = state_for([line.to_s], "a.txt")
      s.options.number = false
      draw(s, 4, 12).row_text(0)
    end
    format_widths = [
      ["U+202E marker is six cells wide and the frame holds no format code point", "a\u202Eb", [8, "b", 1, true]],
      ["U+200B marker is six cells wide and the frame holds no format code point", "a\u200Bb", [8, "b", 1, true]]
    ]
    t.table(format_widths) do |line|
      s = state_for([line.to_s], "a.txt")
      s.options.number = false
      f = draw(s, 4, 12)
      [P.display_width(line, 4), f.row_text(0)[8, 1], f.cell(0, 2).width, control_free?(f)]
    end
    # Scenario: Cursor over and after a format marker
    s = state_for(["a\u200Bb"], "a.txt")
    s.options.number = false
    s.cursor.move_to(0, 1)
    f = draw(s, 4, 12)
    t.assert_equal(2, f.cursor_col, "cursor on a format code point sits on the first cell of its marker")
    s.cursor.move_to(0, 2)
    f = draw(s, 4, 12)
    t.assert_equal(8, f.cursor_col, "cursor after a format code point is placed past its six cells")
    s = state_for(["a\u202E\u009B"], "a.txt")
    s.options.number = false
    f = draw(s, 4, 14)
    t.assert_equal(" a<202e><9b>", f.row_text(0), "format and C1 markers mix on one line")
    s = state_for(["a\u202Eb"], "a.txt")
    s.options.number = false
    f = draw(s, 4, 5)
    t.assert_equal(" a", f.row_text(0), "a format marker cut by the window's edge shows as blanks")
    s = state_for(["a\u009Bb"], "a.txt")
    s.options.number = false
    s.cursor.move_to(0, 1)
    f = draw(s, 4, 12)
    t.assert_equal(2, f.cursor_col, "cursor on a C1 control sits on the first cell of its marker")
    s.cursor.move_to(0, 2)
    f = draw(s, 4, 12)
    t.assert_equal(6, f.cursor_col, "cursor after a C1 control is placed past its four cells")
    s = state_for(["a\u009B\x01\u007F"], "a.txt")
    s.options.number = false
    f = draw(s, 4, 12)
    t.assert_equal(" a<9b>^A<7f>", f.row_text(0), "markers and caret notation mix on one line")
    t.assert_true(control_free?(f), "no cell holds a control code point after a mixed line")
    direct = D::Frame.new(rows: 1, cols: 6)
    t.assert_equal(3, direct.put(0, 0, "a\u009Bb", D::Highlight::NORMAL), "put stores one cell per control code point")
    t.assert_equal(["a", 0xFFFD, "b"], [direct.cell(0, 0).char, direct.cell(0, 1).code, direct.cell(0, 2).char], "put stores the replacement character for a C1 control")
    direct.put(0, 0, "\x01\u007F", D::Highlight::NORMAL)
    t.assert_equal([0xFFFD, 0xFFFD], [direct.cell(0, 0).code, direct.cell(0, 1).code], "put stores the replacement character for C0 and delete")
    t.assert_true(control_free?(direct), "a frame written to directly holds no control code point")

    # Resizing.
    s = state_for(["ab"], "a.txt")
    f = draw(s, 24, 80)
    t.assert_equal(24, f.rows, "frame has 24 rows")
    f = draw(s, 10, 40)
    t.assert_equal(10, f.rows, "frame has 10 rows after shrinking")
    t.assert_equal(" NORMAL    a.txt", f.row_text(8)[0, 16], "the status bar moved to row 8")

    # Reuse: renders of the same size paint two frames in turn, so the frame
    # on the screen stays intact while the other is drawn.
    second = draw(s, 10, 40)
    t.assert_true(!second.equal?(f), "the next render paints the other frame")
    s.buffer.insert(D::Position.new(row: 0, col: 0), "x")
    again = draw(s, 10, 40)
    t.assert_true(again.equal?(f), "the render after that repaints the first frame again")
    t.assert_equal("   1  xab", again.row_text(0), "the reused frame shows the new text")
    t.assert_equal("   1  ab", second.row_text(0), "the other frame still shows what it showed")

    # Two stacked windows: the layout is split after a first render sized the
    # window, and the old window at the bottom stays current.
    s = state_for(["one", "two", "three"], "a.txt")
    draw(s, 9, 14)
    top = s.tab.layout.split(0, false, 0, 5)
    f = draw(s, 9, 14)
    t.assert_equal(["   1  one", "   2  two", "   3  three"], f.text_rows[0, 3], "the top window shows the lines")
    t.assert_equal("─" * 14, f.row_text(3), "row 3 is a separator row under the top window")
    t.assert_equal([D::Highlight::WINDOW_SEPARATOR, D::Highlight::WINDOW_SEPARATOR], [f.cell(3, 0).hl, f.cell(3, 13).hl], "the separator row is in WinSeparator")
    t.assert_equal(["   1  one", "   2  two", "   3  three"], f.text_rows[4, 3], "the bottom window shows the same lines")
    t.assert_equal(" NORMAL    a.t", f.row_text(7), "row 7 is the status bar")
    t.assert_equal("", f.row_text(8), "row 8 is the message row")
    s.window.cursor.move_to(1, 0)
    f = draw(s, 22, 40)
    t.assert_equal("2:1", f.row_text(20)[-3, 3], "the bar shows the current window's cursor")
    f = draw(s, 9, 14)
    # Scenario: Cursor in the bottom window. The frame cursor stands in the bottom window, at row 5, column 6 in a 9-row frame.
    t.assert_equal([5, 6], [f.cursor_row, f.cursor_col], "the cursor is placed in the bottom window")
    s.tab.focus(top)
    f = draw(s, 9, 14)
    t.assert_equal([0, 6], [f.cursor_row, f.cursor_col], "focusing the top window moves the cursor there")
    t.assert_equal("1:1", draw(s, 22, 40).row_text(20)[-3, 3], "the bar follows the current window")

    # Two windows side by side with the separator between them.
    s = state_for(["one", "two"], "a.txt")
    draw(s, 6, 21)
    s.tab.layout.split(0, true, 0, 5)
    f = draw(s, 6, 21)
    t.assert_equal("   1  one \u2502   1  one", f.row_text(0), "both windows on row 0 with the separator at column 10")
    t.assert_equal("   2  two \u2502   2  two", f.row_text(1), "row 1 too")
    t.assert_equal("          \u2502", f.row_text(2), "blank rows past the end in both windows")
    t.assert_equal(D::Highlight::WINDOW_SEPARATOR, f.cell(0, 10).hl, "the separator is in WinSeparator")
    t.assert_equal(D::Highlight::NORMAL, f.cell(2, 0).hl, "a row past the end holds no glyph, so it is in Normal")
    t.assert_equal(" NORMAL    a.txt", f.row_text(4)[0, 16], "row 4 is one status bar")
    t.assert_equal([D::Highlight::STATUS, " "], [f.cell(4, 10).hl, f.cell(4, 10).char], "the separator stops above the bar")
    t.assert_equal("", f.row_text(5), "row 5 is the message row")
    t.assert_equal([0, 17], [f.cursor_row, f.cursor_col], "the cursor is in the right window, which stayed current")
    s.buffer.mark_unsaved
    f = draw(s, 6, 21)
    t.assert_equal(" NORMAL    a.txt ●", f.row_text(4), "the modified icon stays when the rest is dropped")

    # ASCII separators: under option.icons ascii the separator column is |
    # and the separator row -, both in WinSeparator, and + where they meet.
    s = state_for(["one", "two", "three"], "a.txt")
    s.options.icons = "ascii"
    draw(s, 12, 30)
    s.tab.layout.split(0, true, 0, 5)
    s.tab.layout.split(0, false, 0, 5)
    f = draw(s, 12, 30)
    t.assert_equal(["+", "-", "|"], separator_chars(f), "the cells in WinSeparator are the ascii separators |, -, and the + where they meet")

    # No byte above 127 in an ascii frame: two listed tabs, both splits, a
    # modified buffer, and a progress shown; the same frame in the
    # unicode set holds box drawing and shapes.
    LISTED.add(s.buffer)
    other = D::Buffer.new(lines: ["zz"], path: "b.txt", line_ending: "\n")
    LISTED.add(other)
    s.buffer.mark_unsaved
    SLOTS.set_progress("Indexing", "", 40, 10.0)
    SLOTS.advance(11.0, false)
    f = draw(s, 12, 80)
    t.assert_equal([true, true, true], [f.row_text(0).include?("a.txt"), f.text_rows.join("\n").include?("Indexing... "), ascii_frame?(f)], "an ascii frame with tabs, splits, a modified buffer, and progress holds no code point above 127")
    s.options.icons = "unicode"
    t.assert_equal(false, ascii_frame?(draw(s, 12, 80)), "the same frame in the unicode set holds code points above 127")
    SLOTS.clear_progress(12.0)
    SLOTS.advance(20.0, false)
    LISTED.remove(other)
    LISTED.remove(s.buffer)

    # A long line is clipped at the window's edge.
    s = state_for(["abcdefghijklmnopqrstuvwxyz"], "a.txt")
    s.options.number = false
    draw(s, 4, 11)
    s.tab.layout.split(0, true, 0, 1)
    f = draw(s, 4, 11)
    t.assert_equal(" abcd\u2502 abcd", f.row_text(0), "each window shows what fits before its edge")

    # Two tab pages: the tabs row takes the top row, with the tab-page
    # numbers at its right end; the list here has no file buffer.
    s = state_for(["one", "two", "three"], "a.txt")
    other = D::Buffer.new(lines: ["zz"], path: "b.txt", line_ending: "\n")
    s.tabs.add_tab(D::TabPage.new(window: D::Window.new(buffer: other)))
    s.tabs.tab_index = 0
    f = draw(s, 7, 30)
    t.assert_equal("                         1  2", f.row_text(0), "the tab-page numbers stand at the right end")
    t.assert_equal([D::Highlight::TAB_LINE_FILL, D::Highlight::TAB_LINE_NAME, D::Highlight::TAB_LINE], [f.cell(0, 0).hl, f.cell(0, 25).hl, f.cell(0, 28).hl], "fill, the current number in TabLineName, and the other in TabLine")
    t.assert_equal("   1  one", f.row_text(1), "the first text row is row 1")
    t.assert_equal(" NORMAL    a.txt", f.row_text(5)[0, 16], "the status bar is on row 5")
    t.assert_equal("", f.row_text(6), "the message row stays last")
    t.assert_equal([1, 6], [f.cursor_row, f.cursor_col], "the cursor is under the tabs row")
    s.tabs.tab_index = 1
    f = draw(s, 7, 30)
    t.assert_equal([D::Highlight::TAB_LINE, D::Highlight::TAB_LINE_NAME], [f.cell(0, 25).hl, f.cell(0, 28).hl], "the second number is the current one now")
    t.assert_equal("   1  zz", f.row_text(1), "the second tab page's window is drawn")
    s.tabs.remove_tab(1)
    f = draw(s, 7, 30)
    t.assert_equal("   1  one", f.row_text(0), "with one tab page and no files listed there is no tabs row")
    LISTED.add(s.buffer)
    LISTED.add(other)
    s.options.icons = "unicode"
    f = draw(s, 7, 30)
    t.assert_equal(" a.txt    b.txt", f.row_text(0), "two listed files show their tabs, the current one selected")
    t.assert_equal([D::Highlight::TAB_LINE_SELECTED, D::Highlight::TAB_LINE_SELECTED, D::Highlight::TAB_LINE], [f.cell(0, 0).hl, f.cell(0, 8).hl, f.cell(0, 13).hl], "the selected tab's cells are in the selected group, TabLineSel, and the tab has no icon")
    LISTED.remove(other)
    LISTED.remove(s.buffer)

    # Scenarios of buffer-tabs, each name on its own comment line:
    # "A second file shows the row"
    # "One file has no row" (under 1)
    # "One file has the row under 2"
    # "The open file's modified mark follows its name under 2"
    # "Never hides the row"
    # "Always shows the row with no file"
    # Each row is [label, [showtabline, files listed, modified], rows 0 and 1].
    t.cases([
      ["0 shows no row with one file", [0, 1, 0], "   1  one|"],
      ["0 shows no row with two files", [0, 2, 0], "   1  one|"],
      ["1 shows no row with one file", [1, 1, 0], "   1  one|"],
      ["1 shows the row with two files, the current tab first", [1, 2, 0], " a.txt    b.txt|   1  one"],
      ["2 shows the row with one file", [2, 1, 0], " a.txt|   1  one"],
      ["2 shows the row with two files", [2, 2, 0], " a.txt    b.txt|   1  one"],
      ["2 shows the modified mark after the name of the one file", [2, 1, 1], " a.txt ●|   1  one"],
      ["2 shows the row with no file listed", [2, 0, 0], "|   1  one"]
    ]) { |input| tabline_rows(input[0].to_i, input[1].to_i, input[2].to_i) }

    # Scenarios "One sign", "No signs", and "The sign column is one cell"
    # (screen-rendering): one cell before the numbers, there with or
    # without a sign, so the first sign shifts nothing.
    s = state_for(["one", "two", "three"], "a.txt")
    f = draw(s, 6, 20)
    t.assert_equal("   1  one", f.row_text(0), "No signs: the sign column is a blank cell and the text starts at col 6")
    s.buffer.place_sign("test", 0, 1, "X", D::Highlight::SIGN_COLUMN)
    f = draw(s, 6, 20)
    t.assert_equal(["   1  one", "X  2  two", "   3  three"], [f.row_text(0), f.row_text(1), f.row_text(2)], "One sign: the sign sits in its one cell and nothing moves")
    t.assert_equal([D::Highlight::SIGN_COLUMN, D::Highlight::SIGN_COLUMN, D::Highlight::LINE_NUMBER], [f.cell(1, 0).hl, f.cell(0, 0).hl, f.cell(0, 1).hl], "the sign column is one cell in SignColumn, the next cell is the number column's")
    t.assert_equal([0, 6], [f.cursor_row, f.cursor_col], "the cursor stays where the sign column left it")
    s.options.number = false
    f = draw(s, 6, 20)
    t.assert_equal([" one", "Xtwo"], [f.row_text(0), f.row_text(1)], "The sign column is one cell: the text starts in the cell after the sign")
    t.assert_equal([D::Highlight::SIGN_COLUMN, 0, 1], [f.cell(0, 0).hl, f.cursor_row, f.cursor_col], "The sign column is one cell: a blank SignColumn cell, the cursor at column 1")
    s.buffer.clear_signs("test")
    f = draw(s, 6, 20)
    t.assert_equal(" one", f.row_text(0), "clearing the signs keeps the column")

    # Scenarios "Diagnostic signs are red and yellow" and "Git signs are
    # green and cyan" (color-themes): each sign glyph is drawn in its
    # kind's group, which carat-dark and carat-light write in their red,
    # yellow, green, and cyan; the empty sign cells keep SignColumn.
    s = state_for(["e", "w", "a", "c", "n"], "a.txt")
    ["error", "warning", "git_added", "git_changed"].each_with_index do |icon, row|
      s.buffer.place_sign("test", 0, row, D::Icons.glyph(icon, "unicode"), D::Highlight.sign_group(icon))
    end
    f = draw(s, 7, 20)
    t.assert_equal(["✖  1  e", "▲  2  w", "▎  3  a", "╏  4  c"], [f.row_text(0), f.row_text(1), f.row_text(2), f.row_text(3)], "each sign's glyph in its column")
    t.assert_equal([D::Highlight::DIAGNOSTIC_ERROR, D::Highlight::DIAGNOSTIC_WARN, D::Highlight::ADDED, D::Highlight::CHANGED, D::Highlight::SIGN_COLUMN], [f.cell(0, 0).hl, f.cell(1, 0).hl, f.cell(2, 0).hl, f.cell(3, 0).hl, f.cell(4, 0).hl], "each sign in its kind's group, the blank cell in SignColumn")
    ["carat-dark", "carat-light"].each do |name|
      theme = D::Themes.find(name, "terminal", "")
      palette = D::Themes::PALETTES[D::Themes::NAMES.index(name).to_i]
      roles = [D::Themes::RED, D::Themes::YELLOW, D::Themes::GREEN, D::Themes::CYAN]
      expected = roles.map { |role| palette_rgb(palette, role) }
      t.assert_equal(expected, [theme.fg(f.cell(0, 0).hl), theme.fg(f.cell(1, 0).hl), theme.fg(f.cell(2, 0).hl), theme.fg(f.cell(3, 0).hl)], "Diagnostic signs are red and yellow, Git signs are green and cyan: #{name}")
    end
    s.buffer.place_sign("test", 0, 0, D::Icons.glyph("error", "unicode"), D::Highlight.sign_group("warning"))
    t.assert_equal(D::Highlight::DIAGNOSTIC_WARN, draw(s, 7, 20).cell(0, 0).hl, "a row whose glyph stays but whose group changes is repainted")

    # The bar shows the current window's buffer, a scratch title too, and
    # the plugins' segments.
    s = state_for(["one"], "a.txt")
    scratch = D::Buffer.new(lines: ["item"], path: nil, line_ending: "\n")
    scratch.owner = "test"
    scratch.title = "list"
    draw(s, 6, 40)
    side = D::Window.new(buffer: scratch)
    side.fixed_width = true
    id = s.tab.layout.split_edge(side, 12, true)
    f = draw(s, 6, 40)
    t.assert_equal(" NORMAL    a.txt ", f.row_text(4)[0, 17], "the bar shows the current file window")
    UI.segment("hello", "hello 1", 25)
    UI.segment("other", "x", 25)
    f = draw(s, 6, 46)
    t.assert_equal(" NORMAL    a.txt   hello 1   x       1:1", f.row_text(4), "the plugins' segments stand in order before the position")
    UI.segment("other", "x", 5)
    t.assert_equal(" NORMAL    a.txt" + (" " * 5) + "hello 1" + (" " * 7) + "1:1", draw(s, 6, 44).row_text(4), "a segment of priority 5 is dropped before the position")
    s.tab.focus(id)
    f = draw(s, 6, 40)
    t.assert_equal(" NORMAL    list ", f.row_text(4)[0, 16], "the bar follows the current window to the scratch title")
    t.assert_equal(["item", "   1  o"], [f.row_text(0)[0, 4], f.row_text(0)[13, 7]], "the side window has no line numbers while the file window keeps them")
    scratch.place_sign("test", 0, 0, "!", D::Highlight::SIGN_COLUMN)
    f = draw(s, 6, 40)
    t.assert_equal("!item", f.row_text(0)[0, 5], "its one-cell sign column still shows")

    # A winbar's split cell is drawn unless it is a sidebar's edge: a cell
    # of the sidebar layer keeps its group, a cell of the band layer, which
    # follows it in the ids, does not keep the split cell from being drawn.
    guard = D::Frame.new(rows: 2, cols: 8)
    guard.set_hl(1, 2, D::Highlight::KEYWORD + D::Highlight::BAND_LAYER)
    guard.set_hl(1, 3, D::Highlight::COMMENT + D::Highlight::SIDEBAR_LAYER)
    P.paint_split_cell(guard, 1, 2, 0x2502, true)
    P.paint_split_cell(guard, 1, 3, 0x2502, true)
    t.assert_equal([D::Highlight::WINDOW_SEPARATOR, D::Highlight::COMMENT + D::Highlight::SIDEBAR_LAYER], [guard.cell(1, 2).hl, guard.cell(1, 3).hl], "a band-layer id in the split cell does not keep it from being drawn, a sidebar-layer id does")

    # Scenario: A sidebar beside the editor draws no separator glyph. The
    # sidebar's cells are in its layer, the column after it a blank cell of
    # that layer, and no cell is in WinSeparator; two splits of the editor
    # keep the glyph in WinSeparator, and without a background change
    # (NO_COLOR, or 16 colors) the sidebar keeps the glyph too.
    side_layer = D::Highlight::SIDEBAR_LAYER
    t.assert_equal([[], " ", side_layer + D::Highlight::NORMAL, D::Highlight::LINE_NUMBER], [separator_chars(f), f.cell(0, 12).char, f.cell(0, 12).hl, f.cell(0, 14).hl], "A sidebar beside the editor draws no separator glyph: a blank cell of the sidebar's layer, the editor's own gutter after it")
    t.assert_equal([side_layer + D::Highlight::NORMAL, side_layer + D::Highlight::NORMAL, " ", D::Highlight::NORMAL], [f.cell(0, 5).hl, f.cell(3, 0).hl, f.cell(3, 0).char, f.cell(3, 13).hl], "the sidebar's text and blank rows are in its layer, the editor's rows past the end are not")
    # The cursor row of the current sidebar is a list's selected row, the
    # selection fill on the sidebar's layer, the rows under it the sidebar's.
    s.options.cursorline = true
    f = draw(s, 6, 40)
    t.assert_equal([side_layer + D::Highlight::POPUP_MENU_LABEL_SELECTED, side_layer + D::Highlight::NORMAL], [f.cell(0, 5).hl, f.cell(3, 0).hl], "the current sidebar's cursor row is a selected row on the sidebar's layer, never lifted twice, its other rows on the sidebar's")
    s.options.cursorline = false
    f = draw(s, 6, 40)
    # Scenario: The current file keeps a bright name (a plugin's marked
    # scratch row). The text of the row in the plain group takes the head's
    # bright group on the sidebar's layer, no bar and no fill, and the
    # cursor's own row wins over it; the next frame after the mark moves
    # repaints the two rows; Scenario: Under NO_COLOR the name keeps its group.
    scratch.marked_row = 0
    f = draw(s, 6, 40)
    t.assert_equal([side_layer + D::Highlight::SIGN_COLUMN, side_layer + D::Highlight::SIDEBAR_PROJECT, side_layer + D::Highlight::NORMAL, D::Highlight::LINE_NUMBER], [f.cell(0, 0).hl, f.cell(0, 2).hl, f.cell(0, 11).hl, f.cell(0, 14).hl], "the marked row keeps only a bright name: no bar, no fill, the blank cells and the sign as they were")
    s.options.cursorline = true
    f = draw(s, 6, 40)
    t.assert_equal([side_layer + D::Highlight::POPUP_MENU_LABEL_SELECTED, side_layer + D::Highlight::POPUP_MENU_LABEL_SELECTED], [f.cell(0, 0).hl, f.cell(0, 2).hl], "the cursor's selected row wins over the bright name")
    s.options.cursorline = false
    scratch.marked_row = -1
    f = draw(s, 6, 40)
    t.assert_equal([side_layer + D::Highlight::SIGN_COLUMN, side_layer + D::Highlight::NORMAL], [f.cell(0, 0).hl, f.cell(0, 5).hl], "clearing the mark repaints the row plain, its sign cell as it was")
    P.plain = true
    scratch.marked_row = 0
    f = draw(s, 6, 40)
    t.assert_equal([side_layer + D::Highlight::SIGN_COLUMN, side_layer + D::Highlight::SIDEBAR_PROJECT], [f.cell(0, 0).hl, f.cell(0, 2).hl], "Under NO_COLOR the name keeps its group")
    P.plain = false
    scratch.marked_row = -1
    s.tab.layout.split(0, true, 0, 5)
    f = draw(s, 6, 40)
    t.assert_equal([["\u2502"], " ", side_layer + D::Highlight::NORMAL], [separator_chars(f), f.cell(0, 12).char, f.cell(0, 12).hl], "two editor splits keep the glyph in WinSeparator, the sidebar's edge stays a blank cell")
    # Scenario: Without a background change the sidebar keeps its edge.
    P.plain = true
    f = draw(s, 6, 40)
    t.assert_equal([["\u2502"], "\u2502", D::Highlight::WINDOW_SEPARATOR], [separator_chars(f), f.cell(0, 12).char, f.cell(0, 12).hl], "NO_COLOR keeps the glyph at the sidebar's edge")
    P.plain = false
    P.basic_colors = true
    f = draw(s, 6, 40)
    t.assert_equal([["\u2502"], "\u2502", D::Highlight::WINDOW_SEPARATOR], [separator_chars(f), f.cell(0, 12).char, f.cell(0, 12).hl], "16 colors keep the glyph at the sidebar's edge")
    P.basic_colors = false
    f = draw(s, 6, 40)
    t.assert_equal(" ", f.cell(0, 12).char, "256 colors draw the blank cell again, the stale glyph gone")

    # Scenarios "The tab row beside a sidebar", "The sidebar's head reads the project and branch", and
    # "Rows past a sidebar's text are blank": a frame 80 columns wide with a 30-column sidebar and
    # two tabs, at 24 bits, at 16 colors, and under NO_COLOR, shows no separator glyph in the tab row, the
    # first tab at the editor's first column (31), the head over the sidebar, and no tilde in the sidebar.
    s = state_for(["one", "two"], "a.txt")
    s.options.icons = "unicode"
    other = D::Buffer.new(lines: ["zz"], path: "b.txt", line_ending: "\n")
    LISTED.add(s.buffer)
    LISTED.add(other)
    LISTED.base = "/work/carat"
    SLOTS.branch = "main"
    tree = D::Buffer.new(lines: ["item"], path: nil, line_ending: "\n")
    tree.owner = "test"
    tree.title = "list"
    sidebar = D::Window.new(buffer: tree)
    sidebar.fixed_width = true
    draw(s, 8, 80)
    s.tab.layout.split_edge(sidebar, 30, true)
    s.tab.slot(:left).attach(sidebar, "list", 30)
    [["24 bits", false, false], ["16 colors", false, true], ["NO_COLOR", true, false]].each do |mode|
      P.plain = mode[1]
      P.basic_colors = mode[2]
      f = draw(s, 8, 80)
      label = mode[0]
      bare = mode[1] || mode[2]
      t.assert_equal([false, " carat · main", " a.txt    b.txt", D::Highlight::TAB_LINE_SELECTED, bare ? D::Highlight::NORMAL : D::Highlight::TAB_LINE_FILL, bare ? D::Highlight::NORMAL : D::Highlight::TAB_LINE], [f.row_text(0).include?("\u2502"), f.row_text(0)[0, 13], f.row_text(0)[31, 16], f.cell(0, 31).hl, f.cell(0, 79).hl, f.cell(0, 43).hl], "the tab row has no separator glyph, the head over the sidebar, the first tab at the editor's first column, no fill and Normal names under 16 colors and NO_COLOR: #{label}")
      t.assert_equal([" ", D::Highlight::SIDEBAR_LAYER + D::Highlight::NORMAL, D::Highlight::SIDEBAR_LAYER + D::Highlight::SIDEBAR_DOT, D::Highlight::SIDEBAR_LAYER + D::Highlight::SIDEBAR_BRANCH], [f.cell(0, 30).char, f.cell(0, 0).hl, f.cell(0, 7).hl, f.cell(0, 9).hl], "the head's cells are in the sidebar's layer, the project, the dot, and the branch in their own groups: #{label}")
      sidebar_tildes = 0
      r = 1
      while r <= 5
        c = 0
        while c < 30
          sidebar_tildes += 1 if f.cell(r, c).char == "~"
          c += 1
        end
        r += 1
      end
      t.assert_equal([0, "item", " "], [sidebar_tildes, f.row_text(1)[0, 4], f.cell(4, 31).char], "no tilde stands in the sidebar's rows or the editor's own rows past the end: #{label}")
    end
    P.plain = false
    P.basic_colors = false
    LISTED.remove(other)
    LISTED.remove(s.buffer)
    LISTED.base = ""
    SLOTS.branch = ""

    # A plugin's prompt takes the place of the colon, with the cursor after
    # the text.
    # Scenario: Prompt in place of the colon.
    # Scenario: The command line's prompt is dim.
    s = state_for(["one"], "a.txt")
    s.mode = D::Mode::CMDLINE
    UI.open_prompt("test", "", "Rename to: ")
    s.cmdline = "a.rb"
    f = draw(s, 6, 40)
    t.assert_equal([" Rename to: a.rb", 5, 16], [f.row_text(5), f.cursor_row, f.cursor_col], "the prompt row and the cursor after it")
    t.assert_equal([D::Highlight::MESSAGE_DIM, D::Highlight::MESSAGE_DIM, D::Highlight::NORMAL, D::Highlight::NORMAL], [f.cell(5, 1).hl, f.cell(5, 11).hl, f.cell(5, 12).hl, f.cell(5, 15).hl], "a plugin's prompt is dim and its text is Normal")
    # Scenario: The bar counts wide characters and the prompt.
    s.cmdline = "日a"
    s.cmdline_position = 1
    f = draw(s, 6, 40)
    t.assert_equal([14, :bar], [f.cursor_col, f.cursor_shape], "The bar counts wide characters and the prompt: after a wide character")
    s.cmdline = "é日"
    s.cmdline_position = 1
    f = draw(s, 6, 40)
    t.assert_equal(13, f.cursor_col, "The bar counts wide characters and the prompt: after a one-cell character")
    s.cmdline_position = 0
    f = draw(s, 6, 40)
    t.assert_equal(12, f.cursor_col, "The bar counts wide characters and the prompt: at the start, after the prompt")
    s.replace_cmdline("a.rb")
    UI.close_prompt
    f = draw(s, 6, 40)
    t.assert_equal([" :a.rb", 6], [f.row_text(5), f.cursor_col], "an ex command line keeps its colon")

    # Scenario: Visual block indicator (the blockwise mode line below).
    f = visual_frame(["abc"], D::Mode::VISUAL, [0, 0], [0, 1])
    t.assert_equal([VIS, NOR, NOR, NOR], highlights(f, 0, 4), "charwise: the anchor's cell is selected, the cursor's cell keeps its highlight")
    t.assert_equal("", f.row_text(5), "the charwise mode line is blank, the pill says the mode")
    f = visual_frame(["ab", "cd"], D::Mode::VISUAL, [0, 1], [1, 0])
    t.assert_equal([NOR, VIS, VIS], highlights(f, 0, 3), "charwise across lines selects the first row's line end")
    t.assert_equal([NOR, NOR, NOR], highlights(f, 1, 3), "and stops at the cursor on the last row")
    f = visual_frame(["ab", "cd"], D::Mode::VISUAL, [1, 1], [0, 1])
    t.assert_equal([NOR, NOR, VIS], highlights(f, 0, 3), "with the cursor first, its row is selected after it")
    t.assert_equal([VIS, VIS, NOR], highlights(f, 1, 3), "and the anchor's row up to the anchor")
    f = visual_frame(["ab", "cd"], D::Mode::VISUAL_LINE, [0, 0], [0, 0])
    t.assert_equal([NOR, VIS, VIS], highlights(f, 0, 3), "linewise selects the whole row and its line end")
    t.assert_equal([NOR, NOR, NOR], highlights(f, 1, 3), "but not the next row")
    t.assert_equal("", f.row_text(5), "the linewise mode line is blank")
    f = visual_frame(["", "x"], D::Mode::VISUAL_LINE, [1, 0], [0, 0])
    t.assert_equal([NOR, VIS], [f.cell(0, 6).hl, f.cell(1, 7).hl], "an empty line shows its selected line end, under the cursor here")
    f = visual_frame(["abcd", "a\tb", "abcd"], D::Mode::VISUAL_BLOCK, [0, 1], [2, 2])
    t.assert_equal([NOR, VIS, VIS, NOR], highlights(f, 0, 4), "blockwise: the block's columns on the first row")
    t.assert_equal([NOR, VIS, VIS, NOR, NOR], highlights(f, 1, 5), "a tab is selected only in the block's columns")
    t.assert_equal([NOR, VIS, NOR, NOR], highlights(f, 2, 4), "the cursor's cell keeps its highlight")
    t.assert_equal("", f.row_text(5), "the blockwise mode line is blank")
    # Scenario: The visual modes echo nothing. No cell of the message row
    # is in ModeMsg in any of the three modes.
    t.assert_equal([D::Highlight::NORMAL, D::Highlight::NORMAL], [f.cell(5, 1).hl, f.cell(5, 8).hl], "the blockwise mode draws no indicator")
    f = visual_frame(["abc"], D::Mode::VISUAL, [0, 0], [0, 1])
    t.assert_equal([D::Highlight::NORMAL, D::Highlight::NORMAL], [f.cell(5, 1).hl, f.cell(5, 8).hl], "the charwise mode draws no indicator")
    f = visual_frame(["ab", "cd"], D::Mode::VISUAL_LINE, [0, 0], [0, 0])
    t.assert_equal([D::Highlight::NORMAL, D::Highlight::NORMAL], [f.cell(5, 1).hl, f.cell(5, 8).hl], "the linewise mode draws no indicator")
    f = visual_frame(["a中b", "abcd"], D::Mode::VISUAL_BLOCK, [0, 1], [1, 1])
    t.assert_equal([NOR, VIS, VIS, NOR], highlights(f, 0, 4), "a wide character fills the block's two columns")
    t.assert_equal([NOR, NOR, VIS, NOR], highlights(f, 1, 4), "the same columns on the next row")
    s = state_for(["abc", "a"], "a.txt")
    s.mode = D::Mode::VISUAL_BLOCK
    s.window.anchor = D::Position.new(row: 0, col: 1)
    s.cursor.move_to(1, 1)
    s.cursor.want_col = -1
    f = draw(s, 6, 20)
    t.assert_equal([NOR, VIS, VIS, VIS], highlights(f, 0, 4), "after $ the block reaches every row's end")
    t.assert_equal([NOR, NOR, NOR], highlights(f, 1, 3), "a shorter row ends at its line end, under the cursor here")
    s = state_for(["abcd", "a", "abcd"], "a.txt")
    s.mode = D::Mode::VISUAL_BLOCK
    s.window.anchor = D::Position.new(row: 0, col: 2)
    s.cursor.move_to(2, 3)
    f = draw(s, 6, 20)
    t.assert_equal([NOR, NOR], highlights(f, 1, 2), "a row ending before the block draws nothing")
    s.mode = D::Mode::NORMAL
    f = draw(s, 6, 20)
    t.assert_equal([NOR, NOR, NOR, NOR], highlights(f, 0, 4), "normal mode draws no selection")

    # Two windows on one buffer: only the current one draws its selection.
    s = state_for(["one", "two", "three"], "a.txt")
    draw(s, 9, 14)
    s.tab.layout.split(0, false, 0, 5)
    s.mode = D::Mode::VISUAL_LINE
    s.window.anchor = D::Position.new(row: 0, col: 0)
    s.cursor.move_to(1, 0)
    f = draw(s, 9, 14)
    t.assert_equal([VIS, VIS, VIS], highlights(f, 4, 3), "the current window, at the bottom, draws its selection")
    t.assert_equal([NOR, NOR, NOR], highlights(f, 0, 3), "the other window on the same buffer draws none")
    t.assert_equal([NOR, NOR, NOR], highlights(f, 1, 3), "on any row")

    # Search matches: the Search group on every non-empty match while
    # hlsearch is on and the matches are shown, IncSearch on the preview.
    sea = D::Highlight::SEARCH
    s = state_for(["a ba", "xyz"], "a.txt")
    f = draw(s, 6, 20)
    t.assert_equal([NOR, NOR, NOR, NOR], highlights(f, 0, 4), "nothing is highlighted before a search")
    LAST.remember(D::VimPattern.compile("a", false, false), true)
    f = draw(s, 6, 20)
    cur = D::Highlight::CURRENT_SEARCH
    t.assert_equal([cur, NOR, NOR, sea], highlights(f, 0, 4), "every match is in the Search group, the one under the cursor in CurSearch")
    t.assert_equal(true, f.dirty[0] == 1, "the row is repainted when the highlight appears")
    # Scenario: The current match is bold. The match holding the cursor is
    # in CurSearch, the others in Search; moving the cursor onto another
    # match repaints the row. CurSearch's bold is pinned by "The search
    # colors" rows in test/domain_theme.rb.
    s.cursor.move_to(0, 3)
    f = draw(s, 6, 20)
    t.assert_equal([sea, NOR, NOR, cur], highlights(f, 0, 4), "The current match is bold: the cursor on the second match moves CurSearch there")
    t.assert_equal(true, f.dirty[0] == 1, "the row is repainted when the current match moves")
    s.cursor.move_to(1, 0)
    f = draw(s, 6, 20)
    t.assert_equal([sea, NOR, NOR, sea], highlights(f, 0, 4), "with the cursor off every match, all are in Search")
    # Scenario: The current match is bold, in every window: two windows
    # on the buffer each draw CurSearch on the match under their own
    # cursor, the current one at the top, the other below it.
    two = state_for(["a ba", "xyz"], "a.txt")
    draw(two, 9, 20)
    top = two.tab.layout.split(0, false, 0, 5)
    two.window.cursor.move_to(0, 3)
    two.tab.focus(top)
    two.window.cursor.move_to(0, 0)
    f = draw(two, 9, 20)
    t.assert_equal([cur, NOR, NOR, sea], highlights(f, 0, 4), "The current match is bold: the current window draws CurSearch on its cursor's match")
    t.assert_equal([sea, NOR, NOR, cur], highlights(f, 4, 4), "The current match is bold: the other window on the buffer draws CurSearch on the match under its own cursor")
    s.cursor.move_to(0, 0)
    LAST.hide
    f = draw(s, 6, 20)
    t.assert_equal([NOR, NOR, NOR, NOR], highlights(f, 0, 4), "a hidden highlight is not drawn")
    LAST.show
    s.options.hlsearch = false
    f = draw(s, 6, 20)
    t.assert_equal([NOR, NOR, NOR, NOR], highlights(f, 0, 4), "nohlsearch draws nothing")
    s.options.hlsearch = true
    LAST.remember(D::VimPattern.compile("x*", false, false), true)
    f = draw(s, 6, 20)
    t.assert_equal([sea, NOR, NOR], highlights(f, 1, 3), "an empty match is not drawn, a longer one is")
    LAST.preview_at(D::VimPattern.compile("y", false, false), 1, 1, 2)
    f = draw(s, 6, 20)
    t.assert_equal([NOR, D::Highlight::INC_SEARCH, NOR], highlights(f, 1, 3), "the previewed match is in the IncSearch group")
    LAST.end_preview
    # A row painted after the frame's highlighting budget stopped misses
    # its matches, so the next frame paints it again; a row painted
    # before the stop stays as it is.
    LAST.hide
    long_lines = []
    30.times { long_lines << ("b" * 600) }
    s = state_for(long_lines, "a.txt")
    heavy = D::VimPattern.compile("a\\{1,1990\\}", false, false)
    t.assert_equal(true, heavy.size > 1900, "the pattern is large enough to stop the budget within the window")
    LAST.remember(heavy, true)
    draw(s, 33, 20)
    f = draw(s, 33, 20)
    t.assert_equal([0, 1], [f.dirty[0], f.dirty[28]], "a row painted after the budget stopped is painted again, one before it is not")
    LAST.hide
    PROMPT.open(false, D::Mode::NORMAL, 0, 0, 0, 0)
    s.mode = D::Mode::CMDLINE
    s.cmdline = "ab"
    f = draw(s, 6, 20)
    t.assert_equal(" ?ab", f.row_text(5), "a backward search prompt shows a question mark")
    PROMPT.close

    # The cursor line: the cursor's row of the current window, from the
    # window's left edge to its right edge, follows the cursor, the
    # focus, and the option.
    t.table([
      ["The cursor line of the current window: the cursor's row of the current window is lit", "on", [0, 1, 0, 0]],
      ["the blanks after the text are lit to the window's edge", "the blanks after the text", [0, 1, 0, 0]],
      ["the gutter is lifted from column 0, the cursor line filled from the window's left edge", "the gutter", [0, 1, 0, 0]],
      ["with the option off no row is lit", "off", [0, 0, 0, 0]],
      ["The highlight follows the cursor: the lit row follows j", "j", [0, 1, 0, 0]],
      ["turning the option off repaints the row", "turned off", [0, 0, 0, 0]],
      ["only the current window, at the bottom, is lit", "stacked", [0, 0, 0, 0, 1, 0, 0, 0]],
      ["focus moves the lit row to the top window", "stacked, top focused", [1, 0, 0, 0, 0, 0, 0, 0]],
      ["side by side, only the right window's row is lit, to its edge", "side by side", [0, 0, 1, 1]]
    ]) { |name| cursor_line(name.to_s) }
    s = state_for(["one", "two", "three"], "a.txt")
    s.options.cursorline = true
    s.cursor.move_to(1, 0)
    f = draw(s, 6, 14)
    t.assert_equal([D::Highlight::LINE_NUMBER, D::Highlight::CURSOR_LINE_NUMBER + LIT, D::Highlight::LINE_NUMBER], [f.cell(0, 2).hl, f.cell(1, 2).hl, f.cell(2, 2).hl], "The number on the cursor line: the cursor line's number is in CursorLineNr on the layer")
    t.assert_equal([D::Highlight::SIGN_COLUMN + LIT, D::Highlight::CURSOR_LINE_NUMBER + LIT, D::Highlight::CURSOR_LINE_NUMBER + LIT, D::Highlight::LINE_NUMBER], [f.cell(1, 0).hl, f.cell(1, 3).hl, f.cell(1, 5).hl, f.cell(0, 3).hl], "The gutter on the cursor line: the cursor line covers the sign column, the number, and the two gap cells from column 0")
    t.assert_equal([NOR + LIT, NOR + LIT, D::Highlight::STATUS_MODE_NORMAL], [f.cell(1, 6).hl, f.cell(1, 13).hl, f.cell(4, 4).hl], "the text takes its group on the layer, the status bar keeps its own")
    s.buffer.place_sign("test", 0, 1, "X", D::Highlight::DIAGNOSTIC_ERROR)
    f = draw(s, 6, 14)
    t.assert_equal(D::Highlight::DIAGNOSTIC_ERROR + LIT, f.cell(1, 0).hl, "the sign column on the cursor line is lifted: a sign cell is its group on the layer")
    # Toggling relativenumber on one presenter repaints the one row whose
    # absolute and relative numbers are equal (cursor on row 9, row 4).
    lines = []
    n = 0
    while n < 12
      lines << "x"
      n += 1
    end
    s = state_for(lines, "a.txt")
    s.cursor.move_to(9, 0)
    s.options.relativenumber = true
    f = draw(s, 14, 14)
    t.assert_equal(D::Highlight::LINE_NUMBER_FIFTH, f.cell(4, 2).hl, "relativenumber: row 4 shows 5 in LineNrFifth")
    f = draw(s, 14, 14)
    t.assert_equal(D::Highlight::LINE_NUMBER_FIFTH, f.cell(4, 2).hl, "relativenumber: the second frame shows 5 in LineNrFifth")
    s.options.relativenumber = false
    f = draw(s, 14, 14)
    t.assert_equal(D::Highlight::LINE_NUMBER, f.cell(4, 2).hl, "turning relativenumber off repaints a frame that held LineNrFifth in LineNr")
    s = state_for(["abc", "def"], "a.txt")
    s.options.cursorline = true
    s.mode = D::Mode::VISUAL
    s.window.anchor = D::Position.new(row: 0, col: 0)
    s.cursor.move_to(0, 2)
    f = draw(s, 6, 20)
    t.assert_equal([VIS, VIS, NOR, NOR], highlights(f, 0, 4), "a selection draws no cursor line: the Visual group on no layer, the cursor cell plain")

    # Scenario: Both brackets of a pair are drawn (the cursor on either,
    # each kind, across rows, nested).
    # Scenario: An unmatched or off-screen pair is not drawn.
    # Scenario: Only the grammar's modes draw it (insert mode draws none).
    # Scenario: A window with a closed fold draws no pair (the fold row).
    # Scenario: The row repaints when the cursor moves (the two checks
    # after the table).
    t.table([
      ["the cursor on the opening parenthesis", "the cursor on the opening parenthesis", ["0:2", "0:4"]],
      ["the cursor on the closing parenthesis", "the cursor on the closing parenthesis", ["0:2", "0:4"]],
      ["square brackets", "square brackets", ["0:0", "0:2"]],
      ["braces across rows, cursor on the closer", "braces across rows, cursor on the closer", ["0:0", "2:0"]],
      ["braces across rows, cursor on the opener", "braces across rows, cursor on the opener", ["0:0", "2:0"]],
      ["nested pairs of its kind are counted", "nested pairs of its kind are counted", ["0:1", "0:3"]],
      ["the cursor on text draws no pair", "the cursor on text draws no pair", []],
      ["an unmatched bracket draws none", "an unmatched bracket draws none", []],
      ["a partner below the window draws none", "a partner below the window draws none", []],
      ["a partner above the window draws none", "a partner above the window draws none", []],
      ["a pair on later rows is drawn", "a pair on later rows is drawn", ["1:0", "3:0"]],
      ["insert mode draws none", "insert mode draws none", []],
      ["a window with a closed fold elsewhere draws none", "a window with a closed fold elsewhere draws none", []],
      ["a partner past the search budget draws none", "a partner past the search budget draws none", []],
      ["visual mode keeps the Visual selection over the pair", "visual mode keeps the Visual selection over the pair", ["0:4"]]
    ]) { |name| pair_case(name.to_s) }
    s = state_for(["a (b) c", "xyz"], "a.txt")
    s.cursor.move_to(0, 0)
    draw(s, 6, 20)
    s.cursor.move_to(0, 2)
    f = draw(s, 6, 20)
    t.assert_equal(true, f.dirty[0] == 1 && f.cell(0, 8).hl == D::Highlight::MATCH_PAREN, "The row repaints when the cursor moves onto a bracket")
    s.cursor.move_to(0, 0)
    f = draw(s, 6, 20)
    t.assert_equal(true, f.dirty[0] == 1 && f.cell(0, 6).hl == NOR, "The row repaints when the cursor moves off a bracket")

    # The cursor shape per mode.
    t.table([
      ["a block in normal mode", "normal", :block],
      ["a bar in insert mode", "insert", :bar],
      ["an underline in replace mode", "replace", :underline],
      ["a block in visual mode", "visual", :block],
      ["a block in visual line mode", "visual_line", :block],
      ["a block in visual block mode", "visual_block", :block],
      ["a block while an operator waits", "operator_pending", :block],
      ["Shape per mode: a bar on the command line, which every query prompt shares", "cmdline", :bar]
    ]) { |mode| shape_in(mode.to_s) }

    # markdown-reading, scenario "The sample page at 80 columns": the
    # whole page against the council's mockup, cell for cell.
    page = sample_page
    t.assert_equal(MOCKUP.join("\n"), top_rows(page, MOCKUP.length).join("\n"), "the sample page in an 80 by 46 window matches the mockup from the winbar row to the code block's last fill row")
    t.assert_equal(MOCKUP_STATUS, page.screen[45], "its status bar row is the pill, reading, and Top")
    t.assert_equal([[0, 4], 2, 4], [page.cursor, page.frame.cursor_row, page.frame.cursor_col], "the cursor is on the title's first letter, below the winbar and its blank row")
    frame = page.frame
    t.assert_equal([D::Highlight::MARKUP_HEADING, D::Highlight::MARKUP_MARK, D::Highlight::MARKUP_MINOR], [frame.cell(0, 1).hl, frame.cell(0, 11).hl, frame.cell(0, 13).hl], "the winbar's name is fg, its separator faint, and its section dim")
    t.assert_equal([D::Highlight::MARKUP_TITLE + D::Highlight::CURSOR_LINE_LAYER, D::Highlight::MARKUP_RAISE, D::Highlight::MARKUP_RAISE, D::Highlight::NORMAL], [frame.cell(2, 5).hl, frame.cell(MOCKUP.index("    def line(n)").to_i, 2).hl, frame.cell(MOCKUP.index("    def line(n)").to_i, 77).hl, frame.cell(MOCKUP.index("    def line(n)").to_i, 78).hl], "the title is in the title tone on the cursor line and the code band spans columns 2 to 77")
    t.assert_equal([D::Highlight::STATUS_MODE_NORMAL, D::Highlight::STATUS_DIM, D::Highlight::STATUS_DIM], [frame.cell(45, 1).hl, frame.cell(45, 12).hl, frame.cell(45, 77).hl], "the status bar's pill is in its mode's group, reading and Top in StatusLineDim")
    t.assert_equal(true, names_once?(page), "the file name is shown once and [reading] never")

    # breadcrumbs, scenario "Never hides the reading winbar".
    quiet = never_page
    t.assert_equal(["    Buffer guide", "", "    carat keeps each open file in a buffer. This page shows how buffers,"], top_rows(quiet, 3), "with breadcrumbs never a reading view shows no winbar and no blank row")

    t.finish
  end
end

AdaptersFramePresenterTest.main if __FILE__ == $0
