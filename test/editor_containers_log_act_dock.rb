require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The restart and copy keys in the docs of a container's log tab
# (containers, requirement "The dock lists the restart and copy keys"): the
# dock the ? key opens lists r and y with their short labels at every size,
# none cut, and the rows of docs/actions.md name both keys and what they say.
module EditorContainersLogActDockTest
  ID = "0123456789ab"

  # An editor of the size over plugin.rb with the containers plugin and one
  # container, its logs open in a tab with a line.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.opened(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    h.containers.push_line(ID, "first")
    h.wait
    h
  end

  # The text of row 1 with its keys right-aligned to cols - 2.
  #: (String, String, Integer) -> String
  def self.head_text(left, keys, cols)
    left + " " * (cols - 1 - left.length - keys.length) + keys
  end

  # The lines of the dock, the topmost float, joined by a newline, "" when
  # none shows.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.text_of(h)
    floats = h.state.tab.floats
    return "" if floats.count == 0
    floats.at(floats.count - 1).window.buffer.lines.join("\n")
  end

  # Whether the dock is the one of the container's log tab.
  #: (Carat::Doubles::EditorHarness) -> bool
  def self.floats_titled(h)
    floats = h.state.tab.floats
    return false if floats.count == 0
    floats.at(floats.count - 1).spec.title.to_s == "shop-api-1"
  end

  # The line of the file that holds the needle, "" for none.
  #: (String, String) -> String
  def self.line_with(path, needle)
    File.read(path).split("\n").each do |line|
      return line if line.include?(needle)
    end
    ""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_act_dock")

    # Scenario "The dock lists the restart and copy keys": r with the label
    # Restart and y with the label Copy record, none cut, at every size.
    [[24, 80], [36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i)
      h.type("?")
      text = text_of(h)
      t.assert_equal([true, true], [text.include?("r  Restart"), text.include?("y  Copy record")], "the dock of the log tab lists r and y at #{size[1]} columns")
      t.assert_equal([true, false, false], [floats_titled(h), text.include?("Restart container"), text.include?("…")], "the labels are the short ones and none is cut at #{size[1]} columns")
    end

    # The rows of docs/actions.md name the keys and what they say.
    restart = line_with("docs/actions.md", "| `logs.restart` |")
    t.assert_equal([true, true, true], [restart.include?("`r`"), restart.include?("restarting…"), restart.include?("containers: restart NAME: done")], "the row of logs.restart names its key, its head row, and its message")
    yank = line_with("docs/actions.md", "| `logs.yank` |")
    t.assert_equal([true, true, true], [yank.include?("`y`"), yank.include?("lines copied"), yank.include?("linewise")], "the row of logs.yank names its key, its message, and its kind")

    t.finish
  end
end

EditorContainersLogActDockTest.main if __FILE__ == $0
