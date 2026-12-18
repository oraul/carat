require_relative "../domain/buffer"
require_relative "../domain/editor_state"
require_relative "../domain/container_listener"
require_relative "../ports/async_port"
require_relative "log_task"

module Carat
  module Adapters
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
