require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The filter keys in the docs of a container's log tab (containers,
# requirement "The dock lists the filter keys"): the dock the ? key opens
# lists & and Esc with their short labels at every size, none cut, each key
# has its row of docs/actions.md, and docs/design.md's rows text names the
# filter readout of the head row.
module EditorContainersLogFilterDockTest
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
    t = Carat::Testing.new("editor_containers_log_filter_dock")

    # Scenario "The dock lists the filter keys": & and Esc with their labels
    # in the dock of the log tab, none cut at any size.
    [[24, 80], [36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i)
      h.type("?")
      text = text_of(h)
      t.assert_equal([true, true, true, false], [text.include?("&  Filter"), text.include?("<Esc>  Clear"), floats_titled(h), text.include?("…")], "the dock of the log tab lists & and Esc at #{size[1]} columns, none cut")
    end

    # Each key has its row of docs/actions.md.
    actions = line_with("docs/actions.md", "| `logs.filter` |")
    t.assert_equal([true, true], [actions.include?("`&`"), actions.include?("record filter")], "the row of logs.filter names its key and the filter")
    actions = line_with("docs/actions.md", "| `logs.clear` |")
    t.assert_equal([true, true], [actions.include?("`<Esc>`"), actions.include?("clear the page's filter")], "the row of logs.clear names its key and what it clears")

    # The rows text of docs/design.md names the readout the head row shows.
    design = line_with("docs/design.md", "A log tab: its head row on row 1")
    t.assert_equal(true, design.include?("the state and following / paused · N new dim, the filter readout (& 0b7e4d19  11/38), and the keys right-aligned to cols - 2"), "docs/design.md names the filter readout of the head row")

    t.finish
  end
end

EditorContainersLogFilterDockTest.main if __FILE__ == $0
