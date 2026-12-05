require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module UseCasesPluginFloatsTest
  API = Carat::PluginApi

  # A 12 by 40 editor on "a.txt".
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    h = Carat::Doubles::EditorHarness.default(files, 12, 40)
    h.open("a.txt")
    h
  end

  # Opens a float as the plugin "test", entered or not; answers the
  # window id.
  def self.open(h, enter)
    options = API::FloatOptions.new(anchor: "editor", row: 2, col: 4, height: 2, width: 10, border: true, title: "", z: 50, enter: enter)
    h.plugins.window_requests.open_float("test", options, ["alpha", "beta"]).window
  end

  # The window id of the plugin's unlisted float the request helper finds
  # for the plugin and id, -1 for none.
  def self.found(h, name, id)
    float = h.plugins.window_requests.unlisted_float(name, id)
    float.nil? ? -1 : float.window.id
  end

  def self.main
    t = Carat::Testing.new("use_cases_plugin_floats")

    # Scenario: A plugin's unlisted float is resolved once (the float
    # tasks of the plugin-ui-tokens sprint task). One helper answers the
    # float for set_float_lines and style_float.
    h = editor
    id = open(h, false)
    t.assert_equal([id, -1, -1, -1, -1], [found(h, "test", id), found(h, "test", 0), found(h, "other", id), found(h, "test", 999), found(h, "test", 1)], "the helper finds the plugin's own float, and neither the layout window that is current, another plugin's float, an unknown id, nor a layout window")
    h = editor
    entered = open(h, true)
    t.assert_equal([entered, entered], [found(h, "test", 0), found(h, "test", entered)], "the current window, 0, is the float when it is the one entered")

    # A float switched to a buffer of the list is not an unlisted float.
    h = editor
    h.plugins.window_requests.open_scratch("test", "notes", "left", 20, ["scratch"], nil)
    scratch = h.assembly.buffers.scratch_for("test", "notes")
    id = open(h, true)
    h.assembly.buffers.load(scratch)
    t.assert_equal(-1, found(h, "test", id), "a float switched to a buffer of the list is not found")
    t.finish
  end
end

UseCasesPluginFloatsTest.main if __FILE__ == $0
