require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The place of a container's logs, API 2.27: follow_container_logs takes a
# place, "tab" or "split", which the containers plugin reads from
# plugin.containers.logs (a string option, tab by default); the 2.25 form
# with an id alone keeps its meaning, the right slot; any other word is
# refused with the reason and opens nothing.
module PluginsContainerLogPlaceTest
  ID = "0123456789ab"
  REFUSED = "No place bogus: tab or split"

  # A test plugin that follows the logs of a container with the place it
  # is given, or with the id alone, and records each response.
  class Placer < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?
    # @rbs @responses: Array[String]

    attr_reader :responses #: Array[String]
    attr_accessor :place #: String

    #: () -> void
    def initialize
      @host = nil
      @responses = []
      @place = "tab"
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "placer", version: "1.0.0", api_version: "2.27",
        actions: { "plugin.placer.place" => "Follow with a place", "plugin.placer.old" => "Follow with the id alone" },
        commands: {}, bindings: ["keymap.normal <leader>zp plugin.placer.place", "keymap.normal <leader>zo plugin.placer.old"],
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
      response = name == "plugin.placer.place" ? host.follow_container_logs(ID, @place) : host.follow_container_logs(ID)
      @responses << (response.ok ? "ok" : "failed #{response.message}")
      nil
    end
  end

  # An editor over a.txt with the containers plugin and a placer, a double
  # holding one container whose logs stay open, and the panel open.
  #: (Placer, Carat::Domain::Config) -> Carat::Doubles::EditorHarness
  def self.editor(placer, config)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Containers::Plugin.new, placer])
    h.open("a.txt")
    h.containers.add(ID, "web", "nginx:1", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h
  end

  # What a follow with the place answered.
  #: (String) -> String
  def self.followed(place)
    placer = Placer.new
    placer.place = place
    h = editor(placer, Carat::Doubles::FixedConfig.defaults)
    h.type(" zp")
    placer.responses[0].to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_container_log_place")

    # Scenario "The plugin API is 2.27": the version that gave
    # follow_container_logs a place.
    t.assert_equal(["2.28", true], [Carat::PluginApi::VERSION, Carat::PluginApi::MINOR >= 27], "the plugin API is 2.27 or newer, now 2.28")

    # Scenario "A follow takes a place": a place of tab and of split is
    # taken, any other word, an empty one too, is refused with the reason.
    t.table([
      ["tab is a place", "tab", "ok"],
      ["split is a place", "split", "ok"],
      ["another word is refused", "bogus", "failed #{REFUSED}"],
      ["an empty word is refused", "", "failed No place : tab or split"],
      ["right is not a place of the raised form", "right", "failed No place right: tab or split"]
    ]) do |place|
      followed(place.to_s)
    end

    # The 2.25 form keeps its meaning: the id alone shows the logs in the
    # right slot, titled after the id.
    placer = Placer.new
    h = editor(placer, Carat::Doubles::FixedConfig.defaults)
    h.type(" zo")
    t.assert_equal(["ok", "logs #{ID}"], [placer.responses[0].to_s, h.buffer.title], "the 2.25 form shows the logs in the right slot, titled after the id")

    # The option: plugin.containers.logs is a string, tab by default, and
    # the panel's key passes it, so another word is the message of the
    # refusal and no logs open.
    manifest = Carat::Plugins::Containers::Plugin.new.manifest
    t.assert_equal([true, "string"], [manifest.options.include?("plugin.containers.logs tab"), manifest.option_types["logs"].to_s], "plugin.containers.logs is a string option, tab by default")
    h = editor(Placer.new, Carat::Doubles::FixedConfig.with_user("plugin.containers.logs bogus\n"))
    h.type("L")
    h.wait
    t.assert_equal(["containers: #{REFUSED}", "containers"], [h.message, h.buffer.title], "the panel shows the refusal for an option holding another word and opens no logs")

    t.finish
  end
end

PluginsContainerLogPlaceTest.main if __FILE__ == $0
