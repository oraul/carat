require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The log filter request, API 2.28 (plugin-host, requirement "A plugin
# filters a container's log by record"): filter_container_logs(buffer,
# pattern) stores the pattern on the page of the plugin's log buffer and
# answers at once, the rows staying those of before until the host's task
# ends; a buffer that is no log of the plugin, a pattern over 256 bytes, and
# a plugin that is not enabled are refused with a message.
module PluginsContainerLogFilterTest
  ID = "0123456789ab"

  # A test plugin that asks the host to filter the buffer its action names
  # with the pattern its option names, and records each response.
  class Filterer < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?
    # @rbs @responses: Array[String]

    attr_reader :responses #: Array[String]
    attr_accessor :pattern #: String
    attr_accessor :target #: Integer

    #: () -> void
    def initialize
      @host = nil
      @responses = []
      @pattern = "boom"
      @target = 0
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "filterer", version: "1.0.0", api_version: "2.28",
        actions: { "plugin.filterer.here" => "Filter the current buffer", "plugin.filterer.there" => "Filter the buffer set", "plugin.filterer.follow" => "Follow the logs" },
        commands: {}, bindings: ["keymap.normal <leader>zf plugin.filterer.here", "keymap.normal <leader>zt plugin.filterer.there", "keymap.normal <leader>zl plugin.filterer.follow"],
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
        return
      end
      buffer = name == "plugin.filterer.here" ? context.buffer : @target
      response = host.filter_container_logs(buffer, @pattern)
      @responses << (response.ok ? "ok" : "failed #{response.message}")
      nil
    end
  end

  # An editor of 24 by 80 over a.txt with a filterer that follows the
  # logs of one container in a tab, holding three lines.
  #: (Filterer) -> Carat::Doubles::EditorHarness
  def self.session(filterer)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 24, cols: 80, plugins: [filterer])
    h.open("a.txt")
    filterer.target = h.buffer.id
    h.containers.add(ID, "web", "nginx:1", "running")
    h.containers.stream_logs(ID)
    h.type(" zl")
    h.wait
    h.containers.push_line(ID, "INFO boot")
    h.containers.push_line(ID, "ERROR boom")
    h.containers.push_line(ID, "  at a.rb:1")
    h.wait
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_container_log_filter")

    # Scenario "The API is 2.28": the version that gives the filter request,
    # and a plugin of 2.27 is still accepted.
    t.assert_equal(["2.28", 28], [Carat::PluginApi::VERSION, Carat::PluginApi::MINOR], "the plugin API is 2.28")

    # Scenario "A filter request only stores the pattern": the response is
    # ok at once and the rows are those of before; the page holds the text
    # the host will show.
    filterer = Filterer.new
    h = session(filterer)
    before = h.buffer.lines.dup
    page = h.assembly.logs.page_of(h.buffer.id)
    h.type(" zf")
    t.assert_equal(["ok", "boom", before], [filterer.responses[0].to_s, page.wanted, h.buffer.lines], "a request of the log buffer answers ok, stores the text, and leaves the rows")
    t.assert_equal("", page.filter, "the page shows no filter until the host's task ends")

    # Rows are [label, [action, target buffer, pattern], the response].
    t.cases([
      ["a buffer that is no log of the plugin is refused", ["there", "file", "x"], "failed No log buffer"],
      ["a buffer that does not exist is refused", ["there", "none", "x"], "failed No log buffer 987654"],
      ["a text over 256 bytes is refused", ["here", "log", "y" * 257], "failed The filter is at most 256 bytes"],
      ["a text of 256 bytes is taken", ["here", "log", "y" * 256], "ok"],
      ["an empty text is taken and clears the filter", ["here", "log", ""], "ok"]
    ]) do |row|
      f = Filterer.new
      f.pattern = row[2].to_s
      e = session(f)
      f.target = 987_654 if row[1].to_s == "none"
      e.type(row[0].to_s == "here" ? " zf" : " zt")
      said = f.responses[0].to_s
      row[1].to_s == "file" ? said[0, 20].to_s : said
    end

    t.finish
  end
end

PluginsContainerLogFilterTest.main if __FILE__ == $0
