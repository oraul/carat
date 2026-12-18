require_relative "../domain/async_task"
require_relative "../domain/buffer"
require_relative "../domain/editor_state"
require_relative "../domain/container_listener"
require_relative "../ports/async_port"

module Carat
  module Adapters
    # One rebuild of a container's log rows as a task of the async port:
    # after the pause of a resize (the port's sleep) apply wraps every source
    # line of the view's page again for the width of the window that showed
    # it (Domain::ContainerListener::LogPage#rebuild) and swaps the rows in on the editor
    # thread, then puts each window that shows the view on the first row of
    # the source line its cursor was on, its screen row kept where the view
    # allows, or on the last row when it was on the last row (a followed
    # view stays followed). It changes nothing when no window shows the view any more.
    # The sources are gathered when the task applies, so a line that arrived
    # during the pause is in the rows.
    class LogTask < Domain::AsyncTask
      # @rbs @state: Domain::EditorState
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @logs: Domain::ContainerListener::LogViews
      # @rbs @view: Domain::Buffer
      # @rbs @width: Integer
      # @rbs @delay: Float
      # @rbs @done: bool

      # The log buffer the task rebuilds.
      attr_reader :view #: Domain::Buffer
      # The text width the task wraps for.
      attr_reader :width #: Integer
      # Whether the task ended and its result was applied or dropped.
      attr_reader :done #: bool

      #: (state: Domain::EditorState, tasks: Ports::AsyncPort, logs: Domain::ContainerListener::LogViews, view: Domain::Buffer, width: Integer, delay: Float) -> void
      def initialize(state:, tasks:, logs:, view:, width:, delay:)
        @state = state
        @tasks = tasks
        @logs = logs
        @view = view
        @width = width
        @delay = delay
        @done = false
      end

      #: () -> String
      def owner
        "editor"
      end

      #: () -> String
      def label
        "rebuild log view"
      end

      # Waits out the pause of a resize.
      #: () -> String
      def run
        @tasks.sleep(@delay) if @delay > 0.0
        ""
      end

      # Swaps the rows into the view when a window still shows it.
      #: (String) -> void
      def apply(result)
        @done = true
        tabs = @state.tabs
        return unless tabs.shown?(@view)
        page = @logs.page_of(@view.id)
        windows = [@state.window]
        windows.clear
        offsets = [0]
        offsets.clear
        tails = [true]
        tails.clear
        sources = [0]
        sources.clear
        t = 0
        while t < tabs.tab_count
          layout = tabs.tab_at(t).layout
          id = 0
          while id < layout.node_count
            if layout.node(id).leaf?
              window = layout.window_at(id)
              if window.buffer.equal?(@view)
                row = window.cursor.row
                windows << window
                tails << (row >= @view.line_count - 1)
                offsets << row - window.top
                sources << page.source_at(row)
              end
            end
            id += 1
          end
          t += 1
        end
        held = page.source_count
        @view.show_rows(page.rebuild(@width))
        @view.styles = page.tones
        gone = held - page.source_count
        i = 0
        while i < windows.length
          source = sources[i] - gone
          source = 0 if source < 0
          row = page.row_of(source)
          row = @view.line_count - 1 if row >= @view.line_count || tails[i]
          windows[i].cursor.move_to(row, 0)
          windows[i].scroll_top_to(row - offsets[i], @view.line_count)
          i += 1
        end
      end
    end
  end
end
