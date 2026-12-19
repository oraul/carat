require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The open keys in the docs of a container's log tab (containers,
# requirement "The dock lists the open keys"): the dock the ? key opens lists
# enter and gF with their short label at every size, none cut and gF not
# folded into a prefix, the row of docs/actions.md names both keys, and the
# head row's keys name enter open, with a filter on or none.
module EditorContainersLogOpenDockTest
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
    t = Carat::Testing.new("editor_containers_log_open_dock")

    # Scenario "The dock lists the open keys": enter and gF with the label
    # Open file:line, none cut and no prefix standing for gF, at every size.
    [[24, 80], [36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i)
      h.type("?")
      text = text_of(h)
      t.assert_equal([true, true], [text.include?("⏎  Open file:line"), text.include?("gF  Open file:line")], "the dock of the log tab lists enter and gF at #{size[1]} columns")
      t.assert_equal([true, false, false], [floats_titled(h), text.include?("+logs"), text.include?("…")], "no label is cut and no prefix stands for gF at #{size[1]} columns")
    end

    # The row of docs/actions.md names both keys and what a refusal says.
    actions = line_with("docs/actions.md", "| `logs.open` |")
    t.assert_equal([true, true, true, true], [actions.include?("`<CR>`"), actions.include?("`gF`"), actions.include?("no file:line on this line"), actions.include?("not in this project")], "the row of logs.open names its keys and its refusals")

    # Scenario "The head row names the open key": enter open stands before
    # ? keys while no filter is on, and in the filter's keys while one is,
    # at every size.
    [[24, 80], [36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i)
      left = " shop-api-1  running  following"
      t.assert_equal(head_text(left, "& filter  / search  ]e error  ⏎ open  ? keys", size[1].to_i), h.row(1), "the head row's keys name enter open at #{size[1]} columns")
      h.type("&first<CR>")
      h.wait
      row = h.row(1)
      t.assert_equal([true, true], [row.include?("⏎ open  ? keys"), row.rstrip.length == size[1].to_i - 1], "the filter's keys name enter open at #{size[1]} columns")
    end

    t.finish
  end
end

EditorContainersLogOpenDockTest.main if __FILE__ == $0
