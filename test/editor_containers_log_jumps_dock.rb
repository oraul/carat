require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The jump keys in the docs of a container's log tab (containers,
# requirement "The dock lists the level jumps"): the dock the ? key opens
# lists ]e, [e, ]w, and [w with their short labels at every size, none cut
# and none folded into a prefix, each key has its row of docs/actions.md,
# and the head row's keys name ]e error while no filter is on.
module EditorContainersLogJumpsDockTest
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
    t = Carat::Testing.new("editor_containers_log_jumps_dock")

    # Scenario "The dock lists the level jumps": the four keys with their
    # labels in the dock of the log tab, none cut and no prefix standing for
    # them, at every size.
    [[24, 80], [36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i)
      h.type("?")
      text = text_of(h)
      t.assert_equal([true, true, true, true], [text.include?("]e  Next error"), text.include?("[e  Previous error"), text.include?("]w  Next warning"), text.include?("[w  Previous warning")], "the dock of the log tab lists the four jumps at #{size[1]} columns")
      t.assert_equal([true, false, false], [floats_titled(h), text.include?("+logs"), text.include?("…")], "no label is cut and no prefix stands for the jumps at #{size[1]} columns")
    end

    # Each key has its row of docs/actions.md.
    [["logs.next_error", "`]e`", "no more errors"], ["logs.previous_error", "`[e`", "previous"], ["logs.next_warning", "`]w`", "no more warnings"], ["logs.previous_warning", "`[w`", "toward the start"]].each do |row|
      actions = line_with("docs/actions.md", "| `" + row[0].to_s + "` |")
      t.assert_equal([true, true], [actions.include?(row[1].to_s), actions.include?(row[2].to_s)], "the row of #{row[0]} names its key and what it says")
    end

    # Scenario "The head row names the jump": the strip of the head row
    # holds ]e error while no filter is on, at every size.
    [[24, 80], [36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i)
      row = h.row(1)
      t.assert_equal([true, true], [row.include?("& filter  / search  ]e error  ⏎ open  ? keys"), row.rstrip.length == size[1].to_i - 1], "the head row's keys name ]e error at #{size[1]} columns")
    end

    t.finish
  end
end

EditorContainersLogJumpsDockTest.main if __FILE__ == $0
