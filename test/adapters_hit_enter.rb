require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# screen-rendering, requirement "The message row shows...": the hit-enter
# question of a several-line message starts on the chrome edge, col 1, never
# on col 0, which holds marks and fills only, and the cursor stands after it.
# Rows and columns are 0-based and the row text is the raw frame row.
module AdaptersHitEnterTest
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

  # A state over one window showing "ab" of a.rb.
  #: (String) -> Carat::Domain::EditorState
  def self.state_with(message)
    buffer = D::Buffer.new(lines: ["ab", "cd"], path: "a.rb", line_ending: "\n")
    UI.segments.clear
    UI.owners.clear
    UI.priorities.clear
    UI.close_prompt
    s = D::EditorState.new(message_history: D::MessageHistory.new, tabs: D::TabList.new(window: D::Window.new(buffer: buffer)), options: D::Options.new)
    s.show(message, false)
    s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_hit_enter")
    question = "Press ENTER or type command to continue"

    # Scenario: The hit-enter line starts on the chrome edge. The listing lines and the question start on col 1, col 0 stays blank, and the bar cursor stands right after the question.
    # The question starts on col 1 at every size, col 0 stays a blank mark
    # column, and the message lines above start on col 1 as well.
    [[24, 80], [36, 120], [48, 160]].each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      f = draw(state_with("one\ntwo"), rows, cols)
      t.assert_equal([" " + question, " ", "P"], [f.row_text(rows - 1).rstrip, f.cell(rows - 1, 0).char, f.cell(rows - 1, 1).char], "#{cols} columns: the question starts on col 1, col 0 holds no text")
      t.assert_equal([D::Highlight::QUESTION, D::Highlight::QUESTION], [f.cell(rows - 1, 1).hl, f.cell(rows - 1, 1 + question.length - 1).hl], "#{cols} columns: the question is drawn in Question from col 1 to its last letter")
      t.assert_equal([rows - 1, 1 + question.length, :bar], [f.cursor_row, f.cursor_col, f.cursor_shape], "#{cols} columns: the bar cursor stands after the question")
    end

    t.finish
  end
end

AdaptersHitEnterTest.main if __FILE__ == $0
