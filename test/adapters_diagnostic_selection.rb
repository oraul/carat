require_relative "../carat"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The underline of another line's error or warning
# (DiagnosticUnderline) goes under the selection, the search matches, and
# the bracket pair's mark, so a Visual selection across a line that holds a
# diagnostic stays whole.
module AdaptersDiagnosticSelectionTest
  D = Carat::Domain
  H = D::Highlight
  INPUT = D::InputState.new
  UI = D::PluginUi.new
  CACHE = D::LineCache.new
  SLOTS = D::StatusSlots.new
  LISTED = D::BufferList.new(tabs: D::TabList.new(window: D::Window.new(buffer: D::Buffer.new(lines: [""], path: nil, line_ending: "\n"))))
  ARRANGE = Carat::UseCases::ArrangeView.new(logs: Carat::Domain::ContainerListener::LogViews.new, cache: CACHE, buffers: LISTED)
  P = Carat::Adapters::FramePresenter.new(logs: Carat::Domain::ContainerListener::LogViews.new, input: INPUT, plugin_ui: UI, cache: CACHE, last_search: D::LastSearch.new, search_prompt: D::SearchPrompt.new, palette: D::Palette.new, start_screen: D::StartScreen.new, status_bar: Carat::Adapters::StatusBar.new(plugin_ui: UI, slots: SLOTS), tab_bar: Carat::Adapters::TabBar.new(buffers: LISTED), winbar: Carat::Adapters::Winbar.new(symbols: D::SymbolRequest.new), float_painter: Carat::Adapters::FloatPainter.new(cache: CACHE, notices: D::Notices.new(message_history: D::MessageHistory.new)))

  # A state over three lines, the second holding an error from its column 3,
  # the cursor on the first, the mode and the selection's head as given: a
  # frame of it drawn at 6 rows by 30 columns.
  #: (Symbol, Integer, Integer) -> Carat::Domain::Frame
  def self.frame_of(mode, head_row, head_col)
    buffer = D::Buffer.new(lines: ["ab cd ef", "gh ij kl", "mn op"], path: "a.rb", line_ending: "\n")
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
    published.add(D::Diagnostic.new(row: 1, col: 3, severity: 1, message: "bad"))
    s.buffer.set_diagnostics(published, ["X", "!", "i", "?"])
    s.mode = mode
    s.window.anchor = D::Position.new(row: 0, col: 0)
    s.cursor.move_to(head_row, head_col)
    s.resize(6, 30)
    ARRANGE.call(s)
    P.call(s)
  end

  # The group of the cell at a text column of a frame row, the text
  # starting where the first row's first character is.
  #: (Carat::Domain::Frame, Integer, Integer) -> Integer
  def self.group_at(frame, row, col)
    start = frame.row_text(0).index("ab") || 0
    frame.cell(row, start + col).hl
  end

  # The groups of the cells at columns 2, 3, and 7 of row 1, joined.
  #: (Carat::Domain::Frame) -> String
  def self.row_one(frame)
    "#{group_at(frame, 1, 2)}/#{group_at(frame, 1, 3)}/#{group_at(frame, 1, 7)}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_diagnostic_selection")

    # Scenario: Another line's error is underlined from its column on.
    f = frame_of(D::Mode::NORMAL, 0, 0)
    t.assert_equal("#{H::NORMAL}/#{H::DIAGNOSTIC_UNDERLINE}/#{H::DIAGNOSTIC_UNDERLINE}", row_one(f), "another line's error is underlined from its column on, and not before it")

    # Scenario: The underline lies under a Visual selection
    f = frame_of(D::Mode::VISUAL, 2, 1)
    t.assert_equal("#{H::VISUAL}/#{H::VISUAL}/#{H::VISUAL}", row_one(f), "a Visual selection over a line with a diagnostic stays Visual from the diagnostic's column to the line's end")
    t.assert_equal(H::VISUAL, group_at(f, 2, 0), "the selected line with no diagnostic is Visual")

    t.finish
  end
end

AdaptersDiagnosticSelectionTest.main if __FILE__ == $0
