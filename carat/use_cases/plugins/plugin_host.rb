require_relative "../../plugin_api"
require_relative "../../domain/editor_state"
require_relative "../../domain/buffer_list"
require_relative "../../domain/tab_list"
require_relative "../../domain/input_state"
require_relative "../../domain/plugin_ui"
require_relative "../../domain/buffer"
require_relative "../../domain/keymap"
require_relative "../../domain/mode"
require_relative "../../domain/command"
require_relative "../../domain/ex_command"
require_relative "../../ports/file_port"
require_relative "../../ports/process_port"
require_relative "../../ports/async_port"
require_relative "../outcome"
require_relative "../files/open_file"
require_relative "../files/probe_path"
require_relative "../files/resolve_inside"
require_relative "../files/make_path"
require_relative "../files/rename_path"
require_relative "../files/delete_path"
require_relative "../files/list_tree"
require_relative "../windows/split_window"
require_relative "../windows/open_side_window"
require_relative "../windows/open_float"
require_relative "../windows/close_float"
require_relative "../windows/open_tab"
require_relative "../ex/command_runner"
require_relative "plugin_entry"
require_relative "plugin_registry"
require_relative "plugin_router"
require_relative "plugin_events"
require_relative "buffer_requests"
require_relative "window_requests"
require_relative "file_requests"
require_relative "ui_requests"
require_relative "plugin_tasks"
require_relative "task_requests"
require_relative "plugin_link"
require_relative "plugin_syntax"
require_relative "../../domain/trusted_roots"

