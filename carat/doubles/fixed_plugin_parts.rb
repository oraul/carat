require_relative "../use_cases/plugins/plugin_host"

module Carat
  module Doubles
    # The plugin host over the parts the assembly builds for it, for the
    # tests that build a host without the assembly: the same parts, built
    # from the same objects in the same order, each kept in a reader a test
    # reads as the assembly's tests read the assembly's own. The host takes
    # the parts by keyword and keeps no reader.
    class FixedPluginParts
      attr_reader :host #: UseCases::PluginHost
      attr_reader :registry #: UseCases::PluginRegistry
      attr_reader :events #: UseCases::PluginEvents
      attr_reader :buffer_requests #: UseCases::BufferRequests
      attr_reader :window_requests #: UseCases::WindowRequests
      attr_reader :file_requests #: UseCases::FileRequests
      attr_reader :ui_requests #: UseCases::UiRequests
      attr_reader :task_requests #: UseCases::TaskRequests
      attr_reader :git_requests #: UseCases::GitRequests
      attr_reader :container_requests #: UseCases::ContainerRequests
      attr_reader :syntax #: UseCases::PluginSyntax

      #: (state: Domain::EditorState, buffers: Domain::BufferList, tabs: Domain::TabList, input: Domain::InputState, plugin_ui: Domain::PluginUi, files: Ports::FilePort, processes: Ports::ProcessPort, tasks: Ports::AsyncPort, containers: Ports::ContainerPort, open_file: UseCases::OpenFile, probe_path: UseCases::ProbePath, make_path: UseCases::MakePath, rename_path: UseCases::RenamePath, delete_path: UseCases::DeletePath, split_window: UseCases::SplitWindow, open_side_window: UseCases::OpenSideWindow, open_float: UseCases::OpenFloat, close_float: UseCases::CloseFloat, open_tab: UseCases::OpenTab, keymap: Domain::Keymap, leader: String, runner: UseCases::CommandRunner) -> void
      def initialize(state:, buffers:, tabs:, input:, plugin_ui:, files:, processes:, tasks:, containers:, open_file:, probe_path:, make_path:, rename_path:, delete_path:, split_window:, open_side_window:, open_float:, close_float:, open_tab:, keymap:, leader:, runner:)
        running = UseCases::PluginTasks.new(port: tasks)
        @registry = UseCases::PluginRegistry.new(state: state, buffers: buffers, tabs: tabs, plugin_ui: plugin_ui, keymap: keymap, leader: leader, running: running)
        router = UseCases::PluginRouter.new(state: state, registry: @registry, plugin_ui: plugin_ui)
        @events = UseCases::PluginEvents.new(state: state, buffers: buffers, tabs: tabs, registry: @registry)
        @buffer_requests = UseCases::BufferRequests.new(state: state, buffers: buffers, registry: @registry, files: files)
        @window_requests = UseCases::WindowRequests.new(state: state, buffers: buffers, tabs: tabs, registry: @registry, open_file: open_file, split_window: split_window, open_tab: open_tab, open_side_window: open_side_window, open_float: open_float, close_float: close_float, files: files)
        @file_requests = UseCases::FileRequests.new(files: files, processes: processes, probe_path: probe_path, make_path: make_path, rename_path: rename_path, delete_path: delete_path, list_tree: UseCases::ListTree.new(files: files))
        @ui_requests = UseCases::UiRequests.new(state: state, registry: @registry, files: files, plugin_ui: plugin_ui, input: input, runner: runner)
        @task_requests = UseCases::TaskRequests.new(router: router, running: running, tasks: tasks, events: @events, programs: @file_requests, processes: processes)
        @git_requests = UseCases::GitRequests.new(state: state, router: router, events: @events, tasks: tasks, processes: processes, programs: @file_requests)
        @container_requests = UseCases::ContainerRequests.new(router: router, events: @events, tasks: tasks, containers: containers, windows: @window_requests, buffers: buffers)
        @registry.hold_work(@container_requests)
        @syntax = UseCases::PluginSyntax.new(registry: @registry)
        @host = UseCases::PluginHost.new(state: state, plugin_ui: plugin_ui, registry: @registry, router: router, events: @events, probe_path: probe_path, make_path: make_path, rename_path: rename_path, delete_path: delete_path, buffer_requests: @buffer_requests, window_requests: @window_requests, file_requests: @file_requests, ui_requests: @ui_requests, task_requests: @task_requests, git_requests: @git_requests, container_requests: @container_requests, syntax: @syntax)
      end
    end
  end
end
