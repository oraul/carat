require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module EditorSlotsCloseTest
  ROOT = "/home/ada/proj"

  # An editor on a.md in /home/ada/proj with the registry's plugins.
  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("a.md", "alpha\n")
    config = Carat::Doubles::FixedConfig.with("option.icons ascii\nplugin.explorer.width 30\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: Carat::Plugins::Registry.all)
    h.open("a.md")
    h
  end

  # The tab pages left, whether the explorer's buffer is gone from the
  # list, and the name the current window shows, after the keys.
  #: (String) -> Array[untyped] # the rows read are mixed
  def self.after(keys)
    h = editor
    h.type(keys)
    name = h.state.window.buffer.display_name
    [h.state.tabs.tab_count, h.assembly.buffers.scratch_for("explorer", "explorer").nil?, name.nil? ? "" : name]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_slots_close")

    # Scenario: Closing the last window of a tab page lets go of a hidden sidebar's view.
    # Closing the last window of a tab page whose explorer is hidden lets
    # go of the explorer's view as closing the page does: rows are
    # [label, keys, [tab pages, explorer gone, current window]].
    t.table([
      ["the explorer stays listed while its tab page is open", ":tabnew<CR> e ls", [2, false, ""]],
      [":tabclose lets go of the hidden explorer", ":tabnew<CR> e ls:tabclose<CR>", [1, true, "a.md"]],
      [":q on the only window of the tab page lets go of it too", ":tabnew<CR> e ls:q<CR>", [1, true, "a.md"]],
      [":close on the only window of the tab page lets go of it too", ":tabnew<CR> e ls:close<CR>", [1, true, "a.md"]]
    ]) do |input|
      after(input.to_s)
    end

    t.finish
  end
end

EditorSlotsCloseTest.main if __FILE__ == $0
