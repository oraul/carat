require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Scenario: A plugin that is disabled or deactivated has its container work cancelled
#
# The container work of a plugin that is disabled or deactivated: a logs
# job it follows and a request it holds are cancelled on the async port,
# as the plugin's tasks are.
module PluginsContainerRequestsDisableTest
  ID = "0123456789ab"

  # A test plugin that follows logs, asks for the list, raises, and quits
  # the editor from key bindings, and records each response.
  class Follower < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?
    # @rbs @responses: Array[String]

    attr_reader :responses #: Array[String]

    #: () -> void
    def initialize
      @host = nil
      @responses = []
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "follower", version: "1.0.0", api_version: "2.25",
        actions: { "plugin.follower.follow" => "Follow the logs of a container", "plugin.follower.list" => "List the containers", "plugin.follower.boom" => "Raise", "plugin.follower.leave" => "Quit the editor" },
        commands: {}, bindings: ["keymap.normal <leader>zf plugin.follower.follow", "keymap.normal <leader>zl plugin.follower.list", "keymap.normal <leader>zb plugin.follower.boom", "keymap.normal <leader>zq plugin.follower.leave"],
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
      case name
      when "plugin.follower.follow"
        response = host.follow_container_logs(ID)
        @responses << (response.ok ? "ok #{response.task}" : "failed #{response.message}")
      when "plugin.follower.list"
        response = host.list_containers
        @responses << (response.ok ? "ok #{response.number}" : "failed #{response.message}")
      when "plugin.follower.boom" then raise "boom"
      when "plugin.follower.leave" then host.run_ex("qa")
      end
      nil
    end
  end

  # An editor over a.txt with the plugin and a double whose logs stay open.
  #: (Follower) -> Carat::Doubles::EditorHarness
  def self.editor(follower)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [follower])
    h.open("a.txt")
    h.containers.add(ID, "web", "nginx:1", "running")
    h.containers.stream_logs(ID)
    h
  end

  # The task id a response of the plugin answered, 0 when it failed.
  #: (Follower, Integer) -> Integer
  def self.task_of(follower, at)
    follower.responses[at].to_s.sub("ok ", "").to_i
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_container_requests_disable")

    # Scenario "A plugin that is disabled has its container work cancelled":
    # the logs job it follows and the list it holds are cancelled on the
    # async port.
    follower = Follower.new
    h = editor(follower)
    h.type(" zf")
    h.wait
    h.containers.hold
    h.type(" zl")
    followed = task_of(follower, 0)
    listed = task_of(follower, 1)
    t.assert_equal([true, true], [followed > 0, listed > 0], "the plugin follows the logs and holds a list")
    h.type(" zb")
    t.assert_equal(["Plugin follower disabled: boom", true, true], [h.message, h.tasks.cancels.include?(followed), h.tasks.cancels.include?(listed)], "a disabled plugin's logs job and list are cancelled on the async port")

    # Scenario "A plugin that is deactivated has its container work
    # cancelled": the editor ends with a logs job followed.
    follower = Follower.new
    h = editor(follower)
    h.type(" zf")
    h.wait
    job = task_of(follower, 0)
    h.type(" zq")
    t.assert_equal([true, true], [h.state.quit, h.tasks.cancels.include?(job)], "a deactivated plugin's logs job is cancelled as the editor ends")

    t.finish
  end
end

PluginsContainerRequestsDisableTest.main if __FILE__ == $0
