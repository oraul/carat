require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The follow inside a filter (containers, requirement "The record filter
# keeps whole records of the log"): a line arriving while a filter is on is
# tested as it comes, a matching record appended and the others kept and
# hidden, a later line of a hidden record that matches showing the record
# whole, a line that arrives while the filter's task waits tested by the
# filter shown and then by the new one, and a followed view staying on its
# last row.
module EditorContainersLogFilterFollowTest
  ID = "0123456789ab"
  LABEL = "filter log view"

  # A test plugin that follows the logs of the container in a tab and
  # filters the buffer it stands on by its pattern.
  class Filterer < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?

    attr_accessor :pattern #: String

    #: () -> void
    def initialize
      @host = nil
      @pattern = ""
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "filterer", version: "1.0.0", api_version: "2.28",
        actions: { "plugin.filterer.filter" => "Filter the log", "plugin.filterer.follow" => "Follow the logs" },
        commands: {}, bindings: ["keymap.normal <leader>zq plugin.filterer.filter", "keymap.normal <leader>zl plugin.filterer.follow"],
        events: [], options: [], option_types: {}, filetypes: []
      )
    end

    #: (Carat::PluginApi::Host) -> void
    def activate(host)
      @host = host
    end

    #: (String, Carat::PluginApi::Context) -> void
    def on_action(name, context)
      host = @host
      return if host.nil?
      if name == "plugin.filterer.follow"
        host.follow_container_logs(ID, "tab")
      else
        host.filter_container_logs(context.buffer, @pattern)
      end
      nil
    end
  end

  # The log of seven lines: an INFO line, an error with two trace lines, a
  # WARN line, an INFO line with a detail line after it.
  #: () -> Array[String]
  def self.lines
    ["INFO boot ok", "ERROR boom 0b7e", "  at app/a.rb:1", "  at app/b.rb:2", "WARN slow", "INFO again", "  detail 0b7e4d19"]
  end

  # An 80x24 editor with the filterer, the logs of the container open in a
  # tab holding the seven lines and then the extra lines of the count.
  #: (Filterer, Integer) -> Carat::Doubles::EditorHarness
  def self.session(filterer, extra)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 24, cols: 80, plugins: [filterer])
    h.open("a.txt")
    h.containers.add(ID, "web", "nginx:1", "running")
    h.containers.stream_logs(ID)
    h.type(" zl")
    h.wait
    all = lines
    i = 0
    while i < all.length
      h.containers.push_line(ID, all[i])
      i += 1
    end
    i = 0
    while i < extra
      h.containers.push_line(ID, "INFO filler #{i}")
      i += 1
    end
    h.wait
    h
  end

  # How many tasks the port holds that filter a log view.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.filters(h)
    list = h.tasks.running
    held = 0
    i = 0
    while i < list.length
      held += 1 if list[i].task_label == LABEL
      i += 1
    end
    held
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_filter_follow")

    # Scenario "A line arriving is tested by the filter": the rows of the
    # page grow with the records that hold the text and with nothing else.
    f = Filterer.new
    f.pattern = "0b7e"
    h = session(f, 0)
    h.type(" zq")
    h.wait
    page = h.assembly.logs.page_of(h.buffer.id)
    t.assert_equal(5, h.buffer.line_count, "the filter shows 5 rows of the 7 lines")
    h.containers.push_line(ID, "ERROR again 0b7e")
    h.wait
    t.assert_equal(["INFO again", "  detail 0b7e4d19", "ERROR again 0b7e"], h.buffer.lines[3, 3], "a record that starts with the text is appended")
    h.containers.push_line(ID, "  trace one")
    h.wait
    t.assert_equal("  trace one", h.buffer.lines.last, "a line of the record shown joins it")
    h.containers.push_line(ID, "WARN other")
    h.containers.push_line(ID, "INFO more")
    h.wait
    t.assert_equal([7, 11], [h.buffer.line_count, page.source_count], "a record that does not hold the text is kept and hidden")
    h.containers.push_line(ID, "  late 0b7e")
    h.wait
    t.assert_equal(["INFO more", "  late 0b7e"], h.buffer.lines[7, 2], "a later line that holds the text shows its record whole")
    h.containers.push_line(ID, "  tail")
    h.wait
    t.assert_equal([10, 13, 10], [h.buffer.line_count, page.source_count, page.shown_count], "the line after it joins the record, the page keeping every line")

    # A followed view stays on its last row, with a hidden line or a shown.
    h.type("G")
    changes = h.buffer.changes
    h.containers.push_line(ID, "INFO hidden")
    h.wait
    t.assert_equal(changes, h.buffer.changes, "a hidden line makes no change of the buffer")
    t.assert_equal([h.buffer.line_count - 1, "  tail"], [h.cursor[0], h.lines[h.cursor[0]]], "a hidden line moves nothing and the cursor stays on the last row")
    h.containers.push_line(ID, "ERROR shown 0b7e")
    h.wait
    t.assert_equal(changes + 1, h.buffer.changes, "a line shown is one change, whatever its rows")
    t.assert_equal([h.buffer.line_count - 1, "ERROR shown 0b7e"], [h.cursor[0], h.lines[h.cursor[0]]], "a line shown is followed")

    # A line that arrives while the task waits is tested by the filter shown
    # first, and by the new one when the task ends.
    f = Filterer.new
    h = session(f, 0)
    requests = h.assembly.container_requests
    requests.filter_container_logs("filterer", h.buffer.id, "late")
    h.redraw
    h.containers.push_line(ID, "INFO late one")
    h.containers.push_line(ID, "INFO nothing")
    h.redraw
    t.assert_equal(9, h.buffer.line_count, "a line arriving while the task waits is shown by the filter shown, none")
    h.wait
    t.assert_equal(["INFO late one"], h.buffer.lines, "the task's end shows only the records that hold the text")
    page = h.assembly.logs.page_of(h.buffer.id)
    t.assert_equal([1, 9], [page.shown_count, page.source_count], "the page keeps every line")

    t.finish
  end
end

EditorContainersLogFilterFollowTest.main if __FILE__ == $0
