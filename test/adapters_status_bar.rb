require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module AdaptersStatusBarTest
  D = Carat::Domain
  H = D::Highlight
  UI = D::PluginUi.new
  SLOTS = D::StatusSlots.new
  BAR = Carat::Adapters::StatusBar.new(plugin_ui: UI, slots: SLOTS)

  # A state over one ten-row window of the lines, with the unicode icons;
  # the slots and the plugins' segments start empty.
  #: (String, Integer) -> Carat::Domain::EditorState
  def self.state_for(path, count)
    lines = []
    count.to_i.times { |i| lines << "line #{i + 1}" }
    buffer = D::Buffer.new(lines: lines, path: path, line_ending: "\n")
    options = D::Options.new
    options.icons = "unicode"
    s = D::EditorState.new(message_history: D::MessageHistory.new, tabs: D::TabList.new(window: D::Window.new(buffer: buffer)), options: options)
    s.window.height = 10
    SLOTS.branch = ""
    SLOTS.errors = 0
    SLOTS.warnings = 0
    SLOTS.infos = 0
    SLOTS.hints = 0
    SLOTS.set_lsp("", :none, 0)
    settle
    BAR.plain = false
    UI.segments.clear
    UI.owners.clear
    UI.priorities.clear
    s
  end

  # The bar of a state painted on a frame of one row, cols wide.
  #: (untyped, untyped) -> Carat::Domain::Frame # a table value is mixed
  def self.paint(state, cols)
    frame = D::Frame.new(rows: 1, cols: cols.to_i)
    BAR.paint(frame, 0, cols.to_i, state)
    frame
  end

  # The row a bar of width cols shows with left at the left and right at
  # the right end, its trailing blanks removed as row_text removes them.
  #: (String, String, Integer) -> String
  def self.pad(left, right, cols)
    (left.to_s + " " * (cols.to_i - left.to_s.length - right.to_s.length) + right.to_s).rstrip
  end

  # The position's segment as the bar draws it: its gap and lead, the
  # padding of its field of 7 cells, and its text.
  #: (String) -> String
  def self.tail(position)
    "  " + " " * (7 - position.to_s.length) + position.to_s
  end

  # The row a bar of width cols shows with left at the left and mid, the
  # position's text, and the percent at the right: the position ends on col
  # cols - 7, and the percent on col cols - 2 when there is one; its trailing
  # blanks removed as row_text removes them.
  #: (String, untyped, String, String, Integer) -> String # a table value is mixed
  def self.bar(left, mid, position, percent, cols)
    return pad(left, mid.to_s + tail(position), cols.to_i - 6) if percent.to_s.empty?
    pad(left, mid.to_s + tail(position) + "  " + " " * (3 - percent.to_s.length) + percent.to_s, cols.to_i - 1)
  end

  # The lsp state of its name.
  # Ends any progress and the hold after it, far from the times the
  # scenarios use.
  #: () -> bool
  def self.settle
    SLOTS.clear_progress(1000.0)
    SLOTS.advance(2000.0, false)
  end

  # The first time a progress reported at 10 is shown, and a time within
  # its first frame.
  SHOWN = 10.0 + D::StatusSlots::SHOW_DELAY + 0.1

  # The row of a plain scenario 60 wide after progress titled title with
  # each report's percent (-1 for none) at 10, drawn at seconds, reduced
  # motion, plain, and the icon set as given.
  #: (untyped, untyped, untyped, untyped, untyped, untyped) -> String # a table value is mixed
  def self.progress(title, percents, seconds, reduced, plain, icons)
    s = scenario("plain")
    s.options.reducedmotion = reduced == true
    s.options.icons = icons.to_s
    BAR.plain = plain == true
    list = percents.to_a
    i = 0
    while i < list.length
      SLOTS.set_progress(i == 0 ? title.to_s : "", "", Carat::Json.element(list, i).to_i, 10.0)
      i += 1
    end
    SLOTS.advance(seconds.to_f, reduced == true)
    paint(s, 60).row_text(0)
  end

  # The spinner cell of a progress drawn at each of count times from
  # first, a quarter of a second apart, joined: the character after the
  # label's ellipsis and a space.
  #: (Float, Integer, bool, bool, String) -> String
  def self.spinner(first, count, reduced, plain, icons)
    out = +""
    k = 0
    while k < count
      row = progress("Indexing", [-1], first + 0.25 * k, reduced, plain, icons)
      at = row.index("Indexing").to_i + (icons == "ascii" || plain ? 12 : 10)
      out << row[at, 1].to_s
      k += 1
    end
    out
  end

  # A time in seconds as whole milliseconds.
  #: (Float) -> Integer
  def self.millis(seconds)
    (seconds * 1000.0).round
  end

  # Whether the segment shows after progress reported at 10 and cleared at
  # ended (or never), drawn at seconds.
  #: (Float, Float) -> bool
  def self.shown_at(ended, seconds)
    s = scenario("plain")
    SLOTS.set_progress("Indexing", "", -1, 10.0)
    SLOTS.advance(ended - 0.01, false) if ended > 0.0
    SLOTS.clear_progress(ended) if ended > 0.0
    SLOTS.advance(seconds, false)
    paint(s, 60).row_text(0).include?("Indexing")
  end

  #: (untyped) -> Symbol # a table value is mixed
  def self.lsp_state_of(name)
    case name.to_s
    when "starting" then :starting
    when "ready" then :ready
    when "indexing" then :indexing
    when "stopped" then :stopped
    when "crashed" then :crashed
    when "untrusted" then :untrusted
    else :none
    end
  end

  # The state of a reading view of docs/sample.md holding count rows, its
  # window scrolled to top.
  #: (Integer, Integer) -> Carat::Domain::EditorState
  def self.reading_state(count, top)
    s = state_for(nil, count)
    s.buffer.owner = D::Buffer::READING_OWNER
    s.buffer.title = D::Buffer::READING_TITLE + "docs/sample.md"
    s.window.top = top
    s
  end

  # The highlight of count cells of a one-row frame from column from.
  #: (Carat::Domain::Frame, Integer, Integer) -> Array[Integer]
  def self.groups(frame, from, count)
    out = [0]
    out.clear
    c = from
    while c < from + count
      out << frame.cell(0, c).hl
      c += 1
    end
    out
  end

  # The state of a named case.
  #: (untyped) -> Carat::Domain::EditorState # a table value is mixed
  def self.scenario(name)
    case name.to_s
    when "modified"
      s = state_for("a.txt", 3)
      s.buffer.mark_unsaved
      s
    when "unnamed"
      state_for(nil, 1)
    when "scratch"
      s = state_for(nil, 1)
      s.buffer.owner = "tree"
      s.buffer.title = "list"
      s
    when "ruby"
      state_for("a.rb", 3)
    when "branch"
      s = state_for("a.txt", 3)
      SLOTS.branch = "main"
      s
    when "two counts"
      s = state_for("a.txt", 3)
      SLOTS.errors = 2
      SLOTS.hints = 1
      s
    when "four counts"
      s = state_for("a.txt", 3)
      SLOTS.errors = 1
      SLOTS.warnings = 2
      SLOTS.infos = 3
      SLOTS.hints = 4
      s
    when "lsp"
      s = state_for("a.txt", 3)
      SLOTS.set_lsp("ruby-lsp", :ready, 0)
      s
    when "folder"
      state_for("src/lib/a.rb", 3)
    when "plugin and lsp"
      s = state_for("a.txt", 3)
      UI.segment("probe", "x", 10)
      SLOTS.set_lsp("ruby-lsp", :ready, 0)
      s
    when "cursor at the top"
      s = state_for("a.txt", 100)
      s.cursor.move_to(4, 2)
      s
    when "cursor in the middle"
      s = state_for("a.txt", 100)
      s.window.top = 45
      s.cursor.move_to(50, 0)
      s
    when "cursor at the bottom"
      s = state_for("a.txt", 100)
      s.window.top = 90
      s.cursor.move_to(99, 0)
      s
    else
      state_for("a.txt", 3)
    end
  end

  # A diagnostic of a severity on row 0.
  #: (Integer) -> Carat::Domain::Diagnostic
  def self.diag(severity)
    D::Diagnostic.new(row: 0, col: 0, severity: severity.to_i, message: "m")
  end

  # A published list of the diagnostics of the severities.
  #: (Array[Integer]) -> Carat::Domain::DiagnosticList
  def self.listed(severities)
    list = D::DiagnosticList.new
    severities.each { |severity| list.add(diag(severity)) }
    list
  end

  # One letter per cell of the bar row, by group: P the normal pill, S
  # StatusLine, d StatusLineDim, e the error count, and ? any other.
  #: (Carat::Domain::Frame, Integer) -> String
  def self.group_letters(frame, cols)
    letters = ""
    cols.to_i.times do |x|
      hl = frame.cell(0, x).hl
      letters += hl == H::STATUS_MODE_NORMAL ? "P" : (hl == H::STATUS ? "S" : (hl == H::STATUS_DIM ? "d" : (hl == H::STATUS_DIAGNOSTIC_ERROR ? "e" : "?")))
    end
    letters
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_status_bar")

    # One row per segment, 60 columns wide, the unicode icons.
    t.table([
      ["the mode and the file", "plain", bar(" NORMAL    a.txt ", "", "1:1", "", 60)],
      ["the modified icon after the file", "modified", bar(" NORMAL    a.txt ● ", "", "1:1", "", 60)],
      ["an unnamed buffer", "unnamed", bar(" NORMAL    " + D::Messages::NO_NAME + " ", "", "1:1", "", 60)],
      ["a scratch title", "scratch", pad(" NORMAL    list ", "", 60)],
      ["the file type", "ruby", bar(" NORMAL    a.rb ", "  ruby ", "1:1", "", 60)],
      ["the git branch", "branch", bar(" NORMAL    a.txt ", "  ± main ", "1:1", "", 60)],
      ["the counts above zero", "two counts", bar(" NORMAL    a.txt   ✖ 2  ◇ 1 ", "", "1:1", "", 60)],
      ["every count in order", "four counts", bar(" NORMAL    a.txt   ✖ 1  ▲ 2  ◆ 3  ◇ 4 ", "", "1:1", "", 60)],
      ["the lsp slot", "lsp", bar(" NORMAL    a.txt ", "  ruby-lsp ", "1:1", "", 60)],
      ["the lsp slot after the plugins' segments", "plugin and lsp", bar(" NORMAL    a.txt ", "  x " + "  ruby-lsp ", "1:1", "", 60)],
      ["the folder before the file name", "folder", bar(" NORMAL    src/lib/a.rb ", "  ruby ", "1:1", "", 60)],
      ["the position and Top", "cursor at the top", bar(" NORMAL    a.txt ", "", "5:3", "", 60)],
      ["a percentage", "cursor in the middle", bar(" NORMAL    a.txt ", "", "51:1", "50%", 60)],
      ["Bot", "cursor at the bottom", bar(" NORMAL    a.txt ", "", "100:1", "", 60)]
    ]) { |name| paint(scenario(name), 60).row_text(0) }

    # Scenario: A plain buffer in normal mode, 40 columns wide.
    t.assert_equal(bar(" NORMAL    a.txt", "", "1:1", "", 40), paint(scenario("plain"), 40).row_text(0), "a plain buffer in normal mode: the file at the left, the position at the right end")
    # Scenario: A modified Ruby buffer in insert mode.
    s = state_for("a.rb", 3)
    s.buffer.mark_unsaved
    s.mode = D::Mode::INSERT
    s.cursor.move_to(2, 4)
    t.assert_equal([true, bar(" INSERT    a.rb ● ", "  ruby ", "3:5", "", 60)], [s.buffer.modified?, paint(s, 60).row_text(0)], "a modified Ruby buffer in insert mode")

    # Scenario: frame rows show the status bar in carat-dark, carat-light,
    # and option.icons ascii: the pill in its mode's group, the file and the
    # fill in StatusLine, each theme's pill and bar readable.
    # paint takes no theme, so the groups are asserted once; each theme
    # only checks its colors.
    f = paint(scenario("modified"), 60)
    t.assert_equal([H::STATUS_MODE_NORMAL, H::STATUS_MODE_NORMAL, H::STATUS, H::STATUS], [f.cell(0, 1).hl, f.cell(0, 6).hl, f.cell(0, 9).hl, f.cell(0, 30).hl], "the pill, the file, and the fill groups")
    ["carat-dark", "carat-light"].each do |name|
      theme = D::Themes.find(name, "theme", "")
      t.assert_true(theme.bg(H::STATUS_MODE_NORMAL) != theme.bg(H::STATUS) && theme.fg(H::STATUS_MODE_NORMAL) != theme.bg(H::STATUS_MODE_NORMAL) && theme.fg(H::STATUS) != theme.bg(H::STATUS), "#{name}: the pill stands out from the bar and both are readable")
    end
    # Scenario: The NORMAL pill is quiet. The text color on the pill fill
    # at 24 bits and 256 colors, black on index 4 at 16 colors, bold; the
    # insert, visual, replace, and command pills keep their filled accents,
    # so a fill means "not normal mode".
    dark = D::Themes.find("carat-dark", "theme", "")
    light = D::Themes.find("carat-light", "theme", "")
    bold = D::Theme::BOLD
    pill = H::STATUS_MODE_NORMAL
    t.assert_equal([0xded6ca, 0x3d322b, bold, 0, 4, bold], [dark.fg(pill), dark.bg(pill), dark.attr(pill), dark.fg16(pill), dark.bg16(pill), dark.attr16(pill)], "carat-dark's NORMAL pill is the text color on the quiet fill, bold, black on index 4 at 16 colors")
    t.assert_equal([0x2e2925, 0xdec5b1, bold, 0, 4, bold], [light.fg(pill), light.bg(pill), light.attr(pill), light.fg16(pill), light.bg16(pill), light.attr16(pill)], "carat-light's NORMAL pill is the text color on the quiet fill, bold, black on index 4 at 16 colors")
    t.assert_equal([238, 223], [dark.bg256(pill), light.bg256(pill)], "the pill's fill at 256 colors is index 238 in carat-dark and 223 in carat-light")
    t.assert_equal([0x9ab874, 0xa57fae, 0xc7798e, 0x8db4d6, true], [dark.bg(H::STATUS_MODE_INSERT), dark.bg(H::STATUS_MODE_VISUAL), dark.bg(H::STATUS_MODE_REPLACE), dark.bg(H::STATUS_MODE_COMMAND), dark.bg(H::STATUS_MODE_INSERT) != dark.bg(pill)], "the other pills keep their filled accents in carat-dark")
    ascii = scenario("modified")
    ascii.options.icons = "ascii"
    t.assert_equal(bar(" NORMAL    a.txt * ", "", "1:1", "", 60), paint(ascii, 60).row_text(0), "option.icons ascii: the modified icon is an asterisk")

    # Scenario: Empty slots take no room. Empty slots take no cells: the bar is the same as without them.
    plain = paint(scenario("plain"), 60).row_text(0)
    SLOTS.set_lsp("", :crashed, 0)
    t.assert_equal(plain, paint(scenario("plain"), 60).row_text(0), "an lsp state without a server name shows nothing")

    # Scenario: The slot names the state. Ready is the server's name alone, starting a dim ellipsis after it, an error a glyph before it, and the hint of a crash or an untrusted directory after it; no dot is drawn. Scenario: Filled slots and Scenario: The lsp slot keeps its place are the first rows of the segment table above.
    t.table([
      ["ready is the name alone", "ready", " ruby-lsp "],
      ["starting adds an ellipsis", "starting", " ruby-lsp … "],
      ["indexing adds the same ellipsis, the percent left to the progress bar", "indexing", " ruby-lsp … "],
      ["stopped is the name alone", "stopped", " ruby-lsp "],
      ["crashed puts the error glyph before the name and names the restart command", "crashed", " ✖ ruby-lsp crashed :LspRestart "],
      ["untrusted names the start command, with no glyph", "untrusted", " ruby-lsp untrusted :LspStart "]
    ]) do |state|
      s = scenario("plain")
      SLOTS.set_lsp("ruby-lsp", lsp_state_of(state), 42)
      text = paint(s, 80).row_text(0)
      glyph = text.index(" ✖ ruby-lsp")
      at = glyph.nil? ? text.index(" ruby-lsp").to_i : glyph.to_i
      text[at, text.index("  ", at).to_i - at + 1]
    end
    t.assert_equal([true, false], [SLOTS.set_lsp("x", :ready, 0), SLOTS.set_lsp("x", :ready, 0)], "setting the same server again changes nothing")
    t.assert_equal(["crashed :LspRestart", "untrusted :LspStart", "", "", ""], [D::StatusSlots.hint(:crashed), D::StatusSlots.hint(:untrusted), D::StatusSlots.hint(:ready), D::StatusSlots.hint(:stopped), D::StatusSlots.hint(:none)], "only a crash and an untrusted directory name a command")
    # The ellipsis and the error glyph are the set's: ... and X under option.icons ascii.
    s = scenario("plain")
    s.options.icons = "ascii"
    ascii = [["ready", "  ruby-lsp "], ["starting", "  ruby-lsp ... "], ["crashed", "  X ruby-lsp crashed :LspRestart "]]
    ascii.each do |row|
      SLOTS.set_lsp("ruby-lsp", lsp_state_of(row[0]), 0)
      t.assert_equal(bar(" NORMAL    a.txt ", row[1], "1:1", "", 80), paint(s, 80).row_text(0), "option.icons ascii: the #{row[0]} slot draws no dot, the ellipsis as three dots and the error glyph as X")
    end
    SLOTS.set_lsp("ruby-lsp", :ready, 0)

    # Scenario: NO_COLOR keeps the states apart. Under NO_COLOR the three
    # states still differ by glyph and text alone.
    BAR.plain = true
    seen = ["ready", "starting", "crashed"].map do |name|
      s = scenario("plain")
      SLOTS.set_lsp("ruby-lsp", lsp_state_of(name), 0)
      paint(s, 80).row_text(0)
    end
    SLOTS.set_lsp("ruby-lsp", :ready, 0)
    BAR.plain = false
    t.assert_equal([true, true, true, true], [seen[0].include?("ruby-lsp"), seen[1].include?("ruby-lsp …"), seen[2].include?("✖ ruby-lsp"), seen[0] != seen[1] && seen[1] != seen[2] && seen[0] != seen[2]], "NO_COLOR keeps the three states apart by the ellipsis and the glyph")

    # Scenario: Widths drop segments one by one. One row per width:
    # segments go by priority, the file is cut last.
    t.table([
      ["40 columns keep every segment", 40, bar(" NORMAL    a.rb ", "  ruby ", "1:1", "", 40)],
      ["36 columns drop the file type", 36, bar(" NORMAL    a.rb ", "", "1:1", "", 36)],
      ["30 columns drop the percent", 30, pad(" NORMAL    a.rb ", "  " + "    1:1", 29)],
      ["25 columns drop the position", 25, " NORMAL    a.rb"],
      ["14 columns cut the file", 14, " NORMAL    a.r"],
      ["6 columns cut the pill", 6, " NORMA"]
    ]) { |cols| paint(scenario("ruby"), cols).row_text(0) }

    # The diagnostics outlast the lsp slot, the percent, and the branch.
    s = scenario("four counts")
    SLOTS.set_lsp("ruby-lsp", :ready, 0)
    SLOTS.branch = "main"
    t.assert_equal(pad(" NORMAL    a.txt   ✖ 1  ▲ 2  ◆ 3  ◇ 4 ", "  " + "    1:1", 47), paint(s, 48).row_text(0), "at 48 columns the counts stay with the position")

    # Scenario: A plugin segment by its priority.
    s = scenario("plain")
    UI.segment("high", "hi", 95)
    UI.segment("low", "lo", 10)
    t.assert_equal(bar(" NORMAL    a.txt ", "  hi " + "  lo ", "1:1", "", 60), paint(s, 60).row_text(0), "both segments in the order they were set")
    t.assert_equal(bar(" NORMAL    a.txt ", "  hi ", "1:1", "", 38), paint(s, 38).row_text(0), "the segment of priority 10 goes before the position")
    t.assert_equal(pad(" NORMAL    a.txt ", "  hi ", 23), paint(s, 23).row_text(0), "the segment of priority 95 outlasts the position")
    # Scenario: A plugin segment is quiet: its text and its closing space
    # are in StatusLineDim, the bold left to the file and the position.
    f = paint(s, 60)
    at = f.row_text(0).index("hi").to_i
    t.assert_equal([H::STATUS_DIM, H::STATUS_DIM, H::STATUS_DIM], [f.cell(0, at).hl, f.cell(0, at + 1).hl, f.cell(0, at + 2).hl], "a plugin segment's text and its closing space are in StatusLineDim")

    # Scenario: Every mode has its pill.
    # The pill names the mode and takes its group.
    t.table([
      ["normal", D::Mode::NORMAL, [" NORMAL  ", H::STATUS_MODE_NORMAL]],
      ["insert", D::Mode::INSERT, [" INSERT  ", H::STATUS_MODE_INSERT]],
      ["visual", D::Mode::VISUAL, [" VISUAL  ", H::STATUS_MODE_VISUAL]],
      ["visual line", D::Mode::VISUAL_LINE, [" V-LINE  ", H::STATUS_MODE_VISUAL]],
      ["visual block", D::Mode::VISUAL_BLOCK, [" V-BLOCK ", H::STATUS_MODE_VISUAL]],
      ["replace", D::Mode::REPLACE, [" REPLACE ", H::STATUS_MODE_REPLACE]],
      ["operator pending", D::Mode::OPERATOR_PENDING, [" PENDING ", H::STATUS_MODE_NORMAL]],
      ["command line", D::Mode::CMDLINE, [" COMMAND ", H::STATUS_MODE_COMMAND]]
    ]) do |mode|
      s = scenario("plain")
      s.mode = mode.is_a?(Symbol) ? mode : D::Mode::NORMAL
      f = paint(s, 60)
      text = f.row_text(0)
      [text[0, 9], f.cell(0, 1).hl]
    end
    f = paint(scenario("plain"), 60)
    t.assert_equal([H::STATUS_MODE_NORMAL, H::STATUS, H::STATUS, H::STATUS], [f.cell(0, 8).hl, f.cell(0, 9).hl, f.cell(0, 30).hl, f.cell(0, 59).hl], "the pill ends at col 8, the status group fills the rest, and the position's closing space is in it")

    # Scenario: The spacing between the groups and Scenario: The bar's groups and spacing. A row of every group, 80
    # columns wide: the pill, the file and the position in StatusLine, the
    # branch, the stopped server, the file type, the encoding, and the percent in
    # StatusLineDim, the counts in their own group; two cells between the
    # pill and the file and between the position and the percent, three
    # between the other groups, the fill in StatusLine. NO_COLOR draws the
    # same groups and the same cells.
    s = scenario("ruby")
    SLOTS.branch = "main"
    SLOTS.errors = 2
    SLOTS.set_lsp("ruby-lsp", :stopped, 0)
    text = " NORMAL    a.rb " + "  ✖ 2 "
    mid = "  ± main " + "  ruby-lsp "
    groups = "P" * 9 + "S" * 7 + "S" + "e" * 5
    right_groups = "S" + "d" * 8 + "S" + "d" * 10 + "S" * 10 + "S" * 5
    fill = 80 - text.length - mid.length - 15
    expected = groups + "S" * fill + right_groups
    f = paint(s, 80)
    t.assert_equal([bar(text, mid, "1:1", "", 80), expected], [f.row_text(0), group_letters(f, 80)], "each group's color and the spacing between the groups")
    BAR.plain = true
    f = paint(s, 80)
    t.assert_equal([bar(text, mid, "1:1", "", 80), expected], [f.row_text(0), group_letters(f, 80)], "NO_COLOR keeps the groups and the spacing")
    BAR.plain = false

    # Scenario: The quiet text. The branch, the file type, and the encoding
    # are in StatusLineDim, while the file and the position lead in
    # StatusLine; a stopped server is quiet too.
    s = scenario("ruby")
    SLOTS.branch = "main"
    f = paint(s, 60)
    text = f.row_text(0)
    quiet = ["main", "ruby"].map { |word| f.cell(0, text.index(word).to_i).hl }
    lead = ["a.rb", "1:1"].map { |word| f.cell(0, text.index(word).to_i).hl }
    t.assert_equal([[H::STATUS_DIM, H::STATUS_DIM], [H::STATUS, H::STATUS]], [quiet, lead], "the branch and the type step back; the file and the position do not")
    f = paint(scenario("cursor in the middle"), 60)
    t.assert_equal([H::STATUS_DIM, H::STATUS_DIM, H::STATUS_DIM], [f.cell(0, f.row_text(0).index("50%").to_i).hl, f.cell(0, f.row_text(0).index("50%").to_i + 2).hl, f.cell(0, f.row_text(0).index("50%").to_i + 3).hl], "a percentage and its spaces are in StatusLineDim")

    # Scenario: The folder before the file name. The folder is in
    # StatusLineDim and the name in StatusLine, under NO_COLOR as well; a
    # name with no folder, a root, and a scratch title are all StatusLine.
    t.table([
      ["a folder before the name", "src/lib/a.rb", "ddddddddSSSS"],
      ["an absolute path", "/home/u/a.rb", "ddddddddSSSS"],
      ["a multi-byte folder counts cells, not bytes", "é/ü/a.rb", "ddddSSSS"],
      ["no folder", "a.rb", "SSSS"],
      ["the root", "/", "S"],
      ["a path ending in a slash", "dir/", "dddd"]
    ]) do |path|
      groups = group_letters(paint(state_for(path.to_s, 3), 60), 60)
      groups[11, D::DisplayWidth.text_width(path.to_s, 0)]
    end
    s = state_for("src/a.rb", 3)
    s.buffer.mark_unsaved
    t.assert_equal("dddd" + "SSSS" + "SS", group_letters(paint(s, 60), 60)[11, 10], "the modified icon after the name is in StatusLine")
    s = scenario("scratch")
    t.assert_equal("SSSS", group_letters(paint(s, 60), 60)[11, 4], "a scratch title is in StatusLine")
    BAR.plain = true
    t.assert_equal("ddddddddSSSS", group_letters(paint(scenario("folder"), 60), 60)[11, 12], "NO_COLOR keeps the folder in StatusLineDim and the name in StatusLine")
    BAR.plain = false
    f = paint(scenario("folder"), 12)
    t.assert_equal([" NORMAL    s", "PPPPPPPPPSSd"], [f.row_text(0), group_letters(f, 12)], "a bar cut inside the folder keeps the cut cells dim")

    # Scenario: Only an error is told by color and glyph.
    # The lsp slot's name is quiet in every state but an error, where the glyph and the name are bold red; the ellipsis of a start is quiet, and no cell takes the ready or starting dot's group.
    t.table([
      ["starting", "starting", [H::STATUS_DIM, H::STATUS_DIM, 0]],
      ["ready", "ready", [H::STATUS_DIM, H::STATUS_DIM, 0]],
      ["indexing", "indexing", [H::STATUS_DIM, H::STATUS_DIM, 0]],
      ["stopped", "stopped", [H::STATUS_DIM, H::STATUS_DIM, 0]],
      ["crashed", "crashed", [H::STATUS_LSP_ERROR, H::STATUS_LSP_ERROR, 0]],
      ["untrusted", "untrusted", [H::STATUS_DIM, H::STATUS_DIM, 0]]
    ]) do |state|
      s = scenario("lsp")
      SLOTS.set_lsp("ruby-lsp", lsp_state_of(state), 5)
      f = paint(s, 70)
      text = f.row_text(0)
      at = text.index("ruby-lsp").to_i
      colored = 0
      70.times do |x|
        hl = f.cell(0, x).hl
        colored += 1 if hl == H::STATUS_LSP_READY || hl == H::STATUS_LSP_STARTING
      end
      glyph = state == "crashed" ? f.cell(0, at - 2).hl : f.cell(0, at).hl
      after = state == "starting" || state == "indexing" ? f.cell(0, at + 9).hl : f.cell(0, at + 7).hl
      [glyph, after, colored]
    end
    # The hint a crash or an untrusted directory names is in the error group after a crash.
    s = scenario("lsp")
    SLOTS.set_lsp("ruby-lsp", :crashed, 0)
    f = paint(s, 70)
    at = f.row_text(0).index("crashed").to_i
    t.assert_equal([H::STATUS_LSP_ERROR, H::STATUS_LSP_ERROR, H::STATUS_LSP_ERROR], [f.cell(0, at - 1).hl, f.cell(0, at).hl, f.cell(0, at + 18).hl], "the restart hint after the name is in the error group")
    f = paint(scenario("four counts"), 60)
    text = f.row_text(0)
    # Scenario: A row per state. Each count, and the closing space after the
    # last one, carries its kind's count group, drawn on the bar's background.
    t.assert_equal([H::STATUS_DIAGNOSTIC_ERROR, H::STATUS_DIAGNOSTIC_WARN, H::STATUS_DIAGNOSTIC_INFO, H::STATUS_DIAGNOSTIC_HINT, H::STATUS_DIAGNOSTIC_HINT], [f.cell(0, text.index("✖").to_i).hl, f.cell(0, text.index("▲").to_i).hl, f.cell(0, text.index("◆").to_i).hl, f.cell(0, text.index("4").to_i).hl, f.cell(0, text.index("4").to_i + 1).hl], "each count in its status bar count group, the closing space in the last one's")

    # The slots are empty until a service fills them.
    empty = D::StatusSlots.new
    t.assert_equal(["", false, false, :none], [empty.branch, empty.diagnostics?, empty.lsp?, empty.lsp_state], "new slots are empty")
    list = listed([1, 1, 2, 4])
    t.assert_equal([true, 2, 1, 0, 1, true], [empty.count_diagnostics(list), empty.errors, empty.warnings, empty.infos, empty.hints, empty.diagnostics?], "a buffer's diagnostics are counted by severity")
    again = empty.count_diagnostics(list)
    other = empty.count_diagnostics(listed([3]))
    t.assert_equal([false, true, 0, 1], [again, other, empty.errors, empty.infos], "counting the same again changes nothing, another list replaces the counts")
    none = empty.count_diagnostics(D::DiagnosticList.new)
    t.assert_equal([true, false], [none, empty.diagnostics?], "no diagnostics empty the slot")

    # The progress of long work before the lsp slot: its label, a dim
    # ellipsis, and one spinner cell, never a bar.
    t.cases([
      ["the label, the ellipsis, and the spinner, no bar at 40 percent", ["Indexing", [40], SHOWN, true, false, "unicode"], bar(" NORMAL    a.txt ", "  Indexing… ⠋ ", "1:1", "", 60)],
      ["no bar cell at 99 percent", ["Indexing", [99], SHOWN, true, false, "unicode"], bar(" NORMAL    a.txt ", "  Indexing… ⠋ ", "1:1", "", 60)],
      ["no bar cell at 100 percent with no title", ["", [100], SHOWN, true, false, "unicode"], bar(" NORMAL    a.txt ", "  … ⠋ ", "1:1", "", 60)],
      ["a report without a percent draws the same", ["Indexing", [30, -1], SHOWN, true, false, "unicode"], bar(" NORMAL    a.txt ", "  Indexing… ⠋ ", "1:1", "", 60)],
      ["the ascii icons draw three dots and a pipe", ["Indexing", [40], SHOWN, true, false, "ascii"], bar(" NORMAL    a.txt ", "  Indexing... | ", "1:1", "", 60)],
      ["NO_COLOR draws the same ascii", ["Indexing", [40], SHOWN, true, true, "unicode"], bar(" NORMAL    a.txt ", "  Indexing... | ", "1:1", "", 60)]
    ]) do |input|
      progress(input[0], input[1], input[2], input[3], input[4], input[5])
    end
    s = scenario("plain")
    SLOTS.set_progress("Indexing", "", 40, 10.0)
    SLOTS.advance(SHOWN, true)
    f = paint(s, 60)
    x = f.row_text(0).index("…").to_i
    t.assert_equal([H::STATUS_DIM, H::STATUS_LSP_STARTING, H::STATUS_DIM, H::STATUS_DIM], [f.cell(0, x).hl, f.cell(0, x + 2).hl, f.cell(0, x - 1).hl, f.cell(0, x - 8).hl], "the ellipsis and the label in StatusLineDim, the spinner in StatusLineLspStarting")
    BAR.plain = true
    f = paint(s, 60)
    x = f.row_text(0).index("...").to_i
    t.assert_equal([H::STATUS, H::STATUS, H::STATUS], [f.cell(0, x).hl, f.cell(0, x + 4).hl, f.cell(0, x - 1).hl], "under NO_COLOR the ellipsis and the spinner are in StatusLine")
    BAR.plain = false

    # The cell steps through ten braille frames four times a second, an
    # ascii set under option.icons ascii and NO_COLOR, and holds one frame
    # under reduced motion.
    frames = "⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"
    ten = spinner(12.01, 10, false, false, "unicode")
    t.assert_equal([true, 10], [frames.include?(ten), ten.chars.uniq.length], "the cell steps through ⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏ a quarter of a second apart")
    t.assert_equal(spinner(12.01, 1, false, false, "unicode"), spinner(12.2, 1, false, false, "unicode"), "the cell holds its frame within a quarter of a second")
    ascii = spinner(12.01, 8, false, false, "ascii")
    t.assert_equal([true, 4, true], ["|/-\\|/-\\|/-\\".include?(ascii), ascii.chars.uniq.length, ascii == spinner(12.01, 8, false, true, "unicode")], "under option.icons ascii and under NO_COLOR the cell steps through | / - \\")
    held = spinner(12.01, 6, true, false, "unicode")
    t.assert_equal(["⠋⠋⠋⠋⠋⠋", "||||||"], [held, spinner(12.01, 6, true, false, "ascii")], "with option.reducedmotion the cell holds one frame")

    # A progress is shown after a delay and stays a minimum time after it
    # ends, so work that comes and goes on every buffer switch never blinks.
    delay = D::StatusSlots::SHOW_DELAY
    keep = D::StatusSlots::MIN_SHOWN
    t.assert_equal([false, true], [shown_at(0.0, 10.0 + delay - 0.1), shown_at(0.0, 10.0 + delay + 0.1)], "a progress is drawn only after the show delay")
    t.assert_equal([false, false, false], [shown_at(10.1, 10.1), shown_at(10.1, 10.2), shown_at(10.1, 10.0 + delay + keep)], "a progress that ends before the delay never draws the segment")
    t.assert_equal([true, true, false], [shown_at(11.0, 11.0), shown_at(11.0, 11.0 + keep - 0.1), shown_at(11.0, 11.0 + keep + 0.1)], "a segment once shown stays the minimum time after its progress ends, then goes")
    blinks = 0
    n = 0
    while n < 20
      blinks += 1 if shown_at(10.1, 10.1 + 0.05 * n)
      n += 1
    end
    t.assert_equal(0, blinks, "work that runs 0.1 seconds on every buffer switch never shows")

    # The loop wakes when the drawn state may change.
    settle
    SLOTS.set_progress("Indexing", "", -1, 10.0)
    t.assert_equal([200, 240, -1000], [millis(SLOTS.progress_wake(10.1, true)), millis(SLOTS.progress_wake(12.01, false)), millis(SLOTS.progress_wake(12.01, true))], "the loop waits for the show delay, then a frame, or nothing under reduced motion")
    SLOTS.advance(12.01, false)
    SLOTS.clear_progress(12.01)
    t.assert_equal([410, 150], [millis(SLOTS.progress_wake(12.1, true)), millis(SLOTS.progress_wake(12.1, false))], "after the end the loop wakes for the hold to run out or the next frame")
    t.assert_equal([true, -1000], [SLOTS.advance(12.01 + keep + 0.1, true), millis(SLOTS.progress_wake(12.01 + keep + 0.2, true))], "when the hold runs out the segment goes and the loop waits for nothing")
    settle
    SLOTS.set_progress("Indexing", "", -1, 10.0)
    t.assert_equal([true, false, true], [SLOTS.advance(SHOWN, true), SLOTS.advance(SHOWN + 0.01, true), SLOTS.progress?], "advancing says whether the drawn state changed: it did when the segment appeared, not within the same frame")
    settle
    SLOTS.branch = "main"
    # A narrow bar cuts and drops the branch, then the progress label.
    SLOTS.set_progress("Indexing", "", 40, 10.0)
    SLOTS.advance(SHOWN, true)
    t.assert_equal(bar(" NORMAL    a.txt ", "  ⠙ ", "1:1", "", 36), paint(s, 36).row_text(0), "a narrow bar cuts the branch (40) and drops it, then drops the progress label (50), the spinner cell staying")
    SLOTS.clear_progress(11.0)
    t.assert_equal([false, true], [SLOTS.progress?, SLOTS.progress_shown?], "clearing ends the progress, and the hold keeps the segment shown until it runs out")

    # status-bar, requirement "The bar of a reading view is the pill,
    # reading, and the position".
    # Scenario "A reading view at 80 columns".
    view = paint(reading_state(5, 0), 80)
    t.assert_equal(pad(" NORMAL    reading", "All ", 80), view.row_text(0), "a reading view's bar is the pill, reading, and the percent word with one cell of padding at the right")
    t.assert_equal(["l", " "], [view.cell(0, 78).char, view.cell(0, 79).char], "the bar is not cut at the right edge of 80 columns: All ends one cell before it")
    t.assert_equal([false, false, false, false], [view.row_text(0).include?("sample.md"), view.row_text(0).include?("[reading]"), view.row_text(0).include?("utf-8"), view.row_text(0).include?("1:1")], "a reading view's bar holds no file name, encoding, or line and column")
    t.assert_equal([H::STATUS_MODE_NORMAL] * 9 + [H::STATUS] * 2 + [H::STATUS_DIM] * 8, groups(view, 0, 19), "the pill is in its mode's group, reading and its padding in StatusLineDim")
    t.assert_equal([H::STATUS_DIM] * 5, groups(view, 75, 5), "the percent word and its padding are in StatusLineDim")
    # Scenario "A scrolled reading view".
    t.assert_equal([pad(" NORMAL    reading", "Top ", 80), pad(" NORMAL    reading", "50% ", 80), pad(" NORMAL    reading", "Bot ", 80)], [paint(reading_state(40, 0), 80).row_text(0), paint(reading_state(40, 15), 80).row_text(0), paint(reading_state(40, 30), 80).row_text(0)], "a longer view reads Top, the percent of the rows above, or Bot at the right")
    branched = reading_state(5, 0)
    SLOTS.branch = "main"
    t.assert_equal(pad(" NORMAL    reading", "± main  All ", 80), paint(branched, 80).row_text(0), "the branch stands in the right group before the percent after reading")
    SLOTS.branch = ""
    t.assert_equal(" NORMAL    reading", paint(reading_state(5, 0), 20).row_text(0), "a narrow bar drops the percent before reading")
    t.assert_equal(pad(" NORMAL    list ", "", 60), paint(scenario("scratch"), 60).row_text(0), "a window that holds no file keeps only its title")

    # status-bar, requirement "The pill is nine cells and the file stands
    # at column 11", at 80, 120, and 160 columns.
    pills = [D::Mode::NORMAL, D::Mode::INSERT, D::Mode::VISUAL, D::Mode::VISUAL_LINE, D::Mode::VISUAL_BLOCK, D::Mode::REPLACE, D::Mode::OPERATOR_PENDING, D::Mode::CMDLINE]
    [80, 120, 160].each do |cols|
      seen = pills.map do |mode|
        s = scenario("plain")
        s.mode = mode
        f = paint(s, cols)
        [f.row_text(0).index("a.txt"), groups(f, 0, 9).uniq.length, groups(f, 9, 2), f.cell(0, 9).char, f.cell(0, 10).char]
      end
      expected = [11, 1, [H::STATUS, H::STATUS], " ", " "]
      t.assert_equal([expected] * 8, seen, "#{cols} columns: every mode fills the pill's cols 0-8 in one group, cols 9-10 are empty, and the file stands at col 11")
    end
    s = scenario("plain")
    s.mode = D::Mode::OPERATOR_PENDING
    t.assert_equal([" PENDING  ", false], [paint(s, 80).row_text(0)[0, 10], paint(s, 80).row_text(0).include?("O-PENDING")], "operator-pending reads PENDING")
    t.assert_equal(["PENDING", "COMMAND", "V-BLOCK"], [Carat::Adapters::StatusBar.mode_name(D::Mode::OPERATOR_PENDING), Carat::Adapters::StatusBar.mode_name(D::Mode::CMDLINE), Carat::Adapters::StatusBar.mode_name(D::Mode::VISUAL_BLOCK)], "the pill names")
    t.assert_equal(11, paint(reading_state(5, 0), 120).row_text(0).index("reading").to_i, "a reading view's label stands at col 11 too")

    # Seven segments: the encoding only when the file is not utf-8 (carat
    # reads only utf-8, so never), the file type only when no server names
    # it, no Top, Bot, or All word in a file window, and a non-file window
    # shows the pill, its name, and the branch.
    [80, 120, 160].each do |cols|
      plain = paint(scenario("plain"), cols).row_text(0)
      t.assert_equal([false, false, false, false], [plain.include?("utf-8"), plain.include?("All"), plain.include?("Top"), plain.include?("Bot")], "#{cols} columns: no encoding and no percent word in a file window")
      t.assert_equal([true, true], [plain.include?("1:1"), plain.rstrip.end_with?("1:1")], "#{cols} columns: the position stays and ends the bar when no percent shows")
      ruby = paint(scenario("ruby"), cols).row_text(0)
      t.assert_equal([true, false], [ruby.include?(" ruby"), ruby.include?("utf-8")], "#{cols} columns: the file type shows when no server names it")
      s = scenario("ruby")
      SLOTS.set_lsp("ruby-lsp", :ready, 0)
      named = paint(s, cols).row_text(0)
      t.assert_equal([true, false], [named.include?("ruby-lsp"), named.include?(" ruby ")], "#{cols} columns: the file type goes when a server names it")
      middle = paint(scenario("cursor in the middle"), cols).row_text(0)
      t.assert_equal([true, false], [middle.rstrip.end_with?("50%"), middle.include?("Top")], "#{cols} columns: a percentage still shows")
      s = scenario("scratch")
      SLOTS.branch = "main"
      SLOTS.errors = 2
      SLOTS.set_lsp("ruby-lsp", :ready, 0)
      loose = paint(s, cols).row_text(0)
      t.assert_equal([true, true, false, false, false, false], [loose.include?("list"), loose.include?("± main"), loose.include?("1:1"), loose.include?("✖"), loose.include?("ruby-lsp"), loose.include?("utf-8")], "#{cols} columns: a non-file window shows the pill, its name, and the branch")
      t.assert_equal(11, loose.index("list"), "#{cols} columns: a non-file window's name stands at col 11")
    end

    t.finish
  end
end

AdaptersStatusBarTest.main if __FILE__ == $0
