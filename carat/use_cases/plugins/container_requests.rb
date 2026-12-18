require_relative "../../plugin_api"
require_relative "../../ports/async_port"
require_relative "../../ports/container_port"
require_relative "../../domain/container_listener"
require_relative "plugin_router"
require_relative "plugin_events"
require_relative "plugin_work"
require_relative "container_answer"
require_relative "container_log_view"
require_relative "window_requests"
require_relative "ui_requests"
require_relative "../windows/close_float"
require_relative "../windows/open_tab"
require_relative "../files/open_file"
require_relative "../files/probe_path"
require_relative "../files/resolve_inside"
require_relative "../../domain/path_info"
require_relative "../../domain/path_policy"
require_relative "../../domain/last_search"
require_relative "../../domain/key_hints"
require_relative "../../domain/registers"
require_relative "../../domain/messages"
require_relative "../actions/action_handler"
require_relative "../actions/action_table"
require_relative "../../domain/buffer_list"
require_relative "../../domain/layout"
require_relative "../../domain/window"
require_relative "../../domain/keymap"

module Carat
  module UseCases
    # The container requests of the plugin API: list_containers and
    # control_container, which take a verb and an id and nothing else, so a
    # plugin names no program, option, or argument list: the port builds
    # them, and refuses an id that is not 12 to 64 hexadecimal digits. Each
    # request is a task of the container port, answered to a ContainerAnswer
    # that delivers the result to the plugin on the editor thread; the
    # response's number is the port's task id, which cancel_task cancels on
    # the async port. A plugin holds at most MAX_PER_PLUGIN requests in
    # flight, as it holds that many tasks. follow_container_logs is the
    # third: it takes an id (and from 2.27 a place) alone too, asks the port
    # for the container's logs, and shows the job's lines in a read-only
    # buffer of the plugin (a ContainerLogView): in the right slot, titled
    # after the id's first TITLE_DIGITS digits, for the 2.25 form, and as a
    # tab named after the container (ContainerLogView::ContainerNames) for
    # the place "tab" (a name another buffer of the plugin already bears takes
    # the id's first TITLE_DIGITS digits after it); a
    # second follow of the same container shows that buffer, its tab
    # focused, while its job runs and starts a new job in it after the job
    # ended. The buffer of a tab or a split has the editor's keymap of the
    # keymap.logs lines (q, G, <C-d>, <C-u>, /, n, and N, bound to core
    # actions), the 2.25 form's right slot its empty one. The plugin link has checked that the plugin is enabled. A
    # plugin disabled or deactivated has every request and view of it
    # cancelled on the async port and stopped (cancel_all), as its tasks are.
    class ContainerRequests < PluginWork
      VERBS = ["start", "stop", "restart"]
      MAX_PER_PLUGIN = 16
      REFUSED = "The container request was refused"
      TITLE_DIGITS = 12
      PANEL_TITLE = "containers"
      PLACES = ["tab", "split"]
      FILTER_BYTES = 256
      MESSAGE_BYTES = 200
      RESTARTING = "restarting"
      private_constant :VERBS, :MAX_PER_PLUGIN, :REFUSED, :TITLE_DIGITS, :PANEL_TITLE, :PLACES, :FILTER_BYTES, :MESSAGE_BYTES, :RESTARTING

      # @rbs @router: PluginRouter
      # @rbs @events: PluginEvents
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @containers: Ports::ContainerPort
      # @rbs @windows: WindowRequests
      # @rbs @buffers: Domain::BufferList
      # @rbs @running: Array[ContainerAnswer]
      # @rbs @restarts: Array[LogRestart]
      # @rbs @views: Array[ContainerLogView]
      # @rbs @names: ContainerLogView::ContainerNames
      # @rbs @asked: Domain::ContainerListener?
      # @rbs @logs_keymap: Domain::Keymap
      # @rbs @logs: Domain::ContainerListener::LogViews

      #: (router: PluginRouter, events: PluginEvents, tasks: Ports::AsyncPort, containers: Ports::ContainerPort, windows: WindowRequests, buffers: Domain::BufferList, logs_keymap: Domain::Keymap, logs: Domain::ContainerListener::LogViews) -> void
      def initialize(router:, events:, tasks:, containers:, windows:, buffers:, logs_keymap:, logs:)
        @router = router
        @events = events
        @tasks = tasks
        @containers = containers
        @windows = windows
        @buffers = buffers
        @logs_keymap = logs_keymap
        @logs = logs
        @running = []
        @restarts = []
        @views = []
        @names = ContainerLogView::ContainerNames.new
        @asked = nil
      end

      # Asks the port for the list on the plugin's behalf; the response's
      # number is the task's id.
      #: (String) -> PluginApi::Response
      def list_containers(name)
        return PluginApi::Response.failure(PluginApi::TASKS_FULL) unless room?(name)
        answer = ContainerAnswer.new(router: @router, events: @events, names: @names, owner: name)
        submitted(answer, @containers.list(as_listener(answer)))
      end

      # Asks the port to start, stop, or restart the container of the id.
      #: (String, String, String) -> PluginApi::Response
      def control_container(name, verb, id)
        return PluginApi::Response.failure("No container verb #{verb}") unless VERBS.include?(verb)
        return PluginApi::Response.failure(PluginApi::TASKS_FULL) unless room?(name)
        answer = ContainerAnswer.new(router: @router, events: @events, names: @names, owner: name)
        task = 0
        if verb == "start"
          task = @containers.start(id.dup, as_listener(answer))
        elsif verb == "stop"
          task = @containers.stop(id.dup, as_listener(answer))
        else
          task = @containers.restart(id.dup, as_listener(answer))
        end
        submitted(answer, task)
      end

      # Follows the container's logs for the plugin: shows the buffer of a
      # job that runs, else asks the port for the logs and opens the buffer
      # (emptied when the container's logs were shown before) in the right
      # slot. The response carries the task's id and the buffer's id.
      #: (String, String) -> PluginApi::LogsResponse
      def follow_container_logs(name, id)
        follow_in(name, id, "right")
      end

      # The 2.27 form: follows the logs in the place the plugin names, tab
      # or split; any other word is refused with the reason and opens
      # nothing.
      #: (String, String, String) -> PluginApi::LogsResponse
      def follow_container_logs_in(name, id, place)
        return PluginApi::LogsResponse.failure("No place #{place}: tab or split") unless PLACES.include?(place)
        follow_in(name, id, place)
      end

      # The 2.28 request: keeps the pattern on the page of the plugin's log
      # buffer with the id and answers, nothing else (O(1) in the pattern's
      # length, no scan: the frame starts the task that rebuilds the rows). A
      # buffer that is no log of the plugin, and a pattern over FILTER_BYTES,
      # fail with the reason.
      #: (String, Integer, String) -> PluginApi::Response
      def filter_container_logs(name, buffer, pattern)
        target = @buffers.with_id(buffer)
        return PluginApi::Response.failure("No log buffer #{buffer}") if target.nil? || target.owner != name || !target.logged
        return PluginApi::Response.failure("The filter is at most #{FILTER_BYTES} bytes") if pattern.bytesize > FILTER_BYTES
        @logs.page_of(buffer).want(pattern.dup)
        PluginApi::Response.success("", 0)
      end

      # Settles the host's filter prompt of the log buffer when it ends: the
      # text typed, else the placeholder the prompt showed, becomes the
      # filter on enter, and the filter that stood when the prompt opened
      # comes back on escape. Answers the request's response, so the host can
      # say a text over FILTER_BYTES in the message row.
      #: (String, Integer, String, String, String, bool) -> PluginApi::Response
      def finish_filter(owner, buffer, text, hint, before, cancelled)
        wanted = before
        wanted = text.empty? ? hint : text unless cancelled
        filter_container_logs(owner, buffer, wanted)
      end

      # The host's restart of the container a log tab follows (the key r of
      # the log tab, logs.restart): asks the port to restart it as the panel's
      # r does, with the id the tab's head holds and nothing else, and makes
      # the head's state read restarting until the task ends (LogRestart),
      # which then says the result in the message row and reads the list
      # again. Returns "" when the task was submitted, else the reason it was
      # not: the plugin has no room, the port refused it, or the buffer is no
      # log. A restart already running asks the port nothing more.
      #: (String, Integer, UiRequests) -> String
      def restart_log(name, buffer, ui)
        head = @logs.head_of(buffer)
        return "containers: No log buffer #{buffer}" unless head.shown?
        return "" if head.working
        return "containers: #{PluginApi::TASKS_FULL}" unless room?(name)
        restart = LogRestart.new(names: @names, owner: name, logs: @logs, buffer: buffer, container: head.container.dup, ui: ui, requests: self)
        task = @containers.restart(head.container.dup, restart_listener(restart))
        if task <= 0
          why = restart.failure
          return "containers: #{why.empty? ? REFUSED : ContainerLogView::ContainerText.clean(why, MESSAGE_BYTES)}"
        end
        restart.arm(task)
        @restarts << restart
        head.working = true
        head.state = RESTARTING
        ""
      end

      # Follows the logs of the container again into the log tab of the buffer
      # when its follow ended (the head reads ended), once its restart went
      # well: the same call as the plugin's follow in the place the buffer is
      # in, a tab or a split, so the buffer of the earlier job is shown again,
      # emptied, with a new head and page, and the tool's replay of the
      # history fills it, no line twice. A follow that still runs is left to
      # run, and a log whose buffer is closed is not opened again.
      #: (String, Integer, String) -> void
      def refollow_log(name, buffer, container)
        head = @logs.head_of(buffer)
        return unless head.shown? && head.follow == Domain::ContainerListener::LogHead::ENDED
        target = @buffers.with_id(buffer)
        return if target.nil?
        follow_container_logs_in(name, container, target.tabbed ? "tab" : "split")
        nil
      end

      # Reads the container list for the restart that went well, so the
      # head row reads the state the list gives; the restart is armed again
      # under the list's task.
      #: (LogRestart) -> void
      def relist(restart)
        task = @containers.list(restart_listener(restart))
        if task <= 0
          restart.rest
        else
          restart.arm(task)
        end
        nil
      end

      # Whether the id is a container request of the plugin in flight.
      #: (String, Integer) -> bool
      def owns?(name, id)
        !find(name, id).nil? || !find_view(name, id).nil?
      end

      # Cancels the plugin's own request with the id on the async port: it
      # tells nothing more. Failed with "No task N" for any other id. The
      # plugin cancels a log's job as the buffer_close event names its
      # buffer, so the head and the page of each log closed by then are let
      # go first, whatever the id is.
      #: (String, Integer) -> PluginApi::Response
      def cancel(name, id)
        forget_closed
        view = find_view(name, id)
        unless view.nil?
          @tasks.cancel(id)
          view.stop
          prune
          return PluginApi::Response.success("", id)
        end
        answer = find(name, id)
        return PluginApi::Response.failure("No task #{id}") if answer.nil?
        @tasks.cancel(id)
        answer.stop
        prune
        PluginApi::Response.success("", id)
      end

      # Cancels every request and every logs job of the plugin on the async
      # port and stops each, as the plugin is disabled or deactivated.
      #: (String) -> void
      def cancel_all(owner)
        forget_closed
        i = 0
        while i < @running.length
          answer = @running[i]
          if !answer.done? && answer.owned_by?(owner)
            answer.cancel_on(@tasks)
            answer.stop
          end
          i += 1
        end
        i = 0
        while i < @restarts.length
          restart = @restarts[i]
          if !restart.done? && restart.owned_by?(owner)
            restart.cancel_on(@tasks)
            restart.stop
          end
          i += 1
        end
        i = 0
        while i < @views.length
          view = @views[i]
          if !view.done? && view.owned_by?(owner)
            view.cancel_on(@tasks)
            view.stop
          end
          i += 1
        end
        prune
        nil
      end

      # Shows the buffer of the plugin's job following the container, or
      # starts the job and opens its buffer in the place, "right" for the
      # 2.25 form, "tab" or "split" for the 2.27 one.
      #: (String, String, String) -> PluginApi::LogsResponse
      def follow_in(name, id, place)
        at = following(name, id)
        if at >= 0
          running = view_at(at)
          shown = @windows.scratch_window(name, running.buffer.title).window
          if shown > 0
            @windows.focus_window(name, shown)
            return running.logs_response
          end
          if running.buffer.tabbed && @windows.show_scratch_tab(name, running.buffer.title).ok
            return running.logs_response
          end
          running.cancel_on(@tasks)
          running.stop
        end
        return PluginApi::LogsResponse.failure(PluginApi::TASKS_FULL) unless room?(name)
        view = ContainerLogView.new(events: @events, owner: name, container: id.dup, names: @names, logs: @logs)
        task = @containers.logs(id.dup, view_listener(view))
        if task <= 0
          why = view.failure
          return PluginApi::LogsResponse.failure(why.empty? ? REFUSED : why)
        end
        opened = open_logs(name, id, view, place)
        unless opened.empty?
          @tasks.cancel(task)
          view.stop
          return PluginApi::LogsResponse.failure(opened)
        end
        buffer = view.buffer
        view.arm(task, buffer)
        @views << view
        PluginApi::LogsResponse.success(task, buffer.id)
      end

      private

      # The answer typed as the port's listener: a value passed to the port
      # takes its own class in the double's entry otherwise, and the
      # dispatch casts it to the base (docs/spinel-notes.md, Open, f34005bf),
      # so it goes through a member declared as the base.
      #: (ContainerAnswer) -> Domain::ContainerListener
      def as_listener(answer)
        @asked = answer
        asked = @asked
        asked.nil? ? Domain::ContainerListener.new : asked
      end

      # The restart typed as the port's listener, as as_listener does.
      #: (LogRestart) -> Domain::ContainerListener
      def restart_listener(restart)
        @asked = restart
        asked = @asked
        asked.nil? ? Domain::ContainerListener.new : asked
      end

      # The view typed as the port's listener, as as_listener does.
      #: (ContainerLogView) -> Domain::ContainerListener
      def view_listener(view)
        @asked = view
        asked = @asked
        asked.nil? ? Domain::ContainerListener.new : asked
      end

      # Opens the logs' buffer of the container in the place, empty, the
      # buffer of an earlier job unlocked first so its lines can be
      # replaced; "" when it opened, else the reason it did not. The place
      # "right" is the 2.25 form's, the buffer titled "logs" and the id's
      # first TITLE_DIGITS digits; the buffer of "tab" or "split" is titled
      # after the container's name, as the host's lists gave it, never its
      # id, and "split" opens it in the right edge slot of Layout.log_width
      # columns. The view takes the buffer whatever came of it, locked again.
      #: (String, String, ContainerLogView, String) -> String
      def open_logs(name, id, view, place)
        forget_closed
        title = place == "right" ? "logs #{id[0, TITLE_DIGITS]}" : log_title(name, id)
        old = @buffers.scratch_for(name, title)
        old.locked = "" unless old.nil?
        none = [""]
        none.clear
        if place == "tab"
          opened = @windows.open_scratch_tab(name, title, [""], none)
        elsif place == "split"
          opened = @windows.open_scratch(name, title, "right", Domain::Layout.log_width(@windows.screen_cols), [""], none)
        else
          opened = @windows.open_scratch(name, title, "right", @windows.side_width(name, "right").number, [""], none)
        end
        buffer = @buffers.scratch_for(name, title)
        view.lock(buffer) unless buffer.nil?
        if !buffer.nil? && place != "right"
          buffer.keymap = @logs_keymap
          view.show_head(log_text_width(place))
        end
        return "" if opened.ok && !buffer.nil?
        opened.message.empty? ? "The logs could not be shown" : opened.message
      end

      # The title of the container's log in a tab or a split: its name as the
      # host's lists gave it, and the id's first TITLE_DIGITS digits after it
      # when the name alone would name another buffer: the panel's, or the
      # buffer of a job of the plugin that follows another container, or when
      # the buffer of the name with the digits is already this container's.
      #: (String, String) -> String
      def log_title(name, id)
        base = @names.name_of(id)
        full = "#{base} #{id[0, TITLE_DIGITS]}"
        return full if base == PANEL_TITLE || !@buffers.scratch_for(name, full).nil?
        held = @buffers.scratch_for(name, base)
        return base if held.nil?
        held_by_other?(name, id, held) ? full : base
      end

      # Whether a job in flight of the plugin that follows another container
      # shows its lines in the buffer.
      #: (String, String, Domain::Buffer) -> bool
      def held_by_other?(name, id, buffer)
        i = 0
        while i < @views.length
          view = @views[i]
          return true if !view.done? && view.owned_by?(name) && !view.follows?(id) && view.buffer.id == buffer.id
          i += 1
        end
        false
      end

      # Lets go of the head and the page of each log whose buffer is no
      # longer listed (closed with its tab or its window). It runs as the
      # plugin cancels the job of a closed buffer, and as the next log opens,
      # so a closed log's page is held until the plugin's buffer_close event
      # comes and never past the next open.
      #: () -> void
      def forget_closed
        ids = @logs.log_ids.dup
        i = 0
        while i < ids.length
          @logs.forget(ids[i]) if @buffers.with_id(ids[i]).nil?
          i += 1
        end
      end

      # The cells the text of a log row has in the window the place opens: a
      # tab's is the screen's width, a split's Layout.log_width columns.
      #: (String) -> Integer
      def log_text_width(place)
        cols = @windows.screen_cols
        Domain::Window.log_text_width(place == "split" ? Domain::Layout.log_width(cols) : cols)
      end

      # The index of the view of a job of the plugin that follows the
      # container and runs, whose buffer is still listed, -1 when there is
      # none.
      #: (String, String) -> Integer
      def following(name, id)
        i = 0
        while i < @views.length
          view = @views[i]
          return i if !view.done? && view.owned_by?(name) && view.follows?(id) && @buffers.index_of(view.buffer) >= 0
          i += 1
        end
        -1
      end

      #: (Integer) -> ContainerLogView
      def view_at(i)
        @views[i]
      end

      # The plugin's job of logs in flight with the task id, nil when there
      # is none.
      #: (String, Integer) -> ContainerLogView?
      def find_view(name, id)
        i = 0
        while i < @views.length
          view = @views[i]
          return view if view.runs?(id, name)
          i += 1
        end
        nil
      end

      # The response of a request the port took or refused.
      #: (ContainerAnswer, Integer) -> PluginApi::Response
      def submitted(answer, task)
        if task <= 0
          why = answer.failure
          return PluginApi::Response.failure(why.empty? ? REFUSED : why)
        end
        answer.arm(task)
        @running << answer
        PluginApi::Response.success("", task)
      end

      # The plugin's request in flight with the id, nil when there is none.
      #: (String, Integer) -> ContainerAnswer?
      def find(name, id)
        i = 0
        while i < @running.length
          answer = @running[i]
          return answer if answer.runs?(id, name)
          i += 1
        end
        nil
      end

      # Whether the plugin may make another request.
      #: (String) -> bool
      def room?(name)
        prune
        held = 0
        i = 0
        while i < @running.length
          held += 1 if @running[i].owned_by?(name)
          i += 1
        end
        i = 0
        while i < @restarts.length
          held += 1 if @restarts[i].owned_by?(name)
          i += 1
        end
        i = 0
        while i < @views.length
          held += 1 if @views[i].owned_by?(name)
          i += 1
        end
        held < MAX_PER_PLUGIN
      end

      # Forgets the requests that ended.
      #: () -> void
      def prune
        kept = []
        i = 0
        while i < @running.length
          kept << @running[i] unless @running[i].done?
          i += 1
        end
        @running = kept
        over = []
        i = 0
        while i < @restarts.length
          over << @restarts[i] unless @restarts[i].done?
          i += 1
        end
        @restarts = over
        live = []
        i = 0
        while i < @views.length
          live << @views[i] unless @views[i].done?
          i += 1
        end
        @views = live
        nil
      end

      # What owns the restart the log tab's r asks (ContainerRequests#
      # restart_log): the port's listener for the verb and then for the list
      # that follows it, so it is armed twice. When the restart ends the
      # message row says the result as the panel's does, `containers: restart
      # NAME: done` or the tool's reason as an error, and a restart that went
      # well has the list read again (ContainerRequests#relist), every
      # container it finds noted in the shared names; when that ends the head
      # row reads the state the list gives and the work is over. The plugin is
      # told nothing: its panel has its own requests. A restart cancelled with
      # its plugin lets the head read its state again and says nothing.
      class LogRestart < Domain::ContainerListener
        # @rbs @names: ContainerLogView::ContainerNames
        # @rbs @owner: String
        # @rbs @logs: Domain::ContainerListener::LogViews
        # @rbs @buffer: Integer
        # @rbs @container: String
        # @rbs @ui: UiRequests
        # @rbs @requests: ContainerRequests
        # @rbs @failure: String
        # @rbs @armed: bool
        # @rbs @listing: bool
        # @rbs @done: bool
        # @rbs @job_id: Integer

        #: (names: ContainerLogView::ContainerNames, owner: String, logs: Domain::ContainerListener::LogViews, buffer: Integer, container: String, ui: UiRequests, requests: ContainerRequests) -> void
        def initialize(names:, owner:, logs:, buffer:, container:, ui:, requests:)
          @names = names
          @owner = owner
          @logs = logs
          @buffer = buffer
          @container = container
          @ui = ui
          @requests = requests
          @failure = ""
          @armed = false
          @listing = false
          @done = false
          @job_id = 0
        end

        # The request was submitted under the id.
        #: (Integer) -> void
        def arm(id)
          @job_id = id
          @armed = true
        end

        # Why the port refused the request, "" when it did not.
        #: () -> String
        def failure
          @failure
        end

        # Whether the work ended or was cancelled.
        #: () -> bool
        def done?
          @done
        end

        # Whether the plugin of that name made the restart.
        #: (String) -> bool
        def owned_by?(name)
          @owner == name
        end

        # Whether the restart or its list is the task of the id that the
        # plugin of that name asked, and is in flight.
        #: (Integer, String) -> bool
        def runs?(id, name)
          !@done && @job_id == id && @owner == name
        end

        # Cancels the task on the port, under the id it was given.
        #: (Ports::AsyncPort) -> void
        def cancel_on(tasks)
          tasks.cancel(@job_id)
          nil
        end

        # The work was cancelled: it ends here and tells nothing.
        #: () -> void
        def stop
          rest
        end

        # The work is over: the head reads the state the names hold and no
        # work.
        #: () -> void
        def rest
          @done = true
          head = @logs.head_of(@buffer)
          return unless head.shown?
          head.working = false
          head.state = @names.state_of(@container)
          nil
        end

        # @rbs container: Domain::Container
        def found(container)
          return if @done
          @names.note(container.id, container.name, container.state)
        end

        # @rbs failure: String
        def done(failure)
          return if @done
          @failure = failure
          return unless @armed
          return rest if @listing
          name = @names.name_of(@container)
          if failure.empty?
            @ui.message(@owner, "containers: restart #{name}: done", false)
            @listing = true
            @armed = false
            @requests.refollow_log(@owner, @buffer, @container)
            @requests.relist(self)
          else
            @ui.message(@owner, "containers: restart #{name}: #{ContainerLogView::ContainerText.clean(failure, MESSAGE_BYTES)}", true)
            rest
          end
          nil
        end
      end

      # The actions of the log tab that act on its container and its records:
      # logs.restart (step RESTART, bound to r by the keymap.logs lines) asks
      # ContainerRequests#restart_log, which shows the work in the head row and
      # says the result in the message row, a refusal being the message row's
      # too; logs.yank (step YANK, bound to y) copies the cursor's record whole
      # into the register the command names, the unnamed one by default: the
      # source lines from its level line to the line before the next record's,
      # hidden or shown, never the rows of the page nor a mark, joined by
      # newlines as a linewise yank, and the message row says how many lines
      # it copied. Outside a log the actions do nothing.
      class ActHandler < ActionHandler
        RESTART = 0
        YANK = 1
        private_constant :RESTART, :YANK

        # @rbs @requests: ContainerRequests
        # @rbs @ui: UiRequests
        # @rbs @logs: Domain::ContainerListener::LogViews
        # @rbs @registers: Domain::Registers
        # @rbs @step: Integer

        #: (requests: ContainerRequests, ui: UiRequests, logs: Domain::ContainerListener::LogViews, registers: Domain::Registers, step: Integer) -> void
        def initialize(requests:, ui:, logs:, registers:, step:)
          super(kind: :action, repeat: false)
          @requests = requests
          @ui = ui
          @logs = logs
          @registers = registers
          @step = step
        end

        # @rbs state: Domain::EditorState
        # @rbs command: Domain::Command
        def call(state, command)
          buffer = state.buffer
          return Outcome.none unless buffer.logged
          return copy(state, buffer, command) if @step == YANK
          why = @requests.restart_log(buffer.owner, buffer.id, @ui)
          why.empty? ? Outcome.none : Outcome.failure(why)
        end

        #: (ActionTable, requests: ContainerRequests, ui: UiRequests, logs: Domain::ContainerListener::LogViews, registers: Domain::Registers) -> void
        def self.register(table, requests:, ui:, logs:, registers:)
          table.register("logs.restart", ActHandler.new(requests: requests, ui: ui, logs: logs, registers: registers, step: RESTART), "Restart container")
          table.register("logs.yank", ActHandler.new(requests: requests, ui: ui, logs: logs, registers: registers, step: YANK), "Copy record")
        end

        private

        # Copies the record of the cursor's source line.
        #: (Domain::EditorState, Domain::Buffer, Domain::Command) -> Outcome
        def copy(state, buffer, command)
          register = command.register
          return Outcome.failure(Domain::Messages.read_only_register(register)) if Domain::Registers.read_only?(register)
          page = @logs.page_of(buffer.id)
          first = page.record_of(page.source_at(state.cursor.row))
          last = first
          last += 1 while last + 1 < page.source_count && page.record_of(last + 1) == first
          picked = [""]
          picked.clear
          i = first
          while i <= last
            picked << page.texts[i].to_s
            i += 1
          end
          return Outcome.none if picked.empty?
          @registers.yank(register, Domain::RegisterEntry.lines(picked))
          Outcome.success(picked.length == 1 ? "1 line copied" : "#{picked.length} lines copied")
        end
      end

      # The actions of the log tab the host answers itself, bound by the
      # keymap.logs lines: logs.filter (step FILTER) opens the filter prompt
      # of the log the cursor is in (UiRequests#log_prompt), the token under
      # the cursor its placeholder, the filter that stands its text and the
      # one escape puts back; logs.clear (step CLEAR) does nothing for the
      # key that closed the key hints, closes the topmost float when one is
      # open, else clears the filter and the highlight of the
      # last search, the task of the page keeping the cursor on its source
      # line; logs.next_error, logs.previous_error, logs.next_warning, and
      # logs.previous_warning (steps NEXT_ERROR to PREVIOUS_WARNING) move the
      # cursor to the first row of the count-th shown record of a level
      # after or before the cursor's record (LogPage#jump), recorded in the
      # jump list, and say no more errors or no more warnings, leaving the
      # cursor, when there is none; the follow pauses as for any motion,
      # since the cursor leaves the last row.
      class LogHandler < ActionHandler
        FILTER = 0
        CLEAR = 1
        NEXT_ERROR = 2
        PREVIOUS_ERROR = 3
        NEXT_WARNING = 4
        PREVIOUS_WARNING = 5
        NO_MORE_ERRORS = "no more errors"
        NO_MORE_WARNINGS = "no more warnings"
        private_constant :FILTER, :CLEAR, :NEXT_ERROR, :PREVIOUS_ERROR, :NEXT_WARNING, :PREVIOUS_WARNING, :NO_MORE_ERRORS, :NO_MORE_WARNINGS

        # @rbs @logs: Domain::ContainerListener::LogViews
        # @rbs @ui: UiRequests
        # @rbs @last_search: Domain::LastSearch
        # @rbs @close_float: CloseFloat
        # @rbs @hints: Domain::KeyHints
        # @rbs @step: Integer

        #: (logs: Domain::ContainerListener::LogViews, ui: UiRequests, last_search: Domain::LastSearch, close_float: CloseFloat, hints: Domain::KeyHints, step: Integer) -> void
        def initialize(logs:, ui:, last_search:, close_float:, hints:, step:)
          super(kind: :action, repeat: false)
          @logs = logs
          @ui = ui
          @last_search = last_search
          @close_float = close_float
          @hints = hints
          @step = step
        end

        # @rbs state: Domain::EditorState
        # @rbs command: Domain::Command
        def call(state, command)
          buffer = state.buffer
          return Outcome.none unless buffer.logged
          return clear(state, buffer) if @step == CLEAR
          return jump(state, buffer, command) if @step >= NEXT_ERROR
          cursor = state.cursor
          page = @logs.page_of(buffer.id)
          source = page.source_at(cursor.row)
          hint = Domain::ContainerListener::LogFilter.token_at(page.texts[source].to_s, source_col(buffer, page, source, cursor))
          opened = @ui.log_prompt(buffer.owner, buffer.id, hint, page.filter)
          opened.ok ? Outcome.none : Outcome.failure(opened.message)
        end

        #: (ActionTable, logs: Domain::ContainerListener::LogViews, ui: UiRequests, last_search: Domain::LastSearch, close_float: CloseFloat, hints: Domain::KeyHints) -> void
        def self.register(table, logs:, ui:, last_search:, close_float:, hints:)
          table.register("logs.filter", LogHandler.new(logs: logs, ui: ui, last_search: last_search, close_float: close_float, hints: hints, step: FILTER), "Filter the log by record")
          table.register("logs.clear", LogHandler.new(logs: logs, ui: ui, last_search: last_search, close_float: close_float, hints: hints, step: CLEAR), "Clear the filter")
          table.register("logs.next_error", LogHandler.new(logs: logs, ui: ui, last_search: last_search, close_float: close_float, hints: hints, step: NEXT_ERROR), "Next error record")
          table.register("logs.previous_error", LogHandler.new(logs: logs, ui: ui, last_search: last_search, close_float: close_float, hints: hints, step: PREVIOUS_ERROR), "Previous error record")
          table.register("logs.next_warning", LogHandler.new(logs: logs, ui: ui, last_search: last_search, close_float: close_float, hints: hints, step: NEXT_WARNING), "Next warning record")
          table.register("logs.previous_warning", LogHandler.new(logs: logs, ui: ui, last_search: last_search, close_float: close_float, hints: hints, step: PREVIOUS_WARNING), "Previous warning record")
        end

        private

        # The column of the cursor in its source line: the cells of the rows
        # of the source before the cursor's row, then the cursor's column, so
        # a token a wrap split over rows is read whole.
        #: (Domain::Buffer, Domain::ContainerListener::LogPage, Integer, Domain::Cursor) -> Integer
        def source_col(buffer, page, source, cursor)
          col = cursor.col
          row = page.row_of(source)
          while row < cursor.row
            col += buffer.line(row).length
            row += 1
          end
          col
        end

        #: (Domain::EditorState, Domain::Buffer) -> Outcome
        def clear(state, buffer)
          return Outcome.none if @hints.closed
          return @close_float.call(state, 0) if state.tab.floats.count > 0
          @logs.page_of(buffer.id).want("")
          @last_search.hide
          Outcome.none
        end

        # Moves the cursor to the first row of the count-th record the step
        # names, or says there is none.
        #: (Domain::EditorState, Domain::Buffer, Domain::Command) -> Outcome
        def jump(state, buffer, command)
          errors = @step == NEXT_ERROR || @step == PREVIOUS_ERROR
          level = errors ? Domain::ContainerListener::LogLevel::ERROR : Domain::ContainerListener::LogLevel::WARN
          page = @logs.page_of(buffer.id)
          cursor = state.cursor
          found = page.jump(page.source_at(cursor.row), level, @step == NEXT_ERROR || @step == NEXT_WARNING, command.count_or(1))
          return Outcome.failure(errors ? NO_MORE_ERRORS : NO_MORE_WARNINGS) if found < 0
          state.window.record_jump
          cursor.move_to(page.row_of(found), 0)
          Outcome.none
        end
      end

      # The action of the log tab that opens the code a log line names:
      # logs.open (bound to enter and gF by the keymap.logs lines) reads
      # the place of the cursor's source line (Domain::ContainerListener::
      # LogPlace: the token under the cursor when it is a path:line, else the
      # first path:line of the source line, so a place a wrap split over rows
      # is read whole) and opens the file in a new tab with the cursor on the
      # line's first non-blank: under option.gt buffers a buffer tab in the
      # window of a log that is a tab (as :e would), else a tab page after the
      # current one, so a log in a split stays beside it. The log stays where
      # it was, one gT away, its follow going on. A line that names no place
      # says no file:line on this line. A place is refused, and nothing opens
      # (no tab, no buffer), with not in this project: and the path and line cut
      # to PLACE_CELLS cells with a … when long, when its path leaves the
      # working directory (an absolute one, or `..`), does not exist there, or
      # leads out of it through a link (ResolveInside), and with the message of
      # the file's kind when it is a directory, no regular file, or too large.
      class OpenHandler < ActionHandler
        NO_PLACE = "no file:line on this line"
        OUTSIDE = "not in this project: "
        PLACE_CELLS = 48
        private_constant :NO_PLACE, :OUTSIDE, :PLACE_CELLS

        # @rbs @logs: Domain::ContainerListener::LogViews
        # @rbs @files: Ports::FilePort
        # @rbs @probe_path: ProbePath
        # @rbs @resolve_inside: ResolveInside
        # @rbs @open_file: OpenFile
        # @rbs @open_tab: OpenTab

        #: (logs: Domain::ContainerListener::LogViews, files: Ports::FilePort, probe_path: ProbePath, resolve_inside: ResolveInside, open_file: OpenFile, open_tab: OpenTab) -> void
        def initialize(logs:, files:, probe_path:, resolve_inside:, open_file:, open_tab:)
          super(kind: :action, repeat: false)
          @logs = logs
          @files = files
          @probe_path = probe_path
          @resolve_inside = resolve_inside
          @open_file = open_file
          @open_tab = open_tab
        end

        # @rbs state: Domain::EditorState
        # @rbs command: Domain::Command
        def call(state, command)
          buffer = state.buffer
          return Outcome.none unless buffer.logged
          page = @logs.page_of(buffer.id)
          cursor = state.cursor
          source = page.source_at(cursor.row)
          place = Domain::ContainerListener::LogPlace.find(page.texts[source].to_s, source_col(buffer, page, source, cursor))
          return Outcome.failure(NO_PLACE) unless place.found?
          cwd = @files.cwd
          file = PluginApi::Paths.absolute(cwd, place.path)
          return refused(place) unless Domain::PathPolicy.inside?(cwd, file)
          info = @probe_path.call(file)
          return refused(place) unless info.exists && @resolve_inside.call(cwd, file, file).ok
          name = Domain::PathPolicy.shown(cwd, file)
          problem = info.refusal(name, Domain::PathInfo::BUFFER_LIMIT)
          return Outcome.failure(problem) unless problem.empty?
          opened = buffer.tabbed && state.options.gt_follows_buffers? ? @open_file.call(state, name) : @open_tab.call(state, name)
          return opened unless opened.ok
          shown = state.buffer
          row = place.line > shown.line_count ? shown.line_count - 1 : place.line - 1
          state.cursor.move_to(row, shown.first_nonblank(row))
          opened
        end

        #: (ActionTable, logs: Domain::ContainerListener::LogViews, files: Ports::FilePort, probe_path: ProbePath, resolve_inside: ResolveInside, open_file: OpenFile, open_tab: OpenTab) -> void
        def self.register(table, logs:, files:, probe_path:, resolve_inside:, open_file:, open_tab:)
          table.register("logs.open", OpenHandler.new(logs: logs, files: files, probe_path: probe_path, resolve_inside: resolve_inside, open_file: open_file, open_tab: open_tab), "Open the file the line names")
        end

        private

        # The refusal of a place: not in this project and the path and line,
        # cut to PLACE_CELLS cells with a … when longer.
        #: (Domain::ContainerListener::LogPlace) -> Outcome
        def refused(place)
          shown = "#{place.path}:#{place.line}"
          shown = shown[0, PLACE_CELLS - 1].to_s + "…" if shown.length > PLACE_CELLS
          Outcome.failure(OUTSIDE + shown)
        end

        # The column of the cursor in its source line: the cells of the rows
        # of the source before the cursor's row, then the cursor's column.
        #: (Domain::Buffer, Domain::ContainerListener::LogPage, Integer, Domain::Cursor) -> Integer
        def source_col(buffer, page, source, cursor)
          col = cursor.col
          row = page.row_of(source)
          while row < cursor.row
            col += buffer.line(row).length
            row += 1
          end
          col
        end
      end
    end
  end
end
