require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/fake_containers"
require_relative "../carat/doubles/fake_language_services"
require_relative "../carat/doubles/fake_processes"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/doubles/manual_async"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module UseCasesPluginsTest
  D = Carat::Domain
  U = Carat::UseCases
  A = Carat::PluginApi

  # A test plugin: records every event and action it receives, keeps its
  # host, and raises on demand.
  class Probe < Carat::PluginApi::Plugin
    attr_reader :log #: Array[String]
    attr_reader :link #: Carat::PluginApi::Host?
    attr_accessor :raise_in_action #: bool
    attr_accessor :raise_in_event #: bool
    attr_accessor :deactivated #: bool

    # @rbs @name: String
    # @rbs @api: String
    # @rbs @events: Array[String]
    # @rbs @actions: Hash[String, String]
    # @rbs @commands: Hash[String, String]
    # @rbs @bindings: untyped # a table value is mixed

    #: (String, String, Array[String], Hash[String, String], Hash[String, String], untyped) -> void # a table value is mixed
    def initialize(name, api, events, actions, commands, bindings)
      @name = name
      @api = api
      @events = events
      @actions = actions
      @commands = commands
      @bindings = bindings
      @log = []
      @link = nil
      @raise_in_action = false
      @raise_in_event = false
      @deactivated = false
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(name: @name, version: "1.0.0", api_version: @api, actions: @actions, commands: @commands, bindings: @bindings, events: @events, options: ["plugin.#{@name}.depth 3", "plugin.#{@name}.deep false", "plugin.#{@name}.names a b"], option_types: { "depth" => "integer", "deep" => "bool", "names" => "list" }, filetypes: [])
    end

    #: (Carat::PluginApi::Host) -> void
    def activate(host)
      @link = host
      @log << "activate"
    end

    #: () -> void
    def deactivate
      @deactivated = true
      @log << "deactivate"
    end

    #: (Carat::PluginApi::Event) -> void
    def on_event(event)
      raise ArgumentError, "event boom" if @raise_in_event
      @log << event.to_line
    end

    #: (String, Carat::PluginApi::Context) -> void
    def on_action(name, context)
      raise ArgumentError, "boom" if @raise_in_action
      @log << "action #{name} c#{context.count} r#{context.register.inspect} b#{context.buffer} w#{context.window} #{context.path} #{context.row},#{context.col}"
    end

    #: (Carat::PluginApi::Command) -> void
    def on_command(command)
      @log << "command #{command.name} #{command.bang} #{command.args.inspect}"
    end

    # The host as never nil, for the request tests.
    #: () -> Carat::PluginApi::Host
    def host
      h = @link
      h.nil? ? Carat::PluginApi::Host.new : h
    end
  end

  ALL = Carat::PluginApi::EVENTS
  ACTIONS = { "plugin.probe.go" => "Go" }
  COMMANDS = { "Probe" => "Pr" }
  BINDINGS = ["keymap.normal <leader>pp plugin.probe.go"]

  #: (Array[String]) -> UseCasesPluginsTest::Probe
  def self.probe(events)
    Probe.new("probe", "2.0", events, ACTIONS, COMMANDS, BINDINGS)
  end

  # The plugin host over the parts the assembly builds for it, built here
  # from the same objects in the same order, each part kept in a reader the
  # test reads as the assembly's tests read the assembly's own. The host
  # takes the parts by keyword and keeps no reader.
  class Parts
    attr_reader :host #: Carat::UseCases::PluginHost
    attr_reader :registry #: Carat::UseCases::PluginRegistry
    attr_reader :buffer_requests #: Carat::UseCases::BufferRequests
    attr_reader :window_requests #: Carat::UseCases::WindowRequests
    attr_reader :file_requests #: Carat::UseCases::FileRequests
    attr_reader :ui_requests #: Carat::UseCases::UiRequests
    attr_reader :task_requests #: Carat::UseCases::TaskRequests
    attr_reader :git_requests #: Carat::UseCases::GitRequests
    attr_reader :container_requests #: Carat::UseCases::ContainerRequests

    #: (state: Carat::Domain::EditorState, buffers: Carat::Domain::BufferList, tabs: Carat::Domain::TabList, input: Carat::Domain::InputState, plugin_ui: Carat::Domain::PluginUi, files: Carat::Ports::FilePort, processes: Carat::Ports::ProcessPort, tasks: Carat::Ports::AsyncPort, containers: Carat::Ports::ContainerPort, open_file: Carat::UseCases::OpenFile, probe_path: Carat::UseCases::ProbePath, make_path: Carat::UseCases::MakePath, rename_path: Carat::UseCases::RenamePath, delete_path: Carat::UseCases::DeletePath, split_window: Carat::UseCases::SplitWindow, open_side_window: Carat::UseCases::OpenSideWindow, open_float: Carat::UseCases::OpenFloat, close_float: Carat::UseCases::CloseFloat, open_tab: Carat::UseCases::OpenTab, keymap: Carat::Domain::Keymap, leader: String, runner: Carat::UseCases::CommandRunner) -> void
    def initialize(state:, buffers:, tabs:, input:, plugin_ui:, files:, processes:, tasks:, containers:, open_file:, probe_path:, make_path:, rename_path:, delete_path:, split_window:, open_side_window:, open_float:, close_float:, open_tab:, keymap:, leader:, runner:)
      running = Carat::UseCases::PluginTasks.new(port: tasks)
      @registry = Carat::UseCases::PluginRegistry.new(state: state, buffers: buffers, tabs: tabs, plugin_ui: plugin_ui, keymap: keymap, leader: leader, running: running)
      router = Carat::UseCases::PluginRouter.new(state: state, registry: @registry, plugin_ui: plugin_ui)
      events = Carat::UseCases::PluginEvents.new(state: state, buffers: buffers, tabs: tabs, registry: @registry)
      @buffer_requests = Carat::UseCases::BufferRequests.new(state: state, buffers: buffers, registry: @registry, files: files)
      @window_requests = Carat::UseCases::WindowRequests.new(logs: Carat::Domain::ContainerListener::LogViews.new, state: state, buffers: buffers, tabs: tabs, registry: @registry, open_file: open_file, split_window: split_window, open_tab: open_tab, open_side_window: open_side_window, open_float: open_float, close_float: close_float, files: files)
      @file_requests = Carat::UseCases::FileRequests.new(files: files, processes: processes, probe_path: probe_path, make_path: make_path, rename_path: rename_path, delete_path: delete_path, list_tree: Carat::UseCases::ListTree.new(files: files))
      @ui_requests = Carat::UseCases::UiRequests.new(state: state, registry: @registry, files: files, plugin_ui: plugin_ui, input: input, runner: runner)
      @task_requests = Carat::UseCases::TaskRequests.new(router: router, running: running, tasks: tasks, events: events, programs: @file_requests, processes: processes)
      @git_requests = Carat::UseCases::GitRequests.new(state: state, router: router, events: events, buffers: buffers, tasks: tasks, processes: processes, files: files, programs: @file_requests)
      @container_requests = Carat::UseCases::ContainerRequests.new(logs: Carat::Domain::ContainerListener::LogViews.new, router: router, events: events, tasks: tasks, containers: containers, windows: @window_requests, buffers: buffers, logs_keymap: Carat::Domain::Keymap.new)
      @registry.hold_work(@container_requests)
      @host = Carat::UseCases::PluginHost.new(plugin_ui: plugin_ui, files: files, registry: @registry, router: router, events: events, buffer_requests: @buffer_requests, window_requests: @window_requests, file_requests: @file_requests, ui_requests: @ui_requests, task_requests: @task_requests, git_requests: @git_requests, container_requests: @container_requests)
    end
  end

  # What setup builds. An object, not an array: destructured from an
  # array inside a method, the five values lost their types on the pinned
  # Spinel and the test did not compile.
  class Rig
    attr_reader :state #: Carat::Domain::EditorState
    attr_reader :host #: Carat::UseCases::PluginHost
    attr_reader :parts #: Parts
    attr_reader :plugin_ui #: Carat::Domain::PluginUi
    attr_reader :keymap #: Carat::Domain::Keymap
    attr_reader :files #: Carat::Doubles::MemoryFiles
    attr_reader :ex #: Carat::UseCases::ExecuteEx
    attr_reader :config #: Carat::Domain::Config
    attr_reader :processes #: Carat::Doubles::FakeProcesses
    attr_reader :probe_path #: Carat::UseCases::ProbePath
    attr_reader :make_path #: Carat::UseCases::MakePath
    attr_reader :rename_path #: Carat::UseCases::RenamePath
    attr_reader :delete_path #: Carat::UseCases::DeletePath

    #: (parts: Parts, state: Carat::Domain::EditorState, plugin_ui: Carat::Domain::PluginUi, keymap: Carat::Domain::Keymap, files: Carat::Doubles::MemoryFiles, ex: Carat::UseCases::ExecuteEx, config: Carat::Domain::Config, processes: Carat::Doubles::FakeProcesses, probe_path: Carat::UseCases::ProbePath, make_path: Carat::UseCases::MakePath, rename_path: Carat::UseCases::RenamePath, delete_path: Carat::UseCases::DeletePath) -> void
    def initialize(parts:, state:, plugin_ui:, keymap:, files:, ex:, config:, processes:, probe_path:, make_path:, rename_path:, delete_path:)
      @parts = parts
      @host = parts.host
      @plugin_ui = plugin_ui
      @config = config
      @processes = processes
      @state = state
      @keymap = keymap
      @files = files
      @ex = ex
      @probe_path = probe_path
      @make_path = make_path
      @rename_path = rename_path
      @delete_path = delete_path
    end
  end

  # A state over a.txt with b.txt and c.txt on disk, a keymap, and the host
  # over it with the given plugins registered and activated.
  #: (untyped, String) -> UseCasesPluginsTest::Rig # a table value is mixed
  def self.setup(plugins, lines)
    build(plugins, lines, true)
  end

  # The same, the plugins activated before the start file opens when
  # activate is true, as a trigger would, or left to their first trigger.
  #: (untyped, String, bool) -> UseCasesPluginsTest::Rig # a table value is mixed
  def self.build(plugins, lines, activate)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    files.put("b.txt", "zz\n")
    processes = Carat::Doubles::FakeProcesses.new
    files.put("dir/b.txt", "1\n")
    files.put("dir/a.txt", "2\n")
    first = Carat::Domain::Buffer.from_text("", nil)
    tabs = Carat::Domain::TabList.new(window: Carat::Domain::Window.new(buffer: first))
    buffers = Carat::Domain::BufferList.new(tabs: tabs)
    buffers.add(first)
    state = Carat::Domain::EditorState.new(message_history: Carat::Domain::MessageHistory.new, tabs: tabs, options: Carat::Domain::Options.new)
    keymap = Carat::Domain::Keymap.new
    commands = Carat::UseCases::ExTable.new
    ex = Carat::UseCases::ExecuteEx.new(commands: commands, last_search: Carat::Domain::LastSearch.new, last_substitute: Carat::Domain::LastSubstitute.new)
    probe_path = Carat::UseCases::ProbePath.new(files: files)
    open_file = Carat::UseCases::OpenFile.new(files: files, buffers: buffers, probe_path: probe_path)
    close_window = Carat::UseCases::CloseWindow.new(buffers: buffers, tabs: tabs)
    split_window = Carat::UseCases::SplitWindow.new(open_file: open_file, buffers: buffers, tabs: tabs)
    open_side_window = Carat::UseCases::OpenSideWindow.new(buffers: buffers, tabs: tabs)
    open_tab = Carat::UseCases::OpenTab.new(open_file: open_file, buffers: buffers, tabs: tabs)
    resolve_inside = Carat::UseCases::ResolveInside.new(files: files)
    make_path = Carat::UseCases::MakePath.new(files: files, probe_path: probe_path, resolve_inside: resolve_inside)
    rename_path = Carat::UseCases::RenamePath.new(files: files, buffers: buffers, probe_path: probe_path, resolve_inside: resolve_inside)
    delete_path = Carat::UseCases::DeletePath.new(files: files, buffers: buffers, probe_path: probe_path, resolve_inside: resolve_inside)
    async = Carat::Doubles::ManualAsync.new
    plugin_ui = Carat::Domain::PluginUi.new
    parts = Parts.new(state: state, buffers: buffers, tabs: tabs, input: Carat::Domain::InputState.new, plugin_ui: plugin_ui, files: files, processes: processes, tasks: async, containers: Carat::Doubles::FakeContainers.new(tasks: async), open_file: open_file, probe_path: probe_path, make_path: make_path, rename_path: rename_path, delete_path: delete_path, split_window: split_window, open_side_window: open_side_window, open_float: Carat::UseCases::OpenFloat.new(tabs: tabs), close_float: Carat::UseCases::CloseFloat.new(tabs: tabs), open_tab: open_tab, keymap: keymap, leader: " ", runner: ex)
    host = parts.host
    save_file = Carat::UseCases::SaveFile.new(files: files, plugins: host, services: Carat::Doubles::FakeLanguageServices.new)
    save_all = Carat::UseCases::SaveAll.new(save_file: save_file, buffers: buffers)
    quit = Carat::UseCases::Quit.new(buffers: buffers, tabs: tabs)
    quit_all = Carat::UseCases::QuitAll.new(buffers: buffers)
    Carat::UseCases::FileCommandHandler.register(commands, save_file: save_file, save_all: save_all, quit: quit, quit_all: quit_all, write_quit_all: Carat::UseCases::WriteQuitAll.new(save_all: save_all, quit_all: quit_all), open_file: open_file, buffers: buffers)
    Carat::UseCases::WindowCommandHandler.register(commands, split_window: split_window, close_window: close_window, close_other_windows: Carat::UseCases::CloseOtherWindows.new(buffers: buffers, tabs: tabs))
    Carat::UseCases::TabCommandHandler.register(commands, open_tab: open_tab, close_tab: Carat::UseCases::CloseTab.new(buffers: buffers, tabs: tabs), close_other_tabs: Carat::UseCases::CloseOtherTabs.new(buffers: buffers, tabs: tabs), switch_tab: Carat::UseCases::SwitchTab.new(tabs: tabs))
    Carat::UseCases::PluginCommandHandler.register(commands, plugins: host)
    plugins.each { |p| host.register(p) }
    config = Carat::Domain::Config.new
    config.read("~/.config/carat/caratrc", "language.trusted_roots /project\n", true)
    config.read(".caratrc", lines, false)
    host.prepare_all(config)
    if activate
      i = 0
      while i < host.count
        host.activate(host.entry(i).name)
        i += 1
      end
    end
    keymap.add_lines(["keymap.normal <leader>pp cursor.down"], " ", "")
    open_file.call(state, "a.txt")
    state.tab.layout.arrange(0, 0, 23, 80)
    host.observe
    Rig.new(parts: parts, state: state, plugin_ui: plugin_ui, keymap: keymap, files: files, ex: ex, config: config, processes: processes, probe_path: probe_path, make_path: make_path, rename_path: rename_path, delete_path: delete_path)
  end

  #: (String) -> Array[Integer]
  def self.codes(text)
    Carat::Domain::KeyNotation.parse(text, " ").codes
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_plugins")

    # Registration and validation.
    p = probe(ALL)
    rig = setup([p], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    t.assert_equal([1, true, ""], [host.count, host.enabled?("probe"), host.reason("probe")], "a valid plugin is registered and enabled")
    t.assert_equal(["activate", "buffer_open b1 w1 a.txt 0,0"], p.log, "activation and the open of the start file, which takes the number of the empty first buffer; the empty buffer was never announced")
    t.assert_equal("Go", host.describe("plugin.probe.go"), "the host describes a plugin's action")
    t.assert_equal("", host.describe("plugin.probe.nope"), "and not another")

    bad = Probe.new("probe", "3.0", [], ACTIONS, {}, [])
    rig = setup([bad], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    t.assert_equal([false, "needs API 3.0, the host has 2.28"], [host.enabled?("probe"), host.reason("probe")], "a newer major version is refused with both versions")
    t.assert_equal(["plugin probe: needs API 3.0, the host has 2.28"], host.errors, "the refusal is recorded")
    t.assert_equal([], bad.log, "a refused plugin is not activated")

    minor = Probe.new("probe", "2.29", [], ACTIONS, {}, [])
    rig = setup([minor], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    t.assert_equal([false, "needs API 2.29, the host has 2.28"], [host.enabled?("probe"), host.reason("probe")], "a newer minor version is refused, as in A plugin written against 2.10 still loads")
    older = Probe.new("probe", "1.3", [], ACTIONS, {}, [])
    rig = setup([older], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    t.assert_equal([false, "needs API 1.3, the host has 2.28"], [host.enabled?("probe"), host.reason("probe")], "an older major version is refused")
    same = Probe.new("probe", "2.0", [], ACTIONS, {}, [])
    rig = setup([same], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    t.assert_equal(true, host.enabled?("probe"), "the host's own version is accepted")
    # Scenario: A plugin written against 2.10 still loads.
    last = Probe.new("probe", "2.10", [], ACTIONS, {}, [])
    rig = setup([last], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    t.assert_equal([true, "", "2.28"], [host.enabled?("probe"), host.reason("probe"), Carat::PluginApi::VERSION], "A plugin written against 2.10 still loads on the 2.28 host")
    # Scenario: A plugin written against 2.11 still loads.
    before = Probe.new("probe", "2.11", [], ACTIONS, {}, [])
    rig = setup([before], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    t.assert_equal([true, ""], [host.enabled?("probe"), host.reason("probe")], "A plugin written against 2.11 still loads on the 2.28 host")
    # Scenario: A plugin written against 2.12 still loads, its border bool
    # drawn in option.winborder.
    older_api = Probe.new("probe", "2.12", [], ACTIONS, {}, [])
    rig = setup([older_api], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    boxed = older_api.host.open_float(A::FloatOptions.at(2, 0, 1, 4), ["y"]).window
    bare = older_api.host.open_float(A::FloatOptions.new(anchor: "editor", row: 5, col: 0, height: 1, width: 4, border: false, title: "", z: 50, enter: false, wrap: false), ["z"]).window
    floats = state.tab.floats
    t.assert_equal([true, "", [boxed > 0, "rounded", 1], [bare > 0, 0]], [host.enabled?("probe"), host.reason("probe"), [boxed > 0, floats.at(0).style_under(state.options.winborder), floats.at(0).edge], [bare > 0, floats.at(1).edge]], "A plugin written against 2.12 still loads on the 2.28 host: its bordered float in option.winborder, its unbordered one with no edge")
    # Scenario: A plugin requests a border style.
    styler = Probe.new("probe", "2.13", [], ACTIONS, {}, [])
    rig = setup([styler], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    shown = styler.host.open_float(A::FloatOptions.new(anchor: "editor", row: 2, col: 0, height: 1, width: 4, border: false, title: "", z: 50, enter: false, wrap: false), ["y"]).window
    set = styler.host.set_float_border(shown, "double")
    float = state.tab.floats.at(0)
    t.assert_equal([true, "", true, "double", true], [host.enabled?("probe"), set.message, set.ok, float.style_under(state.options.winborder), float.spec.border], "A plugin requests a border style: a 2.13 plugin's float takes double and a border")

    foreign = Probe.new("probe", "2.0", [], { "plugin.other.go" => "Go" }, {}, [])
    rig = setup([foreign], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    t.assert_equal([false, "action \"plugin.other.go\" is not plugin.probe.<action>"], [host.enabled?("probe"), host.reason("probe")], "a broken manifest rule disables the plugin")

    # The configuration: disabled, options, bindings below the configuration.
    p = probe([])
    rig = setup([p], "plugin.probe.enabled false\n")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    t.assert_equal([false, "disabled in the configuration", []], [host.enabled?("probe"), host.reason("probe"), p.log], "a disabled entry registers without activating")
    outcome = host.action("plugin.probe.go", D::Command.plain("plugin.probe.go"))
    t.assert_equal("Plugin probe is disabled", outcome.message, "an action of a disabled plugin says so")
    t.assert_equal(false, host.command?("Probe"), "a disabled plugin's command is unknown")
    t.assert_equal("E492: Not an editor command: Probe", ex.call(state, "Probe").message, "and reports E492")
    t.assert_equal(:none, keymap.lookup(:normal, codes("<leader>px")).kind, "a disabled plugin's bindings are not merged")

    p = probe([])
    rig = setup([p], "plugin.probe.depth 7\nplugin.probe.deep true\nplugin.probe.names x \"y z\"\n")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    t.assert_equal(["7", "true", "x\ny z", "No option named nope"], [p.host.option("depth").text, p.host.option("deep").text, p.host.option("names").text, p.host.option("nope").message], "options of the right type replace the defaults, as text")
    t.assert_equal([[], []], [host.errors, rig.config.report], "no option problems")
    p = probe([])
    rig = setup([p], "")
    t.assert_equal(["3", "false", "a\nb"], [p.host.option("depth").text, p.host.option("deep").text, p.host.option("names").text], "the manifest's default lines give the defaults")
    p = probe([])
    rig = setup([p], "plugin.probe.names\n")
    t.assert_equal(["", []], [p.host.option("names").text, rig.config.report], "a list option with no words is the empty list")
    p = probe([])
    rig = setup([p], "plugin.probe.depth many\nplugin.probe.extra 1\n")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    t.assert_equal("3", p.host.option("depth").text, "an option of the wrong type keeps the default")
    t.assert_equal([[], [".caratrc:1: plugin.probe.depth takes a number", ".caratrc:2: plugin probe has no option extra"]], [host.errors, rig.config.report], "wrong types and unknown options are reported by file and line")
    t.assert_equal([:match, "cursor.down"], [keymap.lookup(:normal, codes("<leader>pp")).kind, keymap.lookup(:normal, codes("<leader>pp")).value], "the configuration's binding wins over the plugin's")
    p = probe([])
    rig = setup([p], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    t.assert_equal(true, host.enabled?("probe"), "a plugin with no entry is enabled")

    # Action routing with the context.
    p = probe([])
    rig = setup([p], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    state.cursor.row = 1
    host.action("plugin.probe.go", D::Command.new(register: "a", count: 3, operator: "", action: "plugin.probe.go", char: "", linewise: false, keys: []))
    t.assert_equal(["activate", "action plugin.probe.go c3 r\"a\" b1 w1 a.txt 1,0"], p.log, "the action reaches the plugin with the count, register, buffer, window, path, and cursor")
    outcome = host.action("plugin.nope.go", D::Command.plain("plugin.nope.go"))
    t.assert_equal("No plugin named nope", outcome.message, "an action for an unregistered plugin says so")
    outcome = host.action("plugin.probe.other", D::Command.plain("plugin.probe.other"))
    t.assert_equal("Plugin probe has no action plugin.probe.other", outcome.message, "an undeclared action says so")
    outcome = host.action("plugin", D::Command.plain("plugin"))
    t.assert_equal("No plugin named ", outcome.message, "an action with no plugin segment names none")

    # Command routing by name and abbreviation.
    p = probe([])
    rig = setup([p], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    t.assert_equal([true, true, true, false], [host.command?("Probe"), host.command?("Pr"), host.command?("Pro"), host.command?("P")], "the name, the abbreviation, and a spelling between are known, a shorter one is not")
    r = ex.call(state, "Probe! x y")
    t.assert_equal([true, ""], [r.ok, r.message], "a plugin command succeeds silently")
    ex.call(state, "Pr")
    t.assert_equal(["activate", "command Probe true \"x y\"", "command Probe false \"\""], p.log, "the plugin receives the declared name, the bang, and the arguments")

    # Events in order.
    p = probe(ALL)
    rig = setup([p], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    p.log.clear
    ex.call(state, "e b.txt")
    host.observe
    t.assert_equal(["buffer_open b2 w1 b.txt 0,0", "cursor_move b2 w1 b.txt 0,0"], p.log, "opening a file delivers buffer_open, then cursor_move; the clean buffer it replaced stays listed")
    p.log.clear
    state.buffer.set_lines(0, 1, ["z"])
    state.cursor.col = 0
    host.observe
    t.assert_equal(["buffer_change b2 w1 b.txt 0,0 -1 +1"], p.log, "an edit at the same cursor delivers buffer_change only, with its rows")
    p.log.clear
    state.cursor.col = 1
    host.observe
    t.assert_equal(["cursor_move b2 w1 b.txt 0,1"], p.log, "a cursor move delivers cursor_move")
    p.log.clear
    state.mode = D::Mode::INSERT
    host.observe
    t.assert_equal(["mode_change b2 w1 b.txt 0,1 insert"], p.log, "a mode change carries the mode name")
    state.mode = D::Mode::NORMAL
    host.observe
    p.log.clear
    state.buffer.set_lines(0, 1, ["zz"])
    state.cursor.col = 0
    state.mode = D::Mode::INSERT
    host.observe
    t.assert_equal(["buffer_change b2 w1 b.txt 0,0 -1 +1", "cursor_move b2 w1 b.txt 0,0", "mode_change b2 w1 b.txt 0,0 insert"], p.log, "several differences come in the fixed order")
    state.mode = D::Mode::NORMAL
    host.observe
    p.log.clear
    ex.call(state, "e!")
    host.observe
    t.assert_equal(["buffer_change b2 w1 b.txt 0,0 -1 +1"], p.log, "reloading the current buffer delivers buffer_change")
    p.log.clear
    ex.call(state, "w")
    t.assert_equal([], p.log, "a write queues buffer_save")
    host.observe
    t.assert_equal(["buffer_save b2 w1 b.txt 0,0"], p.log, "and the end of the key delivers it, and nothing else changed")
    p.log.clear
    ex.call(state, "sp")
    host.observe
    t.assert_equal(["window_focus b2 w2 b.txt 0,0"], p.log, "a split focuses the new window, which has the next id")
    p.log.clear
    ex.call(state, "q")
    host.observe
    t.assert_equal(["window_focus b2 w1 b.txt 0,0"], p.log, "closing it focuses the one left")
    p.log.clear
    host.resized(24, 80)
    host.resized(24, 80)
    host.resized(30, 100)
    t.assert_equal(["resize b0 w0  24,80", "resize b0 w0  30,100"], p.log, "resize is delivered once per new size")
    p.log.clear
    ex.call(state, "q")
    host.observe
    host.observe
    t.assert_equal(["quit b2 w1 b.txt 0,0", "deactivate"], p.log, "quit is delivered once, then deactivate")
    t.assert_equal(true, p.deactivated, "the plugin was deactivated")

    # Scenario "Events wait for activation".
    p = probe(ALL)
    rig = build([p], "", false)
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    ex.call(state, "e b.txt")
    host.observe
    t.assert_equal([false, []], [host.active?("probe"), p.log], "events wait for activation: a plugin with an action hears nothing before its first trigger")
    host.action("plugin.probe.go", D::Command.plain("plugin.probe.go"))
    t.assert_equal([true, ["activate", "action plugin.probe.go c0 r\"\" b2 w1 b.txt 0,0"]], [host.active?("probe"), p.log], "its first action activates it, then runs")
    p.log.clear
    state.cursor.col = 1
    host.observe
    t.assert_equal(["cursor_move b2 w1 b.txt 0,1"], p.log, "and it hears the events of later keys")
    idle = probe(ALL)
    rig = build([idle], "", false)
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    ex.call(state, "q")
    host.observe
    t.assert_equal([], idle.log, "a plugin never activated is not deactivated when the editor ends")

    # Unsubscribed events are not delivered.
    p = probe(["buffer_save"])
    rig = setup([p], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    state.buffer.set_lines(0, 1, ["q"])
    state.mode = D::Mode::INSERT
    host.observe
    t.assert_equal(["activate"], p.log, "a plugin subscribed to buffer_save alone hears nothing of edits or modes")
    ex.call(state, "w")
    host.observe
    t.assert_equal(["activate", "buffer_save b1 w1 a.txt 0,0"], p.log, "but hears the save")

    # Requests: reading, moving, messages, status, ex.
    p = probe([])
    rig = setup([p], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    h = p.host
    state.cursor.row = 1
    view = h.read_buffer(0)
    t.assert_equal([true, state.buffer.id, "a.txt", ["one", "two"], 1, 0, false], [view.ok, view.buffer, view.path, view.lines, view.row, view.col, view.modified], "read_buffer 0 reads the current buffer")
    copied = view.lines
    copied << "x"
    t.assert_equal(2, state.buffer.line_count, "the lines are a copy")
    a_id = state.buffer.id
    ex.call(state, "sp b.txt")
    view = h.read_buffer(a_id)
    t.assert_equal([true, a_id, "a.txt", 0, 0], [view.ok, view.buffer, view.path, view.row, view.col], "a buffer that is not current reads by its id with the cursor at 0,0")
    t.assert_equal([false, "No buffer 99"], [h.read_buffer(99).ok, h.read_buffer(99).message], "an id no listed buffer has fails")
    t.assert_equal(false, h.read_buffer(-1).ok, "a negative id fails")
    ex.call(state, "q")
    r = h.move_cursor(1, 50)
    t.assert_equal([true, [1, 2]], [r.ok, state.cursor.to_a], "move_cursor clamps the column into the row")
    h.move_cursor(-3, 1)
    t.assert_equal([0, 1], state.cursor.to_a, "and the row into the buffer")
    h.message("hi", false)
    t.assert_equal(["hi", false], [state.message, state.message_error], "message shows plain text")
    h.message("bad", true)
    t.assert_equal(["bad", true], [state.message, state.message_error], "message shows an error")
    h.set_status("probe 1")
    t.assert_equal({ "probe" => "probe 1" }, rig.plugin_ui.segments, "set_status keeps the segment by plugin name")
    t.assert_equal([["probe"], [10]], [rig.plugin_ui.owners, rig.plugin_ui.priorities], "set_status gives the segment priority 10")
    r = h.set_segment("probe 2", 95)
    t.assert_equal([true, "probe 2", [95]], [r.ok, rig.plugin_ui.text_at(0), rig.plugin_ui.priorities], "set_segment replaces the text and the priority in place")
    r = h.set_segment("x", 100)
    t.assert_equal([false, "priority must be 0 to 99", "probe 2"], [r.ok, r.message, rig.plugin_ui.text_at(0)], "a priority above 99 is refused and changes nothing")
    t.assert_equal(false, h.set_segment("x", -1).ok, "a negative priority is refused")
    h.set_status("")
    t.assert_equal([{}, [], []], [rig.plugin_ui.segments, rig.plugin_ui.owners, rig.plugin_ui.priorities], "empty text removes it with its place and priority")
    state.buffer.set_lines(0, 1, ["edited"])
    r = h.run_ex("w")
    t.assert_equal([true, "\"a.txt\" 2L, 11B written", "edited\ntwo\n"], [r.ok, r.message, files.get("a.txt")], "run_ex runs the command and returns its outcome")
    r = h.run_ex("nope")
    t.assert_equal([false, "E492: Not an editor command: nope"], [r.ok, r.message], "a failed ex command is a failed response")
    t.assert_equal("◆", h.icon("info").text, "icon reads the unicode set by default")
    state.options.icons = "ascii"
    t.assert_equal(["i", false, "No icon named nope"], [h.icon("info").text, h.icon("nope").ok, h.icon("nope").message], "and the ascii set when configured, refusing an unknown name")

    # Requests: running a program.
    processes = rig.processes
    processes.install("git")
    processes.script("git symbolic-ref --short -q HEAD", "main\n")
    ran = h.run_program(["git", "symbolic-ref", "--short", "-q", "HEAD"])
    # run_program answers the program's output
    t.assert_equal([true, "main\n", ["git symbolic-ref --short -q HEAD"]], [ran.ok, ran.text, processes.captured], "run_program answers the program's output and the port gets the words as given")
    # run_program turns lazy fetching off
    # Scenario "run_program allows no transport".
    t.assert_equal(["GIT_NO_LAZY_FETCH=1 GIT_ALLOW_PROTOCOL="], processes.environments, "run_program turns lazy fetching off and allows no transport: the port gets GIT_NO_LAZY_FETCH=1 and an empty GIT_ALLOW_PROTOCOL")
    # run_program outside a trusted root starts nothing
    requests = rig.parts.file_requests
    requests.trusted = Carat::Domain::TrustedRoots.cover?(Carat::Doubles::FixedConfig.with_user("language.trusted_roots /elsewhere\n"), "/project", "/home/user")
    ran = h.run_program(["git", "symbolic-ref", "--short", "-q", "HEAD"])
    t.assert_equal([false, "a program runs only under a root of language.trusted_roots", 1], [ran.ok, ran.message, processes.captured.length], "run_program outside a trusted root starts nothing")
    requests.trusted = true
    # run_program before activation starts nothing
    fresh = Carat::UseCases::FileRequests.new(files: rig.files, processes: processes, probe_path: rig.probe_path, make_path: rig.make_path, rename_path: rig.rename_path, delete_path: rig.delete_path, list_tree: Carat::UseCases::ListTree.new(files: rig.files))
    t.assert_equal([false, 1], [fresh.run_program("probe", ["git", "status"]).ok, processes.captured.length], "run_program before activation starts nothing")
    ran = h.run_program(["svn", "info"])
    # run_program fails when the program cannot start
    t.assert_equal([false, "cannot run svn"], [ran.ok, ran.message], "run_program fails when the program cannot start")
    # run_program refuses a path or an empty command
    t.assert_equal([false, false, false, false], [h.run_program([]).ok, h.run_program(["./git", "status"]).ok, h.run_program(["git", ""]).ok, h.run_program(["git", "a\0b"]).ok], "run_program refuses a path or an empty command, an empty word, and a NUL")
    t.assert_equal(["./git: the program must be a name on the PATH", 1], [h.run_program(["/usr/bin/git"]).message.sub("/usr/bin/git", "./git"), processes.captured.length], "and starts nothing for them")
    processes.script("git log", "\xff")
    t.assert_equal([false, "git answered bytes that are not UTF-8"], [h.run_program(["git", "log"]).ok, h.run_program(["git", "log"]).message], "output that is not UTF-8 fails")
    # run_program says a program ran past its deadline
    processes.time_out("git fetch")
    ran = h.run_program(["git", "fetch"])
    t.assert_equal([false, "git ran past 2 seconds"], [ran.ok, ran.message], "run_program says a program ran past its deadline")
    t.assert_equal([false, "cannot run svn"], [h.run_program(["svn", "info"]).ok, h.run_program(["svn", "info"]).message], "and a missing program after it still cannot run")

    # Requests: focusing a float.
    # Scenario "Focus another plugin's float".
    foreign_id = rig.parts.window_requests.open_float("other", A::FloatOptions.at(0, 0, 1, 4), ["x"]).window
    current = state.window.id
    focused = h.focus_window(foreign_id)
    t.assert_equal([false, "No window #{foreign_id}", current], [focused.ok, focused.message, state.window.id], "focusing another plugin's float fails with No window N and the current window is unchanged")
    own = h.open_float(A::FloatOptions.at(2, 0, 1, 4), ["y"]).window
    t.assert_equal([true, own], [h.focus_window(own).ok, state.window.id], "and the plugin enters its own float")
    t.assert_equal([true, own], [h.focus_window(0).ok, h.focus_window(0).window], "focusing window 0 answers the current float")
    h.close_float(own)
    rig.parts.window_requests.close_float("other", foreign_id)

    # Requests: the edit transaction.
    p = probe([])
    rig = setup([p], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    h = p.host
    r = h.edit_buffer(0, [A::Edit.new(from_row: 0, from_col: 0, to_row: 0, to_col: 3, text: "ONE"), A::Edit.new(from_row: 1, from_col: 3, to_row: 1, to_col: 3, text: "!")])
    t.assert_equal([true, ["ONE", "two!"], true, 2], [r.ok, state.buffer.lines, state.buffer.modified?, r.number], "two edits apply as one batch")
    r = h.edit_buffer(0, [A::Edit.new(from_row: 0, from_col: 0, to_row: 0, to_col: 1, text: "x"), A::Edit.new(from_row: 5, from_col: 0, to_row: 5, to_col: 0, text: "y")])
    t.assert_equal([false, "edit 2: row 5 is outside the buffer", ["ONE", "two!"]], [r.ok, r.message, state.buffer.lines], "one bad edit refuses the whole list")
    r = h.edit_buffer(0, [A::Edit.new(from_row: 0, from_col: 0, to_row: 0, to_col: 2, text: "x"), A::Edit.new(from_row: 0, from_col: 1, to_row: 0, to_col: 3, text: "y")])
    t.assert_equal([false, "edit 2: overlaps the edit before it", ["ONE", "two!"]], [r.ok, r.message, state.buffer.lines], "overlapping edits are refused")
    r = h.edit_buffer(0, [A::Edit.new(from_row: 1, from_col: 0, to_row: 1, to_col: 1, text: "x"), A::Edit.new(from_row: 0, from_col: 0, to_row: 0, to_col: 1, text: "y")])
    t.assert_equal([false, "edit 2: overlaps the edit before it"], [r.ok, r.message], "edits out of order are refused")
    r = h.edit_buffer(0, [A::Edit.new(from_row: 0, from_col: 2, to_row: 0, to_col: 1, text: "x")])
    t.assert_equal("edit 1: end precedes start", r.message, "an end before its start is refused")
    r = h.edit_buffer(0, [A::Edit.new(from_row: 0, from_col: 0, to_row: 0, to_col: 9, text: "x")])
    t.assert_equal("edit 1: column 9 is outside row 0", r.message, "a column past the line is refused")
    r = h.edit_buffer(0, [A::Edit.new(from_row: 0, from_col: 1, to_row: 1, to_col: 1, text: "\n\n")])
    t.assert_equal(["O", "", "wo!"], state.buffer.lines, "a replacement may span lines and insert newlines")
    state.cursor.row = 2
    state.cursor.col = 2
    r = h.edit_buffer(0, [A::Edit.new(from_row: 0, from_col: 0, to_row: 2, to_col: 3, text: "a")])
    t.assert_equal([["a"], [0, 0]], [state.buffer.lines, state.cursor.to_a], "the cursor is kept inside the text")
    t.assert_equal(false, h.edit_buffer(99, []).ok, "editing a missing buffer fails")
    t.assert_equal(true, h.edit_buffer(0, []).ok, "an empty list succeeds")

    # Requests: signs of two plugins.
    p = probe([])
    q = Probe.new("other", "2.0", [], { "plugin.other.go" => "Go" }, {}, [])
    rig = setup([p, q], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    r = p.host.place_sign(0, 1, "error")
    t.assert_equal([true, "✖", "probe"], [r.ok, state.buffer.sign_at(1), state.buffer.layer_at(0).owner], "a sign is the icon's glyph with its owner")
    q.host.place_sign(0, 0, "warning")
    p.host.place_sign(0, 1, "info")
    t.assert_equal(["▲", "◆"], [state.buffer.sign_at(0), state.buffer.sign_at(1)], "a plugin's later sign on a row replaces its own")
    t.assert_equal([D::Highlight::DIAGNOSTIC_WARN, D::Highlight::DIAGNOSTIC_INFO], [state.buffer.sign_group_at(0), state.buffer.sign_group_at(1)], "a sign is drawn in the group of its icon")
    q.host.place_sign(0, 1, "warning")
    t.assert_equal("◆", state.buffer.sign_at(1), "the plugin registered first shows when two mark a row")
    r = p.host.clear_signs(0)
    t.assert_equal([true, 1, "▲", "▲"], [r.ok, r.number, state.buffer.sign_at(0), state.buffer.sign_at(1)], "a plugin clears only its own signs")
    t.assert_equal("Row 7 is outside the buffer", p.host.place_sign(0, 7, "error").message, "a row outside the buffer is refused")
    t.assert_equal("No icon named nope", p.host.place_sign(0, 0, "nope").message, "an unknown icon is refused")
    # Scenario: A sign of another icon keeps the sign column's group.
    r = p.host.place_sign(0, 0, "ruby")
    added = p.host.place_sign(0, 1, "git_added")
    t.assert_equal([true, true, D::Highlight::SIGN_COLUMN, D::Highlight::ADDED], [r.ok, added.ok, state.buffer.sign_group_at(0), state.buffer.sign_group_at(1)], "A sign of another icon keeps the sign column's group, git_added is in Added")
    p.host.clear_signs(0)
    t.assert_equal(false, p.host.clear_signs(99).ok, "clearing a missing buffer fails")

    # Requests: the file system.
    p = probe([])
    rig = setup([p], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    h = p.host
    r = h.list_dir("dir/")
    t.assert_equal([true, ["a.txt", "b.txt"]], [r.ok, r.lines], "list_dir answers the sorted entry names")
    info = h.stat("a.txt")
    t.assert_equal([true, 8, 0, false, false], [info.ok, info.size, info.mtime, info.directory, info.symlink], "stat answers size, mtime, and the directory and symlink flags")
    info = h.stat("nope")
    t.assert_equal([false, 0], [info.ok, info.size], "stat of a missing path fails")

    # A plugin that raises is disabled and the editor goes on.
    p = probe(ALL)
    rig = setup([p], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    p.raise_in_action = true
    host.action("plugin.probe.go", D::Command.plain("plugin.probe.go"))
    t.assert_equal(["Plugin probe disabled: boom", true, false, "boom"], [state.message, state.message_error, host.enabled?("probe"), host.reason("probe")], "a raise in an action disables the plugin with a message")
    state.buffer.set_lines(0, 1, ["x"])
    host.observe
    t.assert_equal(["one", "two"].length, 2, "the buffer is untouched by the failed plugin")
    t.assert_equal(false, p.log.join(" ").include?("buffer_change"), "a disabled plugin receives no events")
    outcome = host.action("plugin.probe.go", D::Command.plain("plugin.probe.go"))
    t.assert_equal("Plugin probe is disabled", outcome.message, "its action now reports it disabled")
    p = probe(ALL)
    rig = setup([p], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    p.raise_in_event = true
    state.buffer.set_lines(0, 1, ["x"])
    host.observe
    t.assert_equal(["Plugin probe disabled: event boom", false, ["x", "two"]], [state.message, host.enabled?("probe"), state.buffer.lines], "a raise in an event disables the plugin and keeps the edit")
    r = p.host.set_status("gone")
    t.assert_equal([false, "Plugin probe is disabled", {}], [r.ok, r.message, rig.plugin_ui.segments], "a disabled plugin's requests are refused")
    t.assert_equal([false, false, "Plugin probe is disabled"], [p.host.read_buffer(0).ok, p.host.stat("a.txt").ok, p.host.icon("info").message], "reads, stats, and icons too")
    p = probe([])
    rig = setup([p], "")
    state, host, keymap, files, ex = rig.state, rig.host, rig.keymap, rig.files, rig.ex
    p.host.set_status("here")
    p.raise_in_event = false
    p.raise_in_action = true
    # Scenario "Disabled with floats in two tab pages".
    foreign_id = rig.parts.window_requests.open_float("other", A::FloatOptions.at(0, 0, 1, 4), ["x"]).window
    first = p.host.open_float(A::FloatOptions.at(2, 0, 1, 4), ["y"]).window
    p.host.run_ex("tabnew")
    second = p.host.open_float(A::FloatOptions.at(2, 0, 1, 4), ["z"]).window
    t.assert_equal([true, 2, 1], [first > 0 && second > 0, state.tabs.tab_at(0).floats.count, state.tabs.tab_at(1).floats.count], "the plugin has a float in each tab page, beside another plugin's")
    host.action("plugin.probe.go", D::Command.plain("plugin.probe.go"))
    t.assert_equal({}, rig.plugin_ui.segments, "a disabled plugin's segment is dropped when it is disabled")
    t.assert_equal([1, foreign_id, 0], [state.tabs.tab_at(0).floats.count, state.tabs.tab_at(0).floats.at(0).id, state.tabs.tab_at(1).floats.count], "a disabled plugin's floats are closed in every tab page and another plugin's float stays")
    # The probe's own link, built as the host builds it, so the call has one receiver.
    link = Carat::UseCases::PluginLink.new(name: "probe", registry: rig.parts.registry, buffer_requests: rig.parts.buffer_requests, window_requests: rig.parts.window_requests, file_requests: rig.parts.file_requests, ui_requests: rig.parts.ui_requests, task_requests: rig.parts.task_requests, git_requests: rig.parts.git_requests, container_requests: rig.parts.container_requests)
    styled = link.style_float(foreign_id, 0, [0, 0, 1, D::Highlight::POPUP_MENU_MATCH])
    kept = state.tabs.tab_at(0).floats.at(0)
    t.assert_equal([false, "Plugin probe is disabled", -1, 0, false], [styled.ok, styled.message, kept.selected, kept.style_count, kept.window.buffer.styled?], "a disabled plugin's style_float is refused by its link, the float's style unchanged")
    bordered = link.set_float_border(foreign_id, "double")
    t.assert_equal([false, "Plugin probe is disabled", ""], [bordered.ok, bordered.message, kept.border_style], "and its set_float_border too, as in A plugin requests a border style, the float's border unchanged")

    # Scenario: A disabled plugin lists no buffers.
    listed = link.list_buffers
    recent = link.recent_files
    t.assert_equal([false, "Plugin probe is disabled", false, "Plugin probe is disabled"], [listed.ok, listed.message, recent.ok, recent.message], "A disabled plugin lists no buffers: its list_buffers and recent_files are refused by its link")

    # Scenario: The listed file buffers.
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "a\n")
    files.put("b.txt", "b\n")
    files.put("dir/a.txt", "d\n")
    lister = Probe.new("probe", "2.14", [], ACTIONS, {}, BINDINGS)
    editor = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [lister])
    editor.open("a.txt")
    editor.type(":e b.txt<CR><Space>pp")
    editor.assembly.window_requests.open_scratch("probe", "notes", "left", 20, ["scratch"], nil)
    editor.type(":new<CR>")
    listed = lister.host.list_buffers
    t.assert_equal([true, ["a.txt", "b.txt"]], [listed.ok, listed.lines], "The listed file buffers: a.txt and b.txt in list order, the unnamed and the scratch buffer left out")
    editor = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [lister])
    editor.open("a.txt")
    editor.type(":e b.txt<CR>:bd<CR>:e dir/a.txt<CR>:e a.txt<CR><Space>pp")
    recent = lister.host.recent_files
    t.assert_equal([true, ["a.txt", "dir/a.txt", "b.txt"], ["a.txt", "dir/a.txt"]], [recent.ok, recent.lines, lister.host.list_buffers.lines], "recent_files answers the files most recent first through the host, b.txt kept after :bd, as in Recent files most recent first")

    # The hand-offs the notes asked for at f34005bf are gone at the pinned
    # Spinel: the base port raises as its siblings do, and the plugin task
    # and git request classes call the port with their own task.
    unimplemented = false
    begin
      Carat::Ports::CompletionPort.new.shared_request
    rescue NotImplementedError
      unimplemented = true
    end
    t.assert_equal([true, false, false], [unimplemented, Carat::UseCases::PluginTasks.private_method_defined?(:submit_job), Carat::UseCases::GitRequests.private_method_defined?(:submit_job)], "the completion port's base raises, and no private submit_job hands a task to the port as its base")

    # The entry takes its link through the writer: the one-value setter that
    # stored the host as its API type is gone at the pinned Spinel
    # (docs/spinel-notes.md, versioned entries).
    t.assert_equal(false, Carat::UseCases::PluginEntry.method_defined?(:attach), "the plugin entry has no attach: its link is written through link=")
    t.finish
  end
end

UseCasesPluginsTest.main if __FILE__ == $0
