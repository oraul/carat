require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The host's container requests, list_containers and control_container,
# over FakeContainers: a plugin gives a verb and an id and nothing else,
# the result arrives through on_task, a refusal answers at once and
# submits nothing, cancel_task ends a request of the plugin's own, and the
# API's minor version is 2.27.
module PluginsContainerRequestsTest
  ID = "0123456789ab"
  OTHER = "ba9876543210"
  THIRD = "00112233445566"

  # A test plugin that asks for containers from key bindings under its own
  # name and prefix, records each response and each result it receives.
  class Boxer < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?
    # @rbs @name: String
    # @rbs @prefix: String
    # @rbs @responses: Array[String]
    # @rbs @seen: Array[String]
    # @rbs @last: Integer

    attr_reader :responses #: Array[String]
    attr_reader :seen #: Array[String]
    attr_accessor :target #: Integer

    #: (String, String) -> void
    def initialize(name, prefix)
      @host = nil
      @name = name
      @prefix = prefix
      @responses = []
      @seen = []
      @last = 0
      @target = 0
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      names = ["list", "start", "stop", "restart", "verb", "option", "cancel", "many", "both"]
      keys = ["l", "s", "t", "r", "v", "o", "c", "m", "b"]
      actions = {}
      lines = []
      at = 0
      while at < names.length
        word = names[at]
        actions["plugin.#{@name}.#{word}"] = "Ask the host for containers: #{word}"
        lines << "keymap.normal <leader>#{@prefix}#{keys[at]} plugin.#{@name}.#{word}"
        at += 1
      end
      Carat::PluginApi::Manifest.new(
        name: @name, version: "1.0.0", api_version: "2.25",
        actions: actions, commands: {}, bindings: lines,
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
      word = name.split(".")[2].to_s
      case word
      when "list" then note(host.list_containers)
      when "start", "stop", "restart" then note(host.control_container(word, ID))
      when "verb" then note(host.control_container("pause", ID))
      when "option" then note(host.control_container("start", "--all"))
      when "cancel" then note(host.cancel_task(@target > 0 ? @target : @last))
      when "many" then many(host)
      when "both" then both(host)
      end
      nil
    end

    #: (Carat::PluginApi::TaskResult) -> void
    def on_task(result)
      @seen << "#{result.id}|#{result.ok}|#{result.message}|#{result.text}"
    end

    private

    #: (Carat::PluginApi::Host) -> void
    def many(host)
      accepted = 0
      last = ""
      i = 0
      while i < 20
        response = host.list_containers
        if response.ok
          accepted += 1
        else
          last = response.message
        end
        i += 1
      end
      @responses << "accepted #{accepted}: #{last}"
    end

    # Asks for the list and cancels it before the port's next tick.
    #: (Carat::PluginApi::Host) -> void
    def both(host)
      note(host.list_containers)
      note(host.cancel_task(@last))
    end

    #: (Carat::PluginApi::Response) -> void
    def note(response)
      @last = response.number if response.ok
      @responses << (response.ok ? "ok #{response.number}" : "failed #{response.message}")
    end
  end

  # An editor over two plugins and a double holding two containers.
  #: (Boxer, Boxer) -> Carat::Doubles::EditorHarness
  def self.editor(boxer, thief)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [boxer, thief])
    h.open("a.txt")
    h.containers.add(ID, "web", "nginx:1", "running")
    h.containers.add(OTHER, "db", "postgres:16", "exited")
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_container_requests")

    # Scenario "The plugin API is 2.27": the version a plugin of an older 2.x
    # still loads under.
    t.assert_equal(["2.28", true], [Carat::PluginApi::VERSION, Carat::PluginApi::MINOR >= 27], "the plugin API is 2.27 or newer, now 2.28")

    # Scenario "A list answers a row a container": the request answers the
    # task's id, the tick answers the list, and the result of that id holds
    # a line of four tab-separated fields a container.
    boxer = Boxer.new("boxer", "x")
    thief = Boxer.new("thief", "y")
    h = editor(boxer, thief)
    h.type(" xl")
    first = h.tasks.pending
    id = boxer.responses[0].to_s.sub("ok ", "").to_i
    t.assert_equal([1, true], [first, id > 0], "a list is one task of the port and answers its id")
    h.wait
    text = "#{ID}\tweb\tnginx:1\trunning\n#{OTHER}\tdb\tpostgres:16\texited\n"
    t.assert_equal(["#{id}|true||#{text}"], boxer.seen, "the result of the list's id holds a line a container")
    h.wait
    t.assert_equal(1, boxer.seen.length, "the result is delivered once")

    # A tab or a line break inside a field cannot split a row or a field.
    h.containers.add(THIRD, "a\tb\nc", "img", "up")
    h.type(" xl")
    h.wait
    t.assert_equal("#{THIRD}\ta b c\timg\tup\n", boxer.seen[1].to_s.split("|", 4)[3].to_s.lines.last.to_s, "a tab or a line break in a name is a space")

    # Scenario "A control takes a verb and an id": each verb reaches the port
    # with the id, and its result has no text.
    boxer = Boxer.new("boxer", "x")
    thief = Boxer.new("thief", "y")
    h = editor(boxer, thief)
    h.type(" xs xt xr")
    t.assert_equal(["start #{ID}", "stop #{ID}", "restart #{ID}"], h.containers.calls, "start, stop, and restart reach the port with the id")
    h.wait
    ids = boxer.responses.map { |line| line.to_s.sub("ok ", "") }
    t.assert_equal(ids.map { |n| "#{n}|true||" }, boxer.seen, "each control has one result with no text")

    # Scenario "A refused request runs nothing": another verb and an id that
    # is an option fail at once, and the port holds no task.
    boxer = Boxer.new("boxer", "x")
    thief = Boxer.new("thief", "y")
    h = editor(boxer, thief)
    h.type(" xv xo")
    t.assert_equal(["failed No container verb pause", "failed not a container id"], boxer.responses, "another verb and an option for an id are refused")
    t.assert_equal([[], 0, []], [h.containers.calls, h.tasks.pending, boxer.seen], "no call, no task, and no result for a refusal")

    # Scenario "A failed request tells the plugin why".
    h.containers.fail_with("the tool failed")
    h.type(" xl")
    h.wait
    fid = boxer.responses[2].to_s.sub("ok ", "")
    t.assert_equal(["#{fid}|false|the tool failed|"], boxer.seen, "a failure reaches on_task as a result that is not ok")

    # Scenario "A container request is cancelled by its id": the plugin's own
    # request is cancelled and delivers nothing; the id is refused a second
    # time and for another plugin.
    boxer = Boxer.new("boxer", "x")
    thief = Boxer.new("thief", "y")
    h = editor(boxer, thief)
    h.containers.hold
    h.type(" xl")
    mine = boxer.responses[0].to_s.sub("ok ", "").to_i
    thief.target = mine
    h.type(" yc")
    t.assert_equal(["failed No task #{mine}"], thief.responses, "another plugin's request id is refused")
    h.type(" xc")
    t.assert_equal(["ok #{mine}"], [boxer.responses[1]], "the plugin's own request is cancelled")
    h.containers.release
    h.wait
    t.assert_equal([], boxer.seen, "a request cancelled while the port holds it delivers nothing")
    h.type(" xc")
    t.assert_equal("failed No task #{mine}", boxer.responses[2], "a request cancelled once is refused the second time")
    h.type(" xb")
    h.wait
    t.assert_equal([[], ["list "]], [boxer.seen, h.containers.cancelled], "a request cancelled before its tick delivers nothing and the port's task is cancelled")

    # Scenario "A plugin holds at most 16 container requests".
    boxer = Boxer.new("boxer", "x")
    thief = Boxer.new("thief", "y")
    h = editor(boxer, thief)
    h.type(" xm")
    t.assert_equal(["accepted 16: Too many tasks", 16], [boxer.responses[0], h.tasks.pending], "a plugin holds at most 16 container requests")

    # The answer of a request is given its id once and says itself whether
    # it is the running request of an id for a plugin, and cancels its job
    # on the port it is handed: the requests read no id off it.
    h = editor(Boxer.new("boxer", "x"), Boxer.new("thief", "y"))
    a = h.assembly
    router = Carat::UseCases::PluginRouter.new(state: a.state, registry: a.registry, plugin_ui: a.plugin_ui)
    answer = Carat::UseCases::ContainerAnswer.new(router: router, events: a.events, names: Carat::UseCases::ContainerLogView::ContainerNames.new, owner: "boxer")
    answer.arm(9)
    t.assert_equal([true, false, false], [answer.runs?(9, "boxer"), answer.runs?(9, "thief"), answer.runs?(8, "boxer")], "an answer runs the request of its own id for its own plugin alone")
    answer.cancel_on(h.tasks)
    t.assert_equal([9], h.tasks.cancels, "an answer cancels its job on the port under its id")
    answer.stop
    t.assert_equal(false, answer.runs?(9, "boxer"), "an answer that stopped runs no request")

    t.finish
  end
end

PluginsContainerRequestsTest.main if __FILE__ == $0
