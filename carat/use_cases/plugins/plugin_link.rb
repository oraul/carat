require_relative "../../plugin_api"
require_relative "plugin_registry"
require_relative "buffer_requests"
require_relative "window_requests"
require_relative "file_requests"
require_relative "ui_requests"
require_relative "task_requests"
require_relative "git_requests"
require_relative "container_requests"

module Carat
  module UseCases
    # The host a plugin receives at activation: one per plugin, carrying
    # the plugin's name. Each request checks once that the plugin is still
    # enabled, refusing it with the reason otherwise, and forwards to the
    # request family that serves it with the plugin's name. It overrides
    # every method of PluginApi::Host; the lint test checks that. The
    # return values are described on PluginApi::Host.
    class PluginLink < PluginApi::Host
      # @rbs @name: String
      # @rbs @registry: PluginRegistry
      # @rbs @buffers: BufferRequests
      # @rbs @windows: WindowRequests
      # @rbs @files: FileRequests
      # @rbs @ui: UiRequests
      # @rbs @tasks: TaskRequests
      # @rbs @git: GitRequests
      # @rbs @containers: ContainerRequests

      #: (name: String, registry: PluginRegistry, buffer_requests: BufferRequests, window_requests: WindowRequests, file_requests: FileRequests, ui_requests: UiRequests, task_requests: TaskRequests, git_requests: GitRequests, container_requests: ContainerRequests) -> void
      def initialize(name:, registry:, buffer_requests:, window_requests:, file_requests:, ui_requests:, task_requests:, git_requests:, container_requests:)
        @name = name
        @registry = registry
        @buffers = buffer_requests
        @windows = window_requests
        @files = file_requests
        @ui = ui_requests
        @tasks = task_requests
        @git = git_requests
        @containers = container_requests
      end

      #: () -> String
      def name
        @name
      end

      # Returns a BufferView.
      #: (Integer) -> PluginApi::BufferView
      def read_buffer(buffer)
        why = refusal
        return PluginApi::BufferView.missing(why) unless why.empty?
        @buffers.read_buffer(@name, buffer)
      end

      # Returns a Response.
      # @rbs buffer: Integer
      # @rbs edits: Array[untyped] # the edit list is the plugin API's
      # @rbs return: PluginApi::Response
      def edit_buffer(buffer, edits)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @buffers.edit_buffer(@name, buffer, edits)
      end

      # Returns a Response.
      #: (Integer, Integer) -> PluginApi::Response
      def move_cursor(row, col)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @buffers.move_cursor(@name, row, col)
      end

      # Returns a WindowResponse.
      # @rbs title: String
      # @rbs side: String
      # @rbs width: Integer
      # @rbs lines: Array[String]
      # @rbs bindings: untyped # keymap lines a plugin gives, checked as strings
      # @rbs return: PluginApi::WindowResponse
      def open_scratch(title, side, width, lines, bindings)
        why = refusal
        return PluginApi::WindowResponse.failure(why) unless why.empty?
        @windows.open_scratch(@name, title, side, width, lines, bindings)
      end

      # Returns a Response.
      #: (String, Array[String]) -> PluginApi::Response
      def set_scratch_lines(title, lines)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @windows.set_scratch_lines(@name, title, lines)
      end

      # Returns a Response.
      #: (String, String, Array[String]) -> PluginApi::Response
      def set_scratch_head(title, count, hints)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @windows.set_scratch_head(@name, title, count, hints)
      end

      # Returns a Response.
      #: (String, Integer) -> PluginApi::Response
      def mark_scratch_row(title, row)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @windows.mark_scratch_row(@name, title, row)
      end

      # Returns a Response.
      #: (String) -> PluginApi::Response
      def close_scratch(title)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @windows.close_scratch(@name, title)
      end

      # Returns a WindowResponse.
      #: (Integer) -> PluginApi::WindowResponse
      def focus_window(window)
        why = refusal
        return PluginApi::WindowResponse.failure(why) unless why.empty?
        @windows.focus_window(@name, window)
      end

      # Returns a WindowResponse.
      #: (Integer, String) -> PluginApi::WindowResponse
      def open_file(window, path)
        why = refusal
        return PluginApi::WindowResponse.failure(why) unless why.empty?
        @windows.open_file(@name, window, path)
      end

      # Returns a WindowResponse.
      #: (Integer, String, bool) -> PluginApi::WindowResponse
      def open_in_split(window, path, vertical)
        why = refusal
        return PluginApi::WindowResponse.failure(why) unless why.empty?
        @windows.open_in_split(@name, window, path, vertical)
      end

      # Returns a WindowResponse.
      #: (String) -> PluginApi::WindowResponse
      def open_in_tab(path)
        why = refusal
        return PluginApi::WindowResponse.failure(why) unless why.empty?
        @windows.open_in_tab(@name, path)
      end

      # Returns a WindowResponse.
      #: (String) -> PluginApi::WindowResponse
      def open_as_tab(path)
        why = refusal
        return PluginApi::WindowResponse.failure(why) unless why.empty?
        @windows.open_as_tab(@name, path)
      end

      # Returns a Response.
      #: (String, bool) -> PluginApi::Response
      def message(text, error)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @ui.message(@name, text, error)
      end

      # Returns a Response.
      #: (String) -> PluginApi::Response
      def set_status(text)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @ui.set_status(@name, text)
      end

      # Returns a Response.
      #: (String, Integer) -> PluginApi::Response
      def set_segment(text, priority)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @ui.set_segment(@name, text, priority)
      end

      # Returns a Response.
      #: (Integer, Integer, String) -> PluginApi::Response
      def place_sign(buffer, row, icon)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @buffers.place_sign(@name, buffer, row, icon)
      end

      # Returns a Response.
      #: (Integer) -> PluginApi::Response
      def clear_signs(buffer)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @buffers.clear_signs(@name, buffer)
      end

      # Returns a Response.
      #: () -> PluginApi::Response
      def list_buffers
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @buffers.list_buffers(@name)
      end

      # Returns a Response.
      #: () -> PluginApi::Response
      def recent_files
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @buffers.recent_files(@name)
      end

      # Returns a Response.
      #: (String) -> PluginApi::Response
      def run_ex(text)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @ui.run_ex(@name, text)
      end

      # Returns a Response.
      #: (String) -> PluginApi::Response
      def list_dir(path)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @files.list_dir(@name, path)
      end

      # Returns a Response.
      #: (String, Array[String]) -> PluginApi::Response
      def list_files(root, ignore)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @files.list_files(@name, root, ignore)
      end

      # Returns a Response.
      #: (String, Integer) -> PluginApi::Response
      def read_file(path, rows)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @files.read_file(@name, path, rows)
      end

      # Returns a FileInfo.
      # @rbs path: String
      def stat(path)
        why = refusal
        return PluginApi::FileInfo.missing unless why.empty?
        @files.stat(@name, path)
      end

      # Returns a TextResponse.
      # @rbs argv: Array[String]
      def run_program(argv)
        why = refusal
        return PluginApi::TextResponse.failure(why) unless why.empty?
        @files.run_program(@name, argv)
      end

      # Returns a Response.
      #: (String, Array[String], String) -> PluginApi::Response
      def submit_task(kind, args, label)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @tasks.submit_task(@name, kind, args, label)
      end

      # Returns a Response.
      #: (Integer) -> PluginApi::Response
      def cancel_task(id)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        return @git.cancel(@name, id) if @git.transport?(@name, id)
        return @containers.cancel(@name, id) if @containers.owns?(@name, id)
        @tasks.cancel_task(@name, id)
      end

      # Returns a Response.
      #: (String) -> PluginApi::Response
      def commit(message)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @git.commit(@name, message)
      end

      # Returns a Response.
      #: (String) -> PluginApi::Response
      def transport(word)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @git.transport(@name, word)
      end

      # Returns a Response.
      #: (Array[String]) -> PluginApi::Response
      def mark_changed(paths)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @git.mark_changed(paths)
      end

      # Returns a Response.
      #: () -> PluginApi::Response
      def list_containers
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @containers.list_containers(@name)
      end

      # Returns a Response.
      #: (String, String) -> PluginApi::Response
      def control_container(verb, id)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @containers.control_container(@name, verb, id)
      end

      # Returns a LogsResponse.
      #: (String, ?String?) -> PluginApi::LogsResponse
      def follow_container_logs(id, place = nil)
        why = refusal
        return PluginApi::LogsResponse.failure(why) unless why.empty?
        return @containers.follow_container_logs(@name, id) if place.nil?
        @containers.follow_container_logs_in(@name, id, place)
      end

      # Returns a Response.
      #: (Integer, String) -> PluginApi::Response
      def filter_container_logs(buffer, pattern)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @containers.filter_container_logs(@name, buffer, pattern)
      end

      # Returns a TextResponse.
      # @rbs name: String
      def icon(name)
        why = refusal
        return PluginApi::TextResponse.failure(why) unless why.empty?
        @ui.icon(@name, name)
      end

      # Returns a TextResponse.
      # @rbs name: String
      def option(name)
        why = refusal
        return PluginApi::TextResponse.failure(why) unless why.empty?
        @ui.option(@name, name)
      end

      # Returns a TextResponse.
      #: () -> PluginApi::TextResponse
      def working_directory
        why = refusal
        return PluginApi::TextResponse.failure(why) unless why.empty?
        @ui.working_directory(@name)
      end

      # Returns a WindowResponse.
      #: () -> PluginApi::WindowResponse
      def editing_window
        why = refusal
        return PluginApi::WindowResponse.failure(why) unless why.empty?
        @windows.editing_window(@name)
      end

      # Returns a WindowResponse.
      #: (String) -> PluginApi::WindowResponse
      def scratch_window(title)
        why = refusal
        return PluginApi::WindowResponse.failure(why) unless why.empty?
        @windows.scratch_window(@name, title)
      end

      # Returns a WindowResponse.
      #: (PluginApi::FloatOptions, Array[String]) -> PluginApi::WindowResponse
      def open_float(options, lines)
        why = refusal
        return PluginApi::WindowResponse.failure(why) unless why.empty?
        @windows.open_float(@name, options, lines)
      end

      # Returns a Response.
      #: (Integer, Integer, Integer) -> PluginApi::Response
      def move_float(window, row, col)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @windows.move_float(@name, window, row, col)
      end

      # Returns a Response.
      #: (Integer, Array[String], String) -> PluginApi::Response
      def set_float_lines(window, lines, title)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @windows.set_float_lines(@name, window, lines, title)
      end

      # Returns a Response.
      #: (Integer, Integer, Array[Integer]) -> PluginApi::Response
      def style_float(window, selected, spans)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @windows.style_float(@name, window, selected, spans)
      end

      # Returns a Response.
      #: (Integer, String) -> PluginApi::Response
      def set_float_border(window, style)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @windows.set_float_border(@name, window, style)
      end

      # Returns a Response.
      #: (Integer, String) -> PluginApi::Response
      def set_float_footer(window, text)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @windows.set_float_footer(@name, window, text)
      end

      # Returns a Response.
      # @rbs side: String
      def side_width(side)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @windows.side_width(@name, side)
      end

      # Returns a FloatFrame.
      #: (bool) -> PluginApi::FloatFrame
      def float_frame(border)
        why = refusal
        return PluginApi::FloatFrame.failure(why) unless why.empty?
        @windows.float_frame(@name, border == true)
      end

      # Returns a Response.
      #: (Integer) -> PluginApi::Response
      def close_float(window)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @windows.close_float(@name, window)
      end

      # Returns a Response.
      #: (String, String) -> PluginApi::Response
      def make_file(root, path)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @files.make_file(@name, root, path)
      end

      # Returns a Response.
      #: (String, String) -> PluginApi::Response
      def make_dir(root, path)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @files.make_dir(@name, root, path)
      end

      # Returns a Response.
      #: (String, String, String) -> PluginApi::Response
      def rename_path(root, path, name)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @files.rename_path(@name, root, path, name)
      end

      # Returns a Response.
      #: (String, String) -> PluginApi::Response
      def delete_path(root, path)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @files.delete_path(@name, root, path)
      end

      # Returns a Response.
      #: (String, String, String) -> PluginApi::Response
      def prompt(id, text, initial)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @ui.prompt(@name, id, text, initial)
      end

      # Returns a Response.
      #: (String, String, String, Array[String]) -> PluginApi::Response
      def live_prompt(id, text, initial, bindings)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @ui.live_prompt(@name, id, text, initial, bindings)
      end

      # Returns a Response.
      #: (Integer) -> PluginApi::Response
      def float_prompt(window)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        return PluginApi::Response.failure("No float #{window}") unless @windows.holds_float?(@name, window)
        @ui.float_prompt(@name, window)
      end

      # Returns a Response.
      #: () -> PluginApi::Response
      def close_prompt
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @ui.close_prompt(@name)
      end

      # Returns a Response whose number is the group's id.
      #: (String) -> PluginApi::Response
      def syntax_group(name)
        why = refusal
        return PluginApi::Response.failure(why) unless why.empty?
        @ui.syntax_group(@name, name)
      end

      private

      # Why a request of this plugin is refused, "" while it is enabled.
      #: () -> String
      def refusal
        @registry.refusal(@name)
      end
    end
  end
end
