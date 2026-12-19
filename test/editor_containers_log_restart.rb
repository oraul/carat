require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The restart key of a container's log tab (containers, requirement "The
# restart key restarts the container from its log"): r asks the host to
# restart the tab's container, as r on its row of the panel does; the head
# row's state reads restarting… with a dim … until the task ends, then the
# state the listing gives, and the message row shows the result as the panel
# does; a failed or refused restart leaves the page and the follow as they
# were; outside the log tab r keeps its meaning.
module EditorContainersLogRestartTest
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

  # The highlight of the cell of row 1 at the column, less the Sidebar
  # layer the head lifts every cell by.
  #: (Carat::Doubles::EditorHarness, Integer) -> Integer
  def self.tone(h, col)
    h.frame.cell(1, col).hl - Carat::Domain::Highlight::SIDEBAR_LAYER
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_restart")
    hl = Carat::Domain::Highlight

    # Scenario "r restarts the container of the log tab": the port is asked
    # for the tab's container, the head row reads restarting… while the task
    # runs, the word in its tone and the … dim, and when it ends the list is
    # read again, the head reads the state it gives, and the message row
    # says the restart is done.
    [[24, 80], [36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i)
      h.containers.hold
      h.type("r")
      h.wait
      t.assert_equal(["list", "logs #{ID}", "restart #{ID}"], h.containers.calls, "r asks the port to restart the container of the tab at #{size[1]} columns")
      t.assert_equal(" shop-api-1  restarting…  following", h.row(1)[0, 35], "the head row reads restarting… at #{size[1]} columns")
      h.containers.release
      settle(h)
      t.assert_equal(["list", "logs #{ID}", "restart #{ID}", "list"], h.containers.calls, "the list is read again when the restart ends at #{size[1]} columns")
      t.assert_equal([" shop-api-1  running  following", "containers: restart shop-api-1: done"], [h.row(1)[0, 31], h.message], "the head row reads the listed state and the message row the result at #{size[1]} columns")
    end

    h = opened(36, 120)
    h.containers.hold
    h.type("r")
    h.wait
    t.assert_equal([hl::MESSAGE_WARNING, hl::MESSAGE_WARNING, hl::SIDEBAR_BRANCH, 0, hl::SIDEBAR_BRANCH], [tone(h, 13), tone(h, 22), tone(h, 23), tone(h, 24), tone(h, 26)], "restarting is yellow, its ellipsis dim, the gap after it plain")

    # A line arriving while the restart runs leaves the word, and the page
    # takes the line.
    h.containers.push_line(ID, "second")
    h.wait
    t.assert_equal([" shop-api-1  restarting…  following", true], [h.row(1)[0, 35], h.row(3).include?("second")], "a line arriving keeps the word and joins the page")

    # A second r while the restart runs asks the port nothing more.
    h.type("r")
    h.wait
    t.assert_equal(["list", "logs #{ID}", "restart #{ID}"], h.containers.calls, "r while the restart runs asks the port nothing more")

    # Scenario "A failed restart leaves the log as it was": the tool's
    # reason is the message, in the panel's words, the head row reads its
    # state and following again, and the page keeps its line.
    h = opened(24, 80)
    h.containers.fail_with("the tool failed")
    h.containers.hold
    h.type("r")
    h.wait
    h.containers.release
    settle(h)
    t.assert_equal([" shop-api-1  running  following", "containers: restart shop-api-1: the tool failed", true], [h.row(1)[0, 31], h.message, h.row(2).include?("first")], "a failed restart shows the tool's reason and leaves the page and the follow")

    # A restart the port refuses shows no word and the reason.
    h = opened(24, 80)
    h.containers.refuse_with("no container tool was found")
    h.type("r")
    h.wait
    t.assert_equal([" shop-api-1  running  following", true], [h.row(1)[0, 31], h.message.include?("no container tool was found")], "a refused restart leaves the head row as it was and says why")

    # Scenario "Outside the log tab r keeps its meaning": r in a file asks
    # the port nothing.
    h = opened(24, 80)
    h.type("gT")
    h.type("rx")
    h.wait
    t.assert_equal(["list", "logs #{ID}"], h.containers.calls, "r in a file does not restart a container")

    t.finish
  end
end

EditorContainersLogRestartTest.main if __FILE__ == $0
