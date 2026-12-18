require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A filter the search budget stopped (containers, requirement "The record
# filter keeps whole records of the log"): the page stays as it was, the
# text is given up, and the last search is the filter the page shows again,
# its pattern, or hidden when the page shows no filter, so the tint, n and
# N, and the count never follow a pattern whose records are not on screen.
module EditorContainersLogStoppedSearchTest
  ID = "0123456789ab"
  LONG = 256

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

  # An 80x24 editor with the filterer, the logs of the container open in a
  # tab holding 500 lines of 4096 bytes, which the budget cannot test a text
  # of 256 bytes against.
  #: (Filterer) -> Carat::Doubles::EditorHarness
  def self.session(filterer)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 24, cols: 80, plugins: [filterer])
    h.open("a.txt")
    h.containers.add(ID, "web", "nginx:1", "running")
    h.containers.stream_logs(ID)
    h.type(" zl")
    h.wait
    i = 0
    while i < 500
      h.containers.push_line(ID, "INFO " + "a" * 4090)
      i += 1
    end
    h.wait
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_stopped_search")

    # Scenario "A stopped filter leaves the last search at the shown filter":
    # a text the budget cannot pay for, asked over a filter the page shows,
    # leaves that filter the last search, its matches shown.
    f = Filterer.new
    f.pattern = "aaa"
    h = session(f)
    page = h.assembly.logs.page_of(h.buffer.id)
    h.type(" zq")
    h.wait
    last = h.assembly.last_search
    t.assert_equal(["aaa", "aaa", true], [page.filter, last.pattern, last.shown], "a filter taken is the last search")
    f.pattern = "x" * LONG
    h.type(" zq")
    h.wait
    t.assert_equal([true, "aaa", "aaa", "aaa", true], [h.message_row.include?("E363: search stopped"), page.filter, page.wanted, last.pattern, last.shown], "a text the budget stopped leaves the shown filter the last search")

    # The page shows no filter: the stopped text is no search shown.
    f = Filterer.new
    f.pattern = "x" * LONG
    h = session(f)
    page = h.assembly.logs.page_of(h.buffer.id)
    h.type(" zq")
    h.wait
    last = h.assembly.last_search
    t.assert_equal([true, "", false], [h.message_row.include?("E363: search stopped"), page.filter, last.shown], "a text the budget stopped over no filter shows no search")

    t.finish
  end
end

EditorContainersLogStoppedSearchTest.main if __FILE__ == $0
