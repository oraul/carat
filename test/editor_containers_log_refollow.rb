require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The follow again after a restart (containers, requirement "A restart
# follows the logs again once the follow ended"): when the follow job ended
# because the container stopped, a restart that goes well from the log tab
# starts the logs job again into the same tab, the page holding the new
# job's lines alone, the cursor on the last row, following; a restart that
# fails, or that finds the follow running, starts no job.
module EditorContainersLogRefollowTest
  ID = "0123456789ab"

  # An editor of rows by cols over plugin.rb with the containers plugin and
  # one container, its logs open in a tab holding a line, the cursor on it.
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

  # Lets every task end and the answers they cause arrive.
  #: (Carat::Doubles::EditorHarness) -> void
  def self.settle(h)
    h.wait
    h.wait
    h.wait
  end

  # The head row's text up to its keys: the name, the state, and the follow.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.head(h)
    h.row(1)[0, 33].rstrip
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_refollow")

    # Scenario "A restart after the follow ended follows again into the same tab"
    # (the job ended with the container, r restarts it, the tool replays the
    # history and goes on, and the page holds those lines alone, the cursor on
    # the last row, the head row following).
    [[24, 80], [36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i)
      h.containers.finish_logs(ID, 0)
      h.wait
      t.assert_equal([" shop-api-1  running  ended", ["first", "[logs ended: status 0]"]], [head(h), h.buffer.lines], "the follow ended and the page holds the end at #{size[1]} columns")
      id = h.buffer.id
      tabs = h.tab_count
      buffers = h.assembly.buffers.count
      h.type("r")
      settle(h)
      t.assert_equal(["list", "logs #{ID}", "restart #{ID}", "logs #{ID}", "list"], h.containers.calls, "the logs are asked again once the restart went well at #{size[1]} columns")
      t.assert_equal([id, tabs, buffers], [h.buffer.id, h.tab_count, h.assembly.buffers.count], "the same buffer and tab show the new job at #{size[1]} columns")
      h.containers.push_line(ID, "first")
      h.containers.push_line(ID, "booted")
      h.wait
      t.assert_equal([" shop-api-1  running  following", ["first", "booted"]], [head(h), h.buffer.lines], "the page holds the new job's lines alone, the head row following at #{size[1]} columns")
      t.assert_equal(1, h.cursor[0], "the cursor is on the last row at #{size[1]} columns")
    end

    # Scenario "A failed restart starts no job": the page and the end stay.
    h = opened(24, 80)
    h.containers.finish_logs(ID, 0)
    h.wait
    h.containers.fail_with("the tool failed")
    h.type("r")
    settle(h)
    t.assert_equal([" shop-api-1  running  ended", ["first", "[logs ended: status 0]"], ["list", "logs #{ID}", "restart #{ID}"]], [head(h), h.buffer.lines, h.containers.calls], "a failed restart leaves the page and the end and asks no logs")

    # Scenario "A restart while the follow runs starts no job": the job
    # goes on and the page keeps its lines.
    h = opened(24, 80)
    h.type("r")
    settle(h)
    t.assert_equal([" shop-api-1  running  following", ["first"], ["list", "logs #{ID}", "restart #{ID}", "list"]], [head(h), h.buffer.lines, h.containers.calls], "a restart finding the follow running asks the port for no new logs")

    t.finish
  end
end

EditorContainersLogRefollowTest.main if __FILE__ == $0
