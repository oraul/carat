require_relative "../domain/buffer"
require_relative "../domain/editor_state"
require_relative "../ports/async_port"
require_relative "../use_cases/docs/format_reading"
require_relative "reading_task"
require_relative "../domain/layout"
require_relative "../domain/async_task"
require_relative "../domain/container_listener"

module Carat
  module Adapters
    # Starts the rebuilds of the reading views, from the frame
    # (EditorAssembly#render calls watch after the layout): for each reading
    # view a window of the current tab shows, once, in the first window that
    # shows it, a width other than the one the view was built for starts a
    # rebuild after RESIZE_SECONDS, and a write of its source since it was
    # built (the source's saved_change moved) starts one at once, both as
    # a ReadingTask of the async port. The views keep one task each: a newer
    # rebuild cancels the older through the port, a resize back to the width
    # the view holds cancels the pending one, and a task whose view no
    # window shows any more (q, <leader>dr, :bd, a buffer switch) is
    # cancelled, its result never applied. A key starts none: only the frame
    # asks, and only a width or a write is a reason. The rebuild of a container's
    # log rows is the same kind of work and is nested here: LogRebuild starts it
    # and LogTask is it.
    class ReadingRebuild
      RESIZE_SECONDS = 0.15
      private_constant :RESIZE_SECONDS

      # @rbs @state: Domain::EditorState
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @format_reading: UseCases::FormatReading
      # @rbs @jobs: Array[untyped] # a list of program objects behind a typed reader
      # @rbs @ids: Array[Integer]

      attr_reader :state #: Domain::EditorState
      attr_reader :tasks #: Ports::AsyncPort
      attr_reader :format_reading #: UseCases::FormatReading

      #: (state: Domain::EditorState, tasks: Ports::AsyncPort, format_reading: UseCases::FormatReading) -> void
      def initialize(state:, tasks:, format_reading:)
        @state = state
        @tasks = tasks
        @format_reading = format_reading
        @jobs = []
        @ids = []
      end

      # Looks at the reading views of the current tab and the tasks that run.
      #: () -> void
      def watch
        prune unless @jobs.empty?
        layout = @state.tab.layout
        id = 0
        while id < layout.node_count
          if layout.node(id).leaf?
            window = layout.window_at(id)
            view = window.buffer
            look(view, window.width) if view.reading? && first_window?(layout, id, view)
          end
          id += 1
        end
      end

      private

      # Whether no leaf before id shows the view.
      #: (Domain::Layout, Integer, Domain::Buffer) -> bool
      def first_window?(layout, id, view)
        before = 0
        while before < id
          return false if layout.node(before).leaf? && layout.window_at(before).buffer.equal?(view)
          before += 1
        end
        true
      end

      # Drops the tasks that ended and cancels those whose view no window
      # shows.
      #: () -> void
      def prune
        i = @jobs.length - 1
        while i >= 0
          job = job_at(i)
          if job.done
            forget(i)
          elsif !@state.tabs.shown?(job.view)
            drop(i)
          end
          i -= 1
        end
      end

      # The index of the task of the view, -1 for none.
      #: (Domain::Buffer) -> Integer
      def job_of(view)
        i = 0
        while i < @jobs.length
          return i if job_at(i).view.equal?(view)
          i += 1
        end
        -1
      end

      # The task at the index.
      #: (Integer) -> ReadingTask
      def job_at(index)
        @jobs[index]
      end

      #: (Integer) -> void
      def forget(index)
        @jobs.delete_at(index)
        @ids.delete_at(index)
      end

      # Cancels the task at the index through the port and forgets it.
      #: (Integer) -> void
      def drop(index)
        @tasks.cancel(@ids[index])
        forget(index)
      end

      # Starts a rebuild of the view when its width or its source's write
      # asks for one the running task does not already cover.
      #: (Domain::Buffer, Integer) -> void
      def look(view, width)
        source = view.origin
        return nil if source.nil?
        at = job_of(view)
        if view.built_width == width && view.built_save == source.saved_change
          drop(at) if at >= 0 && job_at(at).width != view.built_width
          return nil
        end
        return nil if at >= 0 && job_at(at).width == width
        delay = view.built_width == width ? 0.0 : RESIZE_SECONDS
        drop(at) if at >= 0
        task = ReadingTask.new(state: @state, tasks: @tasks, format_reading: @format_reading, view: view, source: source, width: width, delay: delay)
        @ids.push(@tasks.submit(task))
        @jobs.push(task)
        nil
      end

      # One rebuild of a container's log rows as a task of the async port:
      # after the pause of a resize (the port's sleep) apply wraps every
      # source line of the view's page again for the width of the window that
      # showed it (Domain::ContainerListener::LogPage#rebuild) and swaps the
      # rows in on the editor thread, then puts each window that shows the
      # view on the first row of the source line its cursor was on, its
      # screen row kept where the view allows, or on the last row when it was
      # on the last row (a followed view stays followed). It changes nothing
      # when no window shows the view any more. The sources are gathered when
      # the task applies, so a line that arrived during the pause is in the
      # rows.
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

      # Starts the rebuilds of the log rows, from the frame (EditorAssembly#render
      # calls watch after the layout, beside ReadingRebuild): for each log
      # buffer a window of the current tab shows, once, in the first window
      # that shows it, a text width other than the one its page was wrapped for
      # starts a rebuild after RESIZE_SECONDS, as a LogTask of the async port.
      # A log keeps one task: a newer resize cancels the older through the
      # port, a resize back to the width the page holds cancels the pending
      # one, and a task whose log no window shows any more (q, :bd, a buffer
      # switch) is cancelled, its result never applied. A key starts none:
      # only the frame asks, and only a width is a reason. Nothing is
      # allocated for a frame that finds no change.
      class LogRebuild
        RESIZE_SECONDS = 0.15
        private_constant :RESIZE_SECONDS

        # @rbs @state: Domain::EditorState
        # @rbs @tasks: Ports::AsyncPort
        # @rbs @logs: Domain::ContainerListener::LogViews
        # @rbs @jobs: Array[LogTask]
        # @rbs @ids: Array[Integer]

        attr_reader :state #: Domain::EditorState
        attr_reader :tasks #: Ports::AsyncPort
        attr_reader :logs #: Domain::ContainerListener::LogViews

        #: (state: Domain::EditorState, tasks: Ports::AsyncPort, logs: Domain::ContainerListener::LogViews) -> void
        def initialize(state:, tasks:, logs:)
          @state = state
          @tasks = tasks
          @logs = logs
          @jobs = []
          @ids = []
        end

        # Looks at the log buffers of the current tab and the tasks that run.
        #: () -> void
        def watch
          prune unless @jobs.empty?
          layout = @state.tab.layout
          options = @state.options
          id = 0
          while id < layout.node_count
            if layout.node(id).leaf?
              window = layout.window_at(id)
              view = window.buffer
              look(view, window.text_width(options)) if view.logged && first_window?(layout, id, view)
            end
            id += 1
          end
        end

        private

        # Whether no leaf before id shows the view.
        #: (Domain::Layout, Integer, Domain::Buffer) -> bool
        def first_window?(layout, id, view)
          before = 0
          while before < id
            return false if layout.node(before).leaf? && layout.window_at(before).buffer.equal?(view)
            before += 1
          end
          true
        end

        # Drops the tasks that ended and cancels those whose log no window
        # shows.
        #: () -> void
        def prune
          i = @jobs.length - 1
          while i >= 0
            job = job_at(i)
            if job.done
              forget(i)
            elsif !@state.tabs.shown?(job.view)
              drop(i)
            end
            i -= 1
          end
        end

        # The index of the task of the view, -1 for none.
        #: (Domain::Buffer) -> Integer
        def job_of(view)
          i = 0
          while i < @jobs.length
            return i if job_at(i).view.equal?(view)
            i += 1
          end
          -1
        end

        # The task at the index.
        #: (Integer) -> LogTask
        def job_at(index)
          @jobs[index]
        end

        #: (Integer) -> void
        def forget(index)
          kept = []
          ids = []
          i = 0
          while i < @jobs.length
            if i != index
              kept << @jobs[i]
              ids << @ids[i]
            end
            i += 1
          end
          @jobs = kept
          @ids = ids
        end

        # Cancels the task at the index through the port and forgets it.
        #: (Integer) -> void
        def drop(index)
          @tasks.cancel(@ids[index])
          forget(index)
        end

        # Starts a rebuild of the view when its width asks for one the
        # running task does not already cover.
        #: (Domain::Buffer, Integer) -> void
        def look(view, width)
          at = job_of(view)
          if @logs.page_of(view.id).width == width
            drop(at) if at >= 0
            return
          end
          return if at >= 0 && job_at(at).width == width
          drop(at) if at >= 0
          task = LogTask.new(state: @state, tasks: @tasks, logs: @logs, view: view, width: width, delay: RESIZE_SECONDS)
          @ids.push(@tasks.submit(task))
          @jobs.push(task)
          nil
        end
      end
    end
  end
end
