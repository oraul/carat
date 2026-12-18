require_relative "../domain/buffer"
require_relative "../domain/editor_state"
require_relative "../ports/async_port"
require_relative "../use_cases/docs/format_reading"
require_relative "reading_task"
require_relative "../domain/layout"
require_relative "../domain/async_task"
require_relative "../domain/container_listener"
require_relative "../domain/search"
require_relative "../domain/search_budget"
require_relative "../domain/last_search"
require_relative "../domain/vim_pattern"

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
      #
      # The same task filters the page by record when it is made with a text
      # (the 2.28 request filter_container_logs, which the page keeps as the
      # text it wants): run plans the records in slices of SLICE sources,
      # parking between them, under a search budget of its own, and apply
      # finishes the plan for the lines that arrived since, then swaps the
      # rows of the records that hold the text in and puts the windows on
      # their source lines in the same way; a plan the budget could not pay
      # for ends with E363 and leaves the page as it was.
      class LogTask < Domain::AsyncTask
        SLICE = 1000
        STOPPED = "stopped"
        private_constant :SLICE, :STOPPED

        # @rbs @state: Domain::EditorState
        # @rbs @tasks: Ports::AsyncPort
        # @rbs @logs: Domain::ContainerListener::LogViews
        # @rbs @last_search: Domain::LastSearch
        # @rbs @view: Domain::Buffer
        # @rbs @width: Integer
        # @rbs @delay: Float
        # @rbs @text: String
        # @rbs @filtering: bool
        # @rbs @left: Integer
        # @rbs @done: bool

        # The log buffer the task rebuilds.
        attr_reader :view #: Domain::Buffer
        # The text width the task wraps for.
        attr_reader :width #: Integer
        # Whether the task ended and its result was applied or dropped.
        attr_reader :done #: bool
        # The text the task filters by, "" for a task of a width.
        attr_reader :text #: String
        # Whether the task filters the page by its text.
        attr_reader :filtering #: bool

        # Makes the text of a filter the last search, its matches shown, or
        # hides the last search when the text is empty (a log that shows no
        # filter has none to tint).
        #: (Domain::LastSearch, String) -> void
        def self.search(last_search, text)
          if text.empty?
            last_search.hide
          else
            last_search.remember(Domain::VimPattern.compile_search(Domain::VimPattern.escape(text), true, true, "", false), true)
          end
          last_search.clear_tally
          nil
        end

        #: (state: Domain::EditorState, tasks: Ports::AsyncPort, logs: Domain::ContainerListener::LogViews, last_search: Domain::LastSearch, view: Domain::Buffer, width: Integer, delay: Float, text: String, filtering: bool) -> void
        def initialize(state:, tasks:, logs:, last_search:, view:, width:, delay:, text:, filtering:)
          @state = state
          @tasks = tasks
          @logs = logs
          @last_search = last_search
          @view = view
          @width = width
          @delay = delay
          @text = text
          @filtering = filtering
          @left = Domain::SearchBudget::SEARCH
          @done = false
        end

        #: () -> String
        def owner
          "editor"
        end

        #: () -> String
        def label
          @filtering ? "filter log view" : "rebuild log view"
        end

        # Waits out the pause of a resize, or plans the records of a filter
        # in slices, parking between them.
        #: () -> String
        def run
          return plan_records if @filtering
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
          return if @filtering && !filtered?(page, result)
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
                  tails << (row >= @view.line_count - 1 && page.shown_count > 0)
                  offsets << row - window.top
                  sources << page.source_at(row)
                end
              end
              id += 1
            end
            t += 1
          end
          held = page.source_count
          @view.show_rows(@filtering ? page.refilter(page.width, @text) : page.rebuild(@width))
          @view.styles = page.tones
          head = @logs.head_of(@view.id)
          head.read(page.filter, page.shown_count, page.source_count) if head.shown?
          gone = held - page.source_count
          page.keep(sources[0] - gone) if page.shown_count == 0 && sources.length > 0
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
          count_matches if @filtering
        end

        private

        # Counts the matches of the filter's text in the rows shown, under a
        # search budget of its own, and notes the place of the cursor's among
        # them for the command line to show (LastSearch#tallied), or notes
        # none: for the empty text, a window of another buffer, and a count
        # the budget stops.
        #: () -> void
        def count_matches
          last = @last_search
          last.clear_tally
          return if @text.empty?
          window = @state.window
          return unless window.buffer.equal?(@view)
          cursor = window.cursor
          budget = Domain::SearchBudget.new(left: Domain::SearchBudget::SEARCH)
          placed = Domain::Search.tally(@view, last.compiled, cursor.row, cursor.col, budget)
          last.tallied(cursor.row, cursor.col, placed[0], placed[1]) if placed[1] > 0
          nil
        end

        # Plans the records of the page for the text, slice by slice.
        #: () -> String
        def plan_records
          page = @logs.page_of(@view.id)
          page.plan_start
          while page.planned < page.source_count
            @left = page.plan_slice(@text, SLICE, @left)
            return STOPPED if @left < 0
            @tasks.pass
          end
          ""
        end

        # Whether the page may show the plan: the text is still the one it
        # wants and the plan, finished for the lines that arrived since, was
        # paid for; else the page stays as it was, and a plan the budget
        # stopped says E363 and gives the wanted text up.
        #: (Domain::ContainerListener::LogPage, String) -> bool
        def filtered?(page, result)
          return false unless page.wanted == @text
          left = @left
          if result != STOPPED && left >= 0 && page.planned < page.source_count
            left = page.plan_slice(@text, page.source_count, left)
          end
          return true if result != STOPPED && left >= 0
          page.want(page.filter)
          LogTask.search(@last_search, page.filter)
          @state.show(Domain::Search::STOPPED, true)
          false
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
        # @rbs @last_search: Domain::LastSearch
        # @rbs @jobs: Array[LogTask]
        # @rbs @ids: Array[Integer]

        attr_reader :state #: Domain::EditorState
        attr_reader :tasks #: Ports::AsyncPort
        attr_reader :logs #: Domain::ContainerListener::LogViews
        attr_reader :last_search #: Domain::LastSearch

        #: (state: Domain::EditorState, tasks: Ports::AsyncPort, logs: Domain::ContainerListener::LogViews, last_search: Domain::LastSearch) -> void
        def initialize(state:, tasks:, logs:, last_search:)
          @state = state
          @tasks = tasks
          @logs = logs
          @last_search = last_search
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
        # running task does not already cover. A filter task still running
        # for a text the page no longer wants is cancelled, and the last
        # search is the filter the page shows again.
        #: (Domain::Buffer, Integer) -> void
        def look(view, width)
          at = job_of(view)
          page = @logs.page_of(view.id)
          if page.asked?
            return if at >= 0 && job_at(at).filtering && job_at(at).text == page.wanted
            drop(at) if at >= 0
            ask(view, page)
            return
          end
          if at >= 0 && job_at(at).filtering
            drop(at)
            LogTask.search(@last_search, page.filter)
            at = -1
          end
          if page.width == width
            drop(at) if at >= 0
            return
          end
          return if at >= 0 && job_at(at).width == width
          drop(at) if at >= 0
          task = LogTask.new(state: @state, tasks: @tasks, logs: @logs, last_search: @last_search, view: view, width: width, delay: RESIZE_SECONDS, text: "", filtering: false)
          @ids.push(@tasks.submit(task))
          @jobs.push(task)
          nil
        end

        # Starts the filter of the view for the text its page wants, which
        # becomes the last search (its matches shown, none when the text is
        # empty), the older task of the view already cancelled.
        #: (Domain::Buffer, Domain::ContainerListener::LogPage) -> void
        def ask(view, page)
          text = page.wanted
          LogTask.search(@last_search, text)
          task = LogTask.new(state: @state, tasks: @tasks, logs: @logs, last_search: @last_search, view: view, width: page.width, delay: 0.0, text: text, filtering: true)
          @ids.push(@tasks.submit(task))
          @jobs.push(task)
          nil
        end
      end
    end
  end
end
