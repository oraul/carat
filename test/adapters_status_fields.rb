require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# status-bar, requirements "The position holds a fixed field", "Transient
# segments grow leftward of the branch", "The counts are grouped", and "A
# narrow bar drops segments in one order": the bar at 80, 120, and 160
# columns, rows and columns 0-based.
module AdaptersStatusFieldsTest
  D = Carat::Domain
  UI = D::PluginUi.new
  SLOTS = D::StatusSlots.new
  BAR = Carat::Adapters::StatusBar.new(plugin_ui: UI, slots: SLOTS)

  # The first time a progress reported at 10 is shown.
  SHOWN = 10.0 + D::StatusSlots::SHOW_DELAY + 0.1

  # A state over one ten-row window of count lines, with the unicode icons
  # and the reduced motion that holds the spinner on its first frame; the
  # slots and the plugins' segments start empty.
  #: (String, Integer) -> Carat::Domain::EditorState
  def self.state_for(path, count)
    lines = []
    count.to_i.times { |i| lines << "line #{i + 1}" }
    buffer = D::Buffer.new(lines: lines, path: path, line_ending: "\n")
    options = D::Options.new
    options.icons = "unicode"
    options.reducedmotion = true
    s = D::EditorState.new(message_history: D::MessageHistory.new, tabs: D::TabList.new(window: D::Window.new(buffer: buffer)), options: options)
    s.window.height = 10
    SLOTS.branch = ""
    SLOTS.errors = 0
    SLOTS.warnings = 0
    SLOTS.infos = 0
    SLOTS.hints = 0
    SLOTS.set_lsp("", :none, 0)
    SLOTS.clear_progress(1000.0)
    SLOTS.advance(2000.0, false)
    BAR.plain = false
    UI.segments.clear
    UI.owners.clear
    UI.priorities.clear
    s
  end

  # The row of the bar of a state, cols wide, as the frame's row text
  # shows it, its trailing blanks removed.
  #: (Carat::Domain::EditorState, Integer) -> String
  def self.row(state, cols)
    frame = D::Frame.new(rows: 1, cols: cols.to_i)
    BAR.paint(frame, 0, cols.to_i, state)
    frame.row_text(0)
  end

  # The frame of the bar of a state, cols wide.
  #: (Carat::Domain::EditorState, Integer) -> Carat::Domain::Frame
  def self.frame_of(state, cols)
    frame = D::Frame.new(rows: 1, cols: cols.to_i)
    BAR.paint(frame, 0, cols.to_i, state)
    frame
  end

  # A Ruby file of 300 lines with the cursor at (row, col) and the window's
  # top at top, the branch "main" and the server "ruby-lsp" set.
  #: (Integer, Integer, Integer) -> Carat::Domain::EditorState
  def self.placed(row, col, top)
    s = state_for("lib/greet.rb", 300)
    s.window.top = top
    s.cursor.move_to(row, col)
    SLOTS.branch = "main"
    SLOTS.set_lsp("ruby-lsp", :ready, 0)
    s
  end

  # The state of a named case; the chains hold every segment that drops.
  #: (String) -> Carat::Domain::EditorState
  def self.scenario(name)
    case name.to_s
    when "three counts"
      s = state_for("lib/greet.rb", 3)
      SLOTS.errors = 1
      SLOTS.warnings = 1
      SLOTS.infos = 1
      s
    when "warning only"
      s = state_for("lib/greet.rb", 3)
      SLOTS.warnings = 1
      s
    when "four counts"
      s = state_for("lib/greet.rb", 3)
      SLOTS.errors = 1
      SLOTS.warnings = 22
      SLOTS.infos = 3
      SLOTS.hints = 4
      s
    when "chain with a server"
      s = placed(150, 0, 145)
      SLOTS.branch = "feature/login-form"
      SLOTS.errors = 1
      SLOTS.set_progress("Indexing", "", 40, 10.0)
      SLOTS.advance(SHOWN, true)
      s
    when "chain with a file type"
      s = state_for("lib/greet.rb", 300)
      s.window.top = 145
      s.cursor.move_to(150, 0)
      SLOTS.branch = "feature/login-form"
      SLOTS.errors = 1
      SLOTS.set_progress("Indexing", "", 40, 10.0)
      SLOTS.advance(SHOWN, true)
      s
    else
      state_for("lib/greet.rb", 3)
    end
  end

  # Whether the part of a chain's bar named what shows at cols columns.
  #: (String, String, Integer) -> bool
  def self.shows?(chain, what, cols)
    text = row(scenario(chain), cols)
    case what.to_s
    when "server" then text.include?("ruby-lsp")
    when "file type" then text.include?("ruby")
    when "branch" then text.include?("feature/login-form")
    when "branch mark" then text.include?("±")
    when "label" then text.include?("Indexing")
    when "spinner" then text.include?("⠋")
    when "counts" then text.include?("✖")
    when "percent" then text.include?("50%")
    when "position" then text.include?("151:1")
    else false
    end
  end

  # The widest bar at which the part is gone, scanning down from 160
  # columns: 0 when it never goes above 12.
  #: (String, String) -> Integer
  def self.gone_at(chain, what)
    cols = 160
    while cols >= 12
      return cols unless shows?(chain, what, cols)
      cols -= 1
    end
    0
  end

  # The column of the git mark in the bar of a state, cols wide.
  #: (Carat::Domain::EditorState, Integer) -> Integer
  def self.mark(state, cols)
    row(state, cols).index("±").to_i
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_status_fields")

    # Scenarios: The position's digits do not move the bar and The percent ends on the last text column.
    # The position stands in a fixed 7-cell field right-aligned to cols - 7,
    # the percent in 3 cells to cols - 2, the last column free.
    [80, 120, 160].each do |cols|
      at = placed(0, 0, 0)
      text = row(at, cols)
      t.assert_equal(["1:1", "   "], [text[cols - 9, 3], text[cols - 13, 3]], "#{cols} columns: 1:1 ends the position field at col #{cols - 7}")
      at = placed(21, 10, 0)
      text = row(at, cols)
      t.assert_equal(["22:11", " "], [text[cols - 11, 5], text[cols - 12, 1]], "#{cols} columns: 22:11 is right-aligned in the same field")
      at = placed(150, 0, 145)
      f = frame_of(at, cols)
      text = f.row_text(0)
      t.assert_equal(["151:1", "50%", " ", " "], [text[cols - 11, 5], text[cols - 4, 3], f.cell(0, cols - 1).char, f.cell(0, cols - 5).char], "#{cols} columns: the percent ends at col #{cols - 2}, two cells after the position, the last column free")
    end
    t.assert_equal([109, 111], [row(placed(21, 10, 0), 120).index("22:11").to_i, row(placed(0, 0, 0), 120).index("1:1").to_i], "the field spans cols 107-113 at 120 columns, its text right-aligned")

    # Transient segments enter to the left of the branch and grow leftward:
    # the branch holds whatever the position reads and whatever is shown.
    [80, 120, 160].each do |cols|
      marks = [mark(placed(0, 0, 0), cols), mark(placed(21, 10, 0), cols), mark(placed(122, 44, 0), cols), mark(placed(150, 0, 145), cols)]
      t.assert_equal([marks[0]] * 4, marks, "#{cols} columns: the branch holds at col #{marks[0]} whatever the position reads, with or without a percent")
      plugin = placed(0, 0, 0)
      UI.segment("probe", "hello 1", 25)
      shown = row(plugin, cols)
      t.assert_equal([marks[0], true], [shown.index("±").to_i, shown.index("hello 1").to_i + 7 < marks[0]], "#{cols} columns: a plugin's segment grows leftward of the branch")
      work = placed(0, 0, 0)
      SLOTS.set_progress("Indexing", "", 40, 10.0)
      SLOTS.advance(SHOWN, true)
      busy = row(work, cols)
      t.assert_equal([marks[0], true], [busy.index("±").to_i, busy.index("Indexing").to_i + 11 < marks[0]], "#{cols} columns: the progress grows leftward of the branch")
    end

    # A plugin's segment at the branch's priority, as the git_signs plugin
    # sets its own, is the branch: a segment set after it still grows
    # leftward of it.
    [80, 120, 160].each do |cols|
      alone = state_for("lib/greet.rb", 3)
      UI.segment("git", "topic-x", 40)
      before = row(alone, cols).index("topic-x").to_i
      both = state_for("lib/greet.rb", 3)
      UI.segment("git", "topic-x", 40)
      UI.segment("hello", "hello 1", 10)
      after = row(both, cols).index("topic-x").to_i
      t.assert_equal([before, true], [after, row(both, cols).index("hello 1").to_i < after], "#{cols} columns: the plugin segment at the branch's priority holds at col #{before} when another plugin's grows left of it")
    end

    # The diagnostic counts: a glyph and its number one cell apart, pairs two
    # apart, a zero count hidden; at 120 columns the three counts of a
    # 12-cell file fill cols 26-38.
    t.table([
      ["three counts at 80", 80, "✖ 1  ▲ 1  ◆ 1"],
      ["three counts at 120", 120, "✖ 1  ▲ 1  ◆ 1"],
      ["three counts at 160", 160, "✖ 1  ▲ 1  ◆ 1"]
    ]) { |cols| row(scenario("three counts"), cols.to_i)[26, 13] }
    t.assert_equal(["▲ 1     ", "✖ 1  ▲ 22  ◆ 3  ◇ 4 "], [row(scenario("warning only"), 120)[26, 8], row(scenario("four counts"), 120)[26, 20]], "a count of zero is hidden and the counts stay two apart")
    f = frame_of(scenario("three counts"), 120)
    t.assert_equal([D::Highlight::STATUS_DIAGNOSTIC_ERROR, D::Highlight::STATUS_DIAGNOSTIC_ERROR, D::Highlight::STATUS_DIAGNOSTIC_WARN, D::Highlight::STATUS_DIAGNOSTIC_INFO], [f.cell(0, 26).hl, f.cell(0, 28).hl, f.cell(0, 31).hl, f.cell(0, 36).hl], "each count keeps its group")

    # Scenarios: One order for every segment and A narrow bar drops the segment before the file type.
    # One drop order, first to last: the file type, the server name, the
    # branch name (cut with a dim ellipsis), the progress label (the spinner
    # stays), the counts, the position; the file is cut and the pill stays.
    server = gone_at("chain with a server", "server")
    cut = gone_at("chain with a server", "branch")
    label = gone_at("chain with a server", "label")
    counts = gone_at("chain with a server", "counts")
    position = gone_at("chain with a server", "position")
    t.assert_equal([true, true, true, true], [server > cut, cut > label, label > counts, counts > position], "the server name goes before the branch is cut, then the progress label, the counts, and the position")
    t.assert_equal([true, true], [shows?("chain with a server", "spinner", label), shows?("chain with a server", "branch mark", cut)], "the spinner cell stays when the label goes, and the branch is cut, not dropped, where its name goes")
    t.assert_equal(true, row(scenario("chain with a server"), cut).include?("…"), "a cut branch name ends in a dim ellipsis")
    t.assert_equal(true, gone_at("chain with a file type", "file type") > gone_at("chain with a file type", "branch"), "the file type goes before the branch name is cut")
    t.assert_equal(true, gone_at("chain with a file type", "file type") > gone_at("chain with a file type", "label"), "the file type goes before the progress label")

    # Scenario: The progress outlives the static labels at 80 columns.
    # At 80 columns the progress outlives the static labels.
    s = scenario("chain with a server")
    SLOTS.branch = "main"
    SLOTS.warnings = 1
    SLOTS.infos = 1
    text = row(s, 80)
    t.assert_equal([true, true, false], [text.include?("Indexing… ⠋"), text.include?("✖ 1"), text.include?("ruby-lsp")], "at 80 columns Indexing… ⠋ outlives the server's name")
    p = D::Highlight::STATUS_MODE_NORMAL
    t.assert_equal(true, frame_of(scenario("chain with a server"), 14).cell(0, 0).hl == p, "the pill never goes")

    t.finish
  end
end

AdaptersStatusFieldsTest.main if __FILE__ == $0
