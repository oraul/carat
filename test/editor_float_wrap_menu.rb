require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A float opened with wrap paints every row in NormalFloat: it has no
# menu row, bar, or mark. So style_float refuses a selected row on it
# instead of drawing no highlight and no error: -1 and spans are kept.
# Scenario: A wrapping float refuses a selected row.
# Scenario: A wrapping float keeps its spans.
# Scenario: A float without wrap keeps its selected row.
module EditorFloatWrapMenuTest
  D = Carat::Domain
  API = Carat::PluginApi
  REFUSAL = "A wrapping float takes no selected row: -1 for none"

  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.default(files, 12, 40)
    h.open("a.txt")
    h
  end

  #: (Carat::Doubles::EditorHarness, bool) -> Integer
  def self.open(h, wrap)
    options = API::FloatOptions.new(anchor: "editor", row: 2, col: 4, height: 3, width: 12, border: true, title: "", z: 50, enter: false, wrap: wrap)
    response = h.assembly.window_requests.open_float("test", options, ["  alpha", "  beta", "  gamma"])
    h.redraw
    response.window
  end

  #: (Array[Integer]) -> Array[Integer]
  def self.ints(values)
    out = []
    values.each { |v| out << v.to_i }
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_float_wrap_menu")
    match = D::Highlight::POPUP_MENU_MATCH

    # Scenario: A wrapping float refuses a selected row.
    # Scenario: A wrapping float takes no menu row.
    h = editor
    id = open(h, true)
    float = h.state.tab.floats.at(0)
    count = float.style_count
    refused = h.assembly.window_requests.style_float("test", id, 1, ints([]))
    t.assert_equal([false, REFUSAL, -1, count], [refused.ok, refused.message, float.selected, float.style_count], "A wrapping float refuses a selected row and keeps its style")

    # Scenario: A wrapping float keeps its spans.
    styled = h.assembly.window_requests.style_float("test", id, -1, ints([0, 2, 5, match]))
    t.assert_equal([true, -1, count + 1], [styled.ok, float.selected, float.style_count], "A wrapping float takes -1 and spans")

    # Scenario: A float without wrap keeps its selected row.
    h = editor
    id = open(h, false)
    float = h.state.tab.floats.at(0)
    kept = h.assembly.window_requests.style_float("test", id, 1, ints([]))
    t.assert_equal([true, 1], [kept.ok, float.selected], "A float without wrap takes a selected row as before")

    t.finish
  end
end

EditorFloatWrapMenuTest.main if __FILE__ == $0