module Carat
  module UseCases
    # The plugin host as the rest of the editor sees it: it registers the
    # compiled plugins and activates each on its first trigger (an action,
    # an ex command, a buffer of its filetype, or, for a plugin with none
    # of those, the first idle after the first frame), routes plugin actions, ex commands,
    # and prompt answers to them, and delivers events, through the
    # registry, the router, and the events it is built from; each plugin
    # gets a PluginLink over the five request families, and the plugins
    # that tokenize are called through the syntax part. Events caused
    # during a plugin call are delivered after the outermost call, so
    # every entry point that may call a plugin ends by flushing them when
    # no plugin call is in progress any more. The ex command runner is
    # given already built: the plugin command handler, which routes
    # plugin commands here, is registered in its table after the host is
    # made, so nothing is attached later.
    class PluginHost
      attr_reader :state #: Domain::EditorState
      attr_reader :plugin_ui #: Domain::PluginUi
      attr_reader :registry #: PluginRegistry
      attr_reader :events #: PluginEvents
      attr_reader :probe_path #: ProbePath
      attr_reader :make_path #: MakePath
      attr_reader :rename_path #: RenamePath
      attr_reader :delete_path #: DeletePath
      attr_reader :buffer_requests #: BufferRequests
      attr_reader :window_requests #: WindowRequests
      attr_reader :file_requests #: FileRequests
      attr_reader :ui_requests #: UiRequests
      attr_reader :task_requests #: TaskRequests
      attr_reader :git_requests #: GitRequests
      attr_reader :container_requests #: ContainerRequests
      attr_reader :syntax #: PluginSyntax

      # @rbs @router: PluginRouter
      # @rbs @drawn: bool
      # @rbs @woken: bool

      # The records, the window use cases, the path probe, and the runner
      # are the editor's own, built once by the assembly; the registry, the
      # router, the events, the other path use cases, and the request
      # families are the host's parts and built here from them.
      #: (state: Domain::EditorState, buffers: Domain::BufferList, tabs: Domain::TabList, input: Domain::InputState, plugin_ui: Domain::PluginUi, files: Ports::FilePort, processes: Ports::ProcessPort, tasks: Ports::AsyncPort, containers: Ports::ContainerPort, open_file: OpenFile, probe_path: ProbePath, split_window: SplitWindow, open_side_window: OpenSideWindow, open_float: OpenFloat, close_float: CloseFloat, open_tab: OpenTab, keymap: Domain::Keymap, logs_keymap: Domain::Keymap, leader: String, runner: CommandRunner) -> void
      def initialize(state:, buffers:, tabs:, input:, plugin_ui:, files:, processes:, tasks:, containers:, open_file:, probe_path:, split_window:, open_side_window:, open_float:, close_float:, open_tab:, keymap:, logs_keymap:, leader:, runner:)
        @state = state
        @plugin_ui = plugin_ui
        @probe_path = probe_path
        resolve_inside = ResolveInside.new(files: files)
        @make_path = MakePath.new(files: files, probe_path: @probe_path, resolve_inside: resolve_inside)
        @rename_path = RenamePath.new(files: files, buffers: buffers, probe_path: @probe_path, resolve_inside: resolve_inside)
        @delete_path = DeletePath.new(files: files, buffers: buffers, probe_path: @probe_path, resolve_inside: resolve_inside)
        running = PluginTasks.new(port: tasks)
        @registry = PluginRegistry.new(state: state, buffers: buffers, tabs: tabs, plugin_ui: plugin_ui, keymap: keymap, leader: leader, running: running)
        @router = PluginRouter.new(state: state, registry: @registry, plugin_ui: plugin_ui)
        @events = PluginEvents.new(state: state, buffers: buffers, tabs: tabs, registry: @registry)
        @buffer_requests = BufferRequests.new(state: state, buffers: buffers, registry: @registry, files: files)
        @window_requests = WindowRequests.new(state: state, buffers: buffers, tabs: tabs, registry: @registry, open_file: open_file, split_window: split_window, open_tab: open_tab, open_side_window: open_side_window, open_float: open_float, close_float: close_float, files: files)
        @file_requests = FileRequests.new(files: files, processes: processes, probe_path: @probe_path, make_path: @make_path, rename_path: @rename_path, delete_path: @delete_path, list_tree: ListTree.new(files: files))
        @ui_requests = UiRequests.new(state: state, registry: @registry, files: files, plugin_ui: plugin_ui, input: input, runner: runner)
        @task_requests = TaskRequests.new(router: @router, running: running, tasks: tasks, events: @events, programs: @file_requests, processes: processes)
        @git_requests = GitRequests.new(state: state, router: @router, events: @events, tasks: tasks, processes: processes, programs: @file_requests)
        @container_requests = ContainerRequests.new(router: @router, events: @events, tasks: tasks, containers: containers, windows: @window_requests, buffers: buffers, logs_keymap: logs_keymap)
        @registry.hold_work(@container_requests)
        @syntax = PluginSyntax.new(registry: @registry)
        @drawn = false
        @woken = false
      end

      # ------------------------------------------------------ registration

      # Registers a plugin and gives it its own host.
      #: (PluginApi::Plugin) -> void
      def register(plugin)
        registered = @registry.register(plugin)
        registered.attach(PluginLink.new(name: registered.name, registry: @registry, buffer_requests: @buffer_requests, window_requests: @window_requests, file_requests: @file_requests, ui_requests: @ui_requests, task_requests: @task_requests, git_requests: @git_requests, container_requests: @container_requests))
        flush
      end

      # Prepares every registered plugin the configuration leaves enabled,
      # its options and bindings, without activating it, first deciding
      # whether their programs may run: the working directory is under a
      # root of language.trusted_roots.
      #: (Domain::Config) -> void
      def prepare_all(config)
        files = @file_requests.files
        @file_requests.trusted = Domain::TrustedRoots.cover?(config, files.cwd, files.home)
        @file_requests.roots = config
        @registry.prepare_all(config)
        flush
      end

      # The editor is idle with no key waiting: the first time after a
      # frame was drawn, activates every enabled plugin that declares no
      # trigger of its own and delivers what it caused; true when one was
      # activated, so the screen is drawn again. Later calls return at once.
      #: () -> bool
      def idle
        return false if @woken || !@drawn
        @woken = true
        woke = @registry.wake_idle
        flush
        woke
      end

      # Whether the named plugin was activated.
      #: (String) -> bool
      def active?(name)
        found = @registry.find(name)
        !found.nil? && found.active
      end

      # Activates the named plugin now, as its first trigger would; true
      # when it is enabled and active afterwards.
      #: (String) -> bool
      def activate(name)
        found = @registry.find(name)
        return false if found.nil?
        done = @registry.activate(found)
        flush
        done
      end

      #: (Integer) -> PluginEntry
      def entry(i)
        @registry.entry(i)
      end

      #: () -> Integer
      def count
        @registry.count
      end

      #: () -> Array[String]
      def errors
        @registry.errors
      end

      #: (String) -> bool
      def enabled?(name)
        @registry.enabled?(name)
      end

      #: (String) -> String
      def reason(name)
        @registry.reason(name)
      end

      #: (String) -> String
      def describe(action)
        @registry.describe(action)
      end

      # A plugin's option value as text, "" for an unknown plugin or
      # option.
      #: (String, String) -> String
      def option(name, key)
        value = @registry.option_value(name, key)
        value.nil? ? "" : value
      end

      # ----------------------------------------------------------- routing

      # Runs a plugin action and delivers what it caused; returns the
      # router's outcome, a failure when no enabled plugin declares it.
      #: (String, Domain::Command) -> Outcome
      def action(name, command)
        outcome = @router.action(name, command)
        flush
        outcome
      end

      # Every action name a registered plugin declares, enabled or not, so
      # a configuration binding of a disabled plugin's action is not
      # reported as unknown.
      #: () -> Array[String]
      def action_names
        @registry.action_names
      end

      #: (String) -> bool
      def command?(name)
        @router.command?(name)
      end

      #: (Domain::ExCommand) -> Outcome
      def command(ex_command)
        outcome = @router.command(ex_command)
        flush
        outcome
      end

      #: (String, bool) -> void
      def answer(text, cancelled)
        @router.answer(text, cancelled)
        flush
      end

      # After a key while a live prompt is open: its text, when it changed
      # since it was last reported, goes to the plugin that opened it.
      #: (Domain::EditorState) -> void
      def follow_prompt(state)
        ui = @plugin_ui
        return unless ui.prompt_live && state.mode == Domain::Mode::CMDLINE
        text = state.cmdline
        return if text == ui.prompt_seen
        ui.prompt_seen = text.dup
        @router.follow_prompt(text)
        flush
      end

      # ------------------------------------------------------------ events

      # Delivers the events of the key just handled.
      #: () -> void
      def observe
        @events.observe
      end

      # A buffer was written: reported by SaveFile, since no state
      # difference tells a write from a reload, and delivered with the
      # other events of the key, after the command that wrote it, or after
      # the outermost plugin call when a plugin's request wrote it.
      #: (Domain::Buffer) -> void
      def saved(buffer)
        @events.saved(buffer)
      end

      # The editor was drawn at a size: delivers resize when it changed.
      #: (Integer, Integer) -> void
      def resized(rows, cols)
        @drawn = true
        @events.resized(rows, cols)
        flush
      end

      private

      #: () -> void
      def flush
        @events.flush
      end
    end
  end
end
