require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A container's logs open in a buffer tab: enter and L on a panel row show
# the logs in a tab named after the container (never its id, cleaned as
# safe text and at most 30 cells, no type icon), focused, and the panel
# closes. Under option.gt tabpages the tab is a tab page; gt and gT reach
# the tab as they reach a file's. An id the host never listed is named
# container.
module EditorContainersLogTabTest
  ID = "0123456789ab"
  OTHER = "ba9876543210"
  UNLISTED = "00ff00ff00ff"

  # A test plugin that follows the logs of a container the list never
  # held, in a tab.
  class Follower < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?

    #: () -> void
    def initialize
      @host = nil
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "follower", version: "1.0.0", api_version: "2.27",
        actions: { "plugin.follower.go" => "Follow an unlisted container" },
        commands: {}, bindings: ["keymap.normal <leader>zu plugin.follower.go"],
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
      host.follow_container_logs(UNLISTED, "tab")
    end
  end

  # An editor at 120x36 over plugin.rb with the containers plugin, two
  # containers whose logs stay open, and the panel open.
  #: (Carat::Domain::Config, String, String) -> Carat::Doubles::EditorHarness
  def self.editor(config, name, other)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 36, cols: 120, plugins: [Carat::Plugins::Containers::Plugin.new, Follower.new])
    h.open("plugin.rb")
    h.containers.add(ID, name, "registry.local/shop/api:2026.12.3", "running")
    h.containers.add(OTHER, other, "registry.local/shop/worker:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.containers.stream_logs(OTHER)
    h.type(" cc")
    h.wait
    h
  end

  # Every screen row, joined.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.drawn(h)
    out = +""
    r = 0
    while r < 36
      out << h.row(r)
      r += 1
    end
    out
  end

  # The buffer's name, whether it has no tab, the window count, and the
  # start of the tab row.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.shown(h)
    [h.buffer.title, h.buffer.tabless?.to_s, h.window_count.to_s, h.row(0)[0, 24].to_s]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_tab")
    defaults = Carat::Doubles::FixedConfig.defaults

    # Scenario "A log tab sits beside the file tabs": the tab row reads the
    # file's tab and the container's, the container's selected while its
    # logs are current.
    # Scenario "The logs open in a tab named after the container": enter and
    # L show the logs in a tab named after the container, focused, the tab
    # row reading the file's tab and the container's, the panel gone, and
    # the id nowhere on the screen.
    t.table([
      ["L opens the logs in a tab", "L", "shop-api-1|false|1| plugin.rb    shop-api-1|first|false"],
      ["enter opens the logs in a tab", "<CR>", "shop-api-1|false|1| plugin.rb    shop-api-1|first|false"]
    ]) do |keys|
      h = editor(defaults, "shop-api-1", "shop-worker-1")
      h.type(keys.to_s)
      h.wait
      h.containers.push_line(ID, "first")
      h.wait
      shown(h).join("|") + "|" + h.buffer.lines.join("/") + "|" + drawn(h).include?(ID).to_s
    end
    h = editor(defaults, "shop-api-1", "shop-worker-1")
    h.type("L")
    h.wait
    t.assert_equal(["shop-api-1", "false", "1", " plugin.rb    shop-api-1"], shown(h), "the logs are a tab named after the container, focused, alone in the tab page, after the file's tab, the panel closed")

    # gT and gt reach the log tab as they reach a file's.
    h.type("gT")
    t.assert_equal("plugin.rb", h.buffer.path.to_s, "gT goes to the file's tab")
    h.type("gt")
    t.assert_equal("shop-api-1", h.buffer.title, "gt comes back to the log tab")

    # The name is the container's, cleaned as safe text and cut to 30 cells.
    h = editor(defaults, "ev\e[31mil", "n")
    h.type("L")
    h.wait
    t.assert_equal("evil", h.buffer.title, "an escape sequence in the name is dropped")
    h = editor(defaults, "n" * 40, "n")
    h.type("L")
    h.wait
    t.assert_equal("n" * 30, h.buffer.title, "a long name is cut to 30 cells")

    # An id the list never held is named container, never the id.
    h = editor(defaults, "shop-api-1", "shop-worker-1")
    h.type(" zu")
    h.wait
    t.assert_equal(["container", false], [h.buffer.title, drawn(h).include?(UNLISTED)], "an unlisted id is named container and never shown")

    # Under option.gt tabpages the logs are a tab page of their own.
    h = editor(Carat::Doubles::FixedConfig.with_user("option.gt tabpages\n"), "shop-api-1", "shop-worker-1")
    h.type("L")
    h.wait
    t.assert_equal([2, 2, "shop-api-1"], [h.tab_count, h.tab_index, h.buffer.title], "a tab page shows the logs under option.gt tabpages")

    t.finish
  end
end

EditorContainersLogTabTest.main if __FILE__ == $0
