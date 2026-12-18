require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A visual selection is calm (Glass warm): while one exists, charwise,
# linewise, or blockwise, no row takes the cursor line's layer, so the
# cursor's number is not bright and, at 16 colors, nothing is underlined by
# the cursor line, and no indent guide is drawn on a selected cell; the
# guides outside the selection stay, and leaving the mode brings the cursor
# line and the guides back on the next frame.
module AdaptersVisualCalmTest
  D = Carat::Domain
  H = Carat::Domain::Highlight
  UI = Carat::Domain::PluginUi.new
  CACHE = Carat::Domain::LineCache.new
  LISTED = Carat::Domain::BufferList.new(tabs: Carat::Domain::TabList.new(window: Carat::Domain::Window.new(buffer: Carat::Domain::Buffer.new(lines: [""], path: nil, line_ending: "\n"))))
  ARRANGE = Carat::UseCases::ArrangeView.new(logs: Carat::Domain::ContainerListener::LogViews.new, cache: CACHE, buffers: LISTED)
  P = Carat::Adapters::FramePresenter.new(logs: Carat::Domain::ContainerListener::LogViews.new, input: Carat::Domain::InputState.new, plugin_ui: UI, cache: CACHE, last_search: Carat::Domain::LastSearch.new, search_prompt: Carat::Domain::SearchPrompt.new, palette: Carat::Domain::Palette.new, start_screen: Carat::Domain::StartScreen.new, status_bar: Carat::Adapters::StatusBar.new(plugin_ui: UI, slots: Carat::Domain::StatusSlots.new), tab_bar: Carat::Adapters::TabBar.new(buffers: LISTED), winbar: Carat::Adapters::Winbar.new(symbols: Carat::Domain::SymbolRequest.new), float_painter: Carat::Adapters::FloatPainter.new(cache: CACHE, notices: Carat::Domain::Notices.new(message_history: Carat::Domain::MessageHistory.new)))

  ROWS = 10
  COLS = 20
  NESTED = ["x", "  a", "    b", "    c", "    d", "  e", "f"]

  # A file window over the lines with numbers, the cursor line, and the
  # guides on, tabstop 4, shiftwidth 2, the cursor at row 3 column 4.
  #: () -> Carat::Domain::EditorState
  def self.state_for
    buffer = D::Buffer.new(lines: NESTED, path: "a.txt", line_ending: "\n")
    options = D::Options.new
    options.tabstop = 4
    options.shiftwidth = 2
    options.indentguides = true
    options.cursorline = true
    options.number = true
    options.breadcrumbs = "never"
    state = D::EditorState.new(message_history: D::MessageHistory.new, tabs: D::TabList.new(window: D::Window.new(buffer: buffer)), options: options)
    state.cursor.move_to(3, 4)
    state
  end

  #: (Carat::Domain::EditorState) -> Carat::Domain::Frame
  def self.draw(state)
    state.resize(ROWS, COLS)
    ARRANGE.call(state)
    P.call(state)
  end

  # Puts the state in a visual mode with the anchor at row 2, column 4 and
  # the cursor at row 3, column 4.
  #: (Carat::Domain::EditorState, Symbol) -> void
  def self.select(state, mode)
    state.mode = mode
    state.window.anchor = D::Position.new(row: 2, col: 4)
    state.cursor.move_to(3, 4)
  end

  # Whether a row's cell takes the cursor line's layer.
  #: (Carat::Domain::Frame, Integer, Integer) -> bool
  def self.lit?(frame, row, col)
    frame.cell(row, col).hl >= H::CURSOR_LINE_LAYER
  end

  # How many cells of the row take the cursor line's layer.
  #: (Carat::Domain::Frame, Integer) -> Integer
  def self.lit_cells(frame, row)
    n = 0
    c = 0
    while c < COLS
      n += 1 if lit?(frame, row, c)
      c += 1
    end
    n
  end

  # The group of the row's line number.
  #: (Carat::Domain::Frame, Integer) -> Integer
  def self.number_group(frame, row)
    c = 0
    while c < 6
      code = frame.cell(row, c).code
      return frame.cell(row, c).hl if code >= 0x31 && code <= 0x39
      c += 1
    end
    -1
  end

  # How many cells of the row hold an indent guide's glyph, the dashed or
  # the solid one, whatever the group the selection gave the cell.
  #: (Carat::Domain::Frame, Integer) -> Integer
  def self.guide_cells(frame, row)
    n = 0
    c = 0
    while c < COLS
      code = frame.cell(row, c).code
      n += 1 if code == 0x250a || code == 0x2502
      c += 1
    end
    n
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_visual_calm")

    # Scenario: Normal mode draws the cursor line and the guides.
    s = state_for
    f = draw(s)
    t.assert_equal([true, H::CURSOR_LINE_NUMBER + H::CURSOR_LINE_LAYER, true], [lit_cells(f, 3) > 0, number_group(f, 3), guide_cells(f, 3) > 0], "outside a selection the cursor line is lit, its number bright, and its guides drawn")

    # Scenario: No cursor line inside a selection of any kind.
    # Scenario: No cursor line in a visual selection.
    t.table([
      ["a charwise selection draws no cursor line", "charwise", [0, 0, 0, H::LINE_NUMBER]],
      ["a linewise selection draws no cursor line", "linewise", [0, 0, 0, H::LINE_NUMBER]],
      ["a blockwise selection draws no cursor line", "blockwise", [0, 0, 0, H::LINE_NUMBER]]
    ]) do |name|
      mode = name == "charwise" ? D::Mode::VISUAL : (name == "linewise" ? D::Mode::VISUAL_LINE : D::Mode::VISUAL_BLOCK)
      v = state_for
      select(v, mode)
      g = draw(v)
      [lit_cells(g, 3), lit_cells(g, 2), lit_cells(g, 4), number_group(g, 3)]
    end

    # Scenario: No indent guide on a selected cell, the others stay.
    v = state_for
    select(v, D::Mode::VISUAL_LINE)
    g = draw(v)
    t.assert_equal([0, 0, true, true], [guide_cells(g, 2), guide_cells(g, 3), guide_cells(g, 4) > 0, guide_cells(g, 5) > 0], "no guide in the selected rows, the guides of the rows after them stay")
    v = state_for
    select(v, D::Mode::VISUAL)
    g = draw(v)
    t.assert_equal([2, 0], [guide_cells(g, 2), guide_cells(g, 3)], "a charwise selection draws no guide on its selected cells and keeps those before its first one")

    # Scenario: Leaving the mode brings the cursor line and the guides back.
    v = state_for
    select(v, D::Mode::VISUAL_LINE)
    draw(v)
    v.mode = D::Mode::NORMAL
    g = draw(v)
    t.assert_equal([true, H::CURSOR_LINE_NUMBER + H::CURSOR_LINE_LAYER, true, true], [lit_cells(g, 3) > 0, number_group(g, 3), guide_cells(g, 2) > 0, guide_cells(g, 3) > 0], "the next frame after the selection draws the cursor line, its bright number, and the guides again")

    t.finish
  end
end

AdaptersVisualCalmTest.main if __FILE__ == $0
