require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# plugin.containers.logs split opens a container's logs in a full-height
# right edge slot min(floor((cols - 1)/2), cols - 47) columns wide (33 at
# 80, 59 at 120, 79 at 160), so the code window keeps at least 46 cells; the
# buffer is titled after the container and has no tab; the panel stays in
# its slot. A positive option.layout.right_width still sets the width.
module EditorContainersLogSplitTest
  ID = "0123456789ab"

  # An editor of rows by cols over plugin.rb with the containers plugin set
  # to split, one container whose logs stay open, and the panel open.
  #: (Carat::Domain::Config, Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.editor(config, rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h
  end

  # What the split shows at a size: the buffer's title and whether it has a
  # tab, the right window's width, the code window's, and whether the right
  # window ends on the last row of the code area, as a full-height slot
  # does, the panel's rows beside it.
  #: (Integer, Integer) -> String
  def self.shown(rows, cols)
    h = editor(Carat::Doubles::FixedConfig.with_user("plugin.containers.logs split\n"), rows, cols)
    h.type("L")
    h.wait
    out = h.windows
    code = out[0]
    logs = out[out.length - 1]
    [h.buffer.title, h.buffer.tabless?.to_s, logs[3].to_s, code[3].to_s, (logs[0].to_i + logs[2].to_i == rows - 2).to_s].join("|")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_split")

    # Scenario "The split place opens a right edge slot": the logs in a
    # slot of min(floor((cols - 1)/2), cols - 47) columns at each size, the
    # code window left with 46, 60, and 80 cells, the slot as tall as it.
    t.table([
      ["80x24 opens 33 columns and leaves 46", [24, 80], "shop-api-1|true|33|46|true"],
      ["120x36 opens 59 columns and leaves 60", [36, 120], "shop-api-1|true|59|60|true"],
      ["160x48 opens 79 columns and leaves 80", [48, 160], "shop-api-1|true|79|80|true"]
    ]) do |size|
      shown(size[0].to_i, size[1].to_i)
    end

    # The panel stays, since the split is not a tab.
    h = editor(Carat::Doubles::FixedConfig.with_user("plugin.containers.logs split\n"), 36, 120)
    h.type("L")
    h.wait
    t.assert_equal(3, h.window_count, "the file, the panel, and the split are three windows")

    # A positive right width of the layout still sets the width.
    h = editor(Carat::Doubles::FixedConfig.with_user("plugin.containers.logs split\noption.layout.right_width 40\n"), 36, 120)
    h.type("L")
    h.wait
    out = h.windows
    t.assert_equal(40, out[out.length - 1][3], "option.layout.right_width 40 sets the split's width")

    t.finish
  end
end

EditorContainersLogSplitTest.main if __FILE__ == $0
