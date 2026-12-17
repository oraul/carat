require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# side_width (plugin API 2.23): the width a sidebar opens at when a plugin
# asks for the default, clamp(cols - 87, 24, 36) over the screen's columns
# (docs/design.md section 8), the slot's size option winning.
module EditorSideWidthTest
  API = Carat::PluginApi

  # An editor on a.txt of the size, with configuration lines over the
  # defaults.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, lines)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    config = Carat::Doubles::FixedConfig.with(lines.to_s)
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [])
    h.open("a.txt")
    h.redraw
    h
  end

  # The answer of side_width for the side as [ok, number, message].
  #: (Carat::Doubles::EditorHarness, String) -> Array[untyped] # the rows read are mixed
  def self.asked(h, side)
    answer = h.assembly.window_requests.side_width("test", side)
    [answer.ok, answer.number, answer.message]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_side_width")

    # Scenario: A sidebar's width follows the screen.
    sizes = [[24, 80, 24], [36, 120, 33], [48, 160, 36]]
    sizes.each do |size|
      h = session(size[0], size[1], "")
      t.assert_equal([true, size[2], ""], asked(h, "left"), "the left sidebar is #{size[2]} cells at #{size[1]} columns")
      t.assert_equal([true, size[2], ""], asked(h, "right"), "the right sidebar is #{size[2]} cells at #{size[1]} columns")
    end

    # Scenario: The slot's size option wins.
    h = session(36, 120, "option.layout.left_width 28\n")
    t.assert_equal([[true, 28, ""], [true, 33, ""]], [asked(h, "left"), asked(h, "right")], "option.layout.left_width wins on the left and the right still follows the screen")

    # Scenario: The bottom slot and an unknown side fail.
    h = session(36, 120, "")
    t.assert_equal([[false, 0, "No side bottom: left or right"], [false, 0, "No side top: left or right"]], [asked(h, "bottom"), asked(h, "top")], "the bottom slot and an unknown side fail")

    # The rule itself, clamped at both ends.
    layout = Carat::Domain::Layout
    t.assert_equal([24, 24, 24, 25, 36, 36, 36], [0, 80, 111, 112, 123, 124, 300].map { |cols| layout.sidebar_width(cols) }, "clamp(cols - 87, 24, 36) over the columns")

    # The base host cannot answer, so a plugin keeps its own default.
    base = API::Host.new.side_width("left")
    t.assert_equal(false, base.ok, "the base host answers a failure")

    # Scenario: The plugin API is 2.21 (the scenario's name; it reads 2.26 now).
    t.assert_equal("2.26", API::VERSION, "the plugin API is 2.26")
    t.assert_equal(26, API::MINOR, "the plugin API's minor is 26")

    t.finish
  end
end

EditorSideWidthTest.main if __FILE__ == $0
