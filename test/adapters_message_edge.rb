require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# screen-rendering, requirement "A cut diagnostic message ends at cols - 2":
# the message after the code of the cursor line at 80x24, 120x36, and
# 160x48, with and without a sidebar, rows and columns 0-based.
module AdaptersMessageEdgeTest
  D = Carat::Domain
  INPUT = D::InputState.new
  UI = D::PluginUi.new
  CACHE = D::LineCache.new
  SLOTS = D::StatusSlots.new
  LISTED = D::BufferList.new(tabs: D::TabList.new(window: D::Window.new(buffer: D::Buffer.new(lines: [""], path: nil, line_ending: "\n"))))
  ARRANGE = Carat::UseCases::ArrangeView.new(logs: Carat::Domain::ContainerListener::LogViews.new, cache: CACHE, buffers: LISTED)
  LAST = D::LastSearch.new
  PROMPT = D::SearchPrompt.new
  P = Carat::Adapters::FramePresenter.new(logs: Carat::Domain::ContainerListener::LogViews.new, input: INPUT, plugin_ui: UI, cache: CACHE, last_search: LAST, search_prompt: PROMPT, palette: D::Palette.new, start_screen: D::StartScreen.new, status_bar: Carat::Adapters::StatusBar.new(plugin_ui: UI, slots: SLOTS), tab_bar: Carat::Adapters::TabBar.new(buffers: LISTED), winbar: Carat::Adapters::Winbar.new(symbols: D::SymbolRequest.new), float_painter: Carat::Adapters::FloatPainter.new(cache: CACHE, notices: D::Notices.new(message_history: D::MessageHistory.new)))

  # Draws the state at a size as the editor does.
  #: (Carat::Domain::EditorState, Integer, Integer) -> Carat::Domain::Frame
  def self.draw(state, rows, cols)
    state.resize(rows, cols)
    ARRANGE.call(state)
    P.call(state)
  end

  # A state over one window showing the line "ab" of a.rb, whose first
  # line holds a diagnostic with the message; the cursor stands on it.
  #: (String) -> Carat::Domain::EditorState
  def self.state_with(message)
    buffer = D::Buffer.new(lines: ["ab", "cd"], path: "a.rb", line_ending: "\n")
    options = D::Options.new
    options.number = true
    options.tabstop = 4
    options.breadcrumbs = "never"
    UI.segments.clear
    UI.owners.clear
    UI.priorities.clear
    UI.close_prompt
    s = D::EditorState.new(message_history: D::MessageHistory.new, tabs: D::TabList.new(window: D::Window.new(buffer: buffer)), options: options)
    published = D::DiagnosticList.new
    published.add(D::Diagnostic.new(row: 0, col: 0, severity: 1, message: message))
    s.buffer.set_diagnostics(published, ["X", "!", "i", "?"])
    s
  end

  # The same with a 30-cell sidebar on the left, its code at col 37.
  #: (String) -> Carat::Domain::EditorState
  def self.beside_sidebar(message)
    s = state_with(message)
    LISTED.add(s.buffer)
    tree = D::Buffer.new(lines: ["item"], path: nil, line_ending: "\n")
    tree.owner = "test"
    tree.title = "list"
    sidebar = D::Window.new(buffer: tree)
    sidebar.fixed_width = true
    draw(s, 24, 80)
    s.tab.layout.split_edge(sidebar, 30, true)
    s.tab.slot(:left).attach(sidebar, "list", 30)
    s
  end

  # The code of the line starts at col 6 (the sign column, the numbers, and
  # 2 cells), the message 2 cells after "ab", so at col 10.
  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_message_edge")

    # Scenario: A long message is cut at cols - 2.
    # A long message is cut so the dim ellipsis sits at cols - 2 and the
    # last column is free: 78, 118, and 158.
    [[24, 80], [36, 120], [48, 160]].each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      f = draw(state_with("w" * 200), rows, cols)
      t.assert_equal(["…", D::Highlight::MESSAGE_DIM, " ", "w"], [f.cell(0, cols - 2).char, f.cell(0, cols - 2).hl, f.cell(0, cols - 1).char, f.cell(0, cols - 3).char], "#{cols} columns: a cut message ends in its ellipsis at col #{cols - 2}, the last column free")
    end

    # Beside a sidebar the window still ends at the last column, so the
    # same rule holds at 80.
    f = draw(beside_sidebar("w" * 200), 24, 80)
    t.assert_equal(["…", D::Highlight::MESSAGE_DIM, " "], [f.cell(0, 78).char, f.cell(0, 78).hl, f.cell(0, 79).char], "80 columns beside a sidebar: the ellipsis at col 78, col 79 free")

    # Scenario: A message that fits stays whole.
    # A message that reaches col 78 whole stays whole, one cell more is cut:
    # at 80 columns the code starts at 6 and the message at 10, so 69 cells
    # fit up to col 78.
    f = draw(state_with("m" * 69), 24, 80)
    t.assert_equal(["m", "m", " "], [f.cell(0, 78).char, f.cell(0, 10).char, f.cell(0, 79).char], "a message of 69 cells fits whole, ending at col 78")
    f = draw(state_with("m" * 70), 24, 80)
    t.assert_equal(["…", " "], [f.cell(0, 78).char, f.cell(0, 79).char], "a message of 70 cells is cut, its ellipsis at col 78")

    # Scenario: Spaces before the cut are trimmed.
    # Trailing spaces are trimmed before the ellipsis: the cut falls after
    # a space, so the ellipsis follows the last letter.
    f = draw(state_with(("w" * 67) + " tail of the message"), 24, 80)
    t.assert_equal([false, "w", "…"], [f.row_text(0).include?(" …"), f.cell(0, 76).char, f.cell(0, 77).char], "a space before the cut is trimmed, the ellipsis follows the last letter")

    t.finish
  end
end

AdaptersMessageEdgeTest.main if __FILE__ == $0
