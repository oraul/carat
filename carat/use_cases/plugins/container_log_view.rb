require_relative "../../plugin_api"
require_relative "../../ports/async_port"
require_relative "../../domain/buffer"
require_relative "../../domain/container_listener"
require_relative "plugin_events"
require_relative "../../domain/control_text"
require_relative "../../domain/display_width"
require_relative "../../domain/utf8"

module Carat
  module UseCases
    # What owns one container's logs job a plugin follows: it hears each
    # line the port's job reads, as the job reads it on the editor thread,
    # and puts it at the end of a read-only buffer of the plugin, each line
    # made safe to draw first (ControlText.plain, then each invisible
    # format character, U+202E among them, a space). The buffer is locked
    # with the message of a buffer that may not be modified, unlocked only
    # while the view splices a line in. When the job ends it adds one last
    # line with the status, or the reason the tool could not run, and hears
    # nothing more. The buffer keeps at most LIMIT lines: past it the
    # oldest TRIM are dropped, so a job that never ends holds no unbounded
    # memory. A cancelled job tells nothing more. After each line the
    # events the change caused are flushed, as a task's result flushes
    # them, since no key may come for a long while. A buffer of a tab or a
    # split has a head row (Domain::ContainerListener::LogHead): the container's
    # state as the host's list gave it, refreshed when a line arrives, and
    # `following` while the job runs, `ended` after it, and a page
    # (Domain::ContainerListener::LogPage): the buffer holds the rows of the cleaned
    # source lines wrapped at the window's text width
    # (Domain::ContainerListener::LogWrap), a line arriving put in with one set_lines
    # of its rows, and the page's limits (10000 source lines, the oldest 1000
    # dropped, and a cap of rows for a narrow width) keep the buffer bounded.
    # The head and the page are kept by the buffer's id in the LogViews store
    # the requests share, the buffer holding only that it is a log.
    class ContainerLogView < Domain::ContainerListener
      LOCKED = "E21: Cannot make changes, 'modifiable' is off"
      LIMIT = 10_000
      TRIM = 1000
      LINE_BYTES = 4096
      HEAD_KIND = "logs"
      private_constant :LOCKED, :LIMIT, :TRIM, :LINE_BYTES, :HEAD_KIND

      # @rbs @events: PluginEvents
      # @rbs @owner: String
      # @rbs @container: String
      # @rbs @names: ContainerNames
      # @rbs @logs: Domain::ContainerListener::LogViews
      # @rbs @head: Domain::ContainerListener::LogHead
      # @rbs @page: Domain::ContainerListener::LogPage
      # @rbs @buffer: Domain::Buffer
      # @rbs @rows: Integer
      # @rbs @failure: String
      # @rbs @armed: bool
      # @rbs @done: bool
      # @rbs @job_id: Integer

      #: (events: PluginEvents, owner: String, container: String, names: ContainerNames, logs: Domain::ContainerListener::LogViews) -> void
      def initialize(events:, owner:, container:, names:, logs:)
        @events = events
        @owner = owner
        @container = container
        @names = names
        @logs = logs
        @head = Domain::ContainerListener::LogViews::NO_HEAD
        @page = Domain::ContainerListener::LogViews::NO_PAGE
        @buffer = Domain::Buffer.new(lines: [""], path: nil, line_ending: "\n")
        @rows = 0
        @failure = ""
        @armed = false
        @done = false
        @job_id = 0
      end

      # The job was submitted under the id and shows its lines in the
      # buffer, which holds one empty line, until the job's first line
      # replaces it.
      #: (Integer, Domain::Buffer) -> void
      def arm(id, buffer)
        @job_id = id
        @armed = true
        lock(buffer)
      end

      # Makes the buffer the view's and refuses every edit of it; it takes no
      # syntax, the plugin's tokenizer coloring the panel's rows, not the
      # log's, whose tones the host draws.
      #: (Domain::Buffer) -> void
      def lock(buffer)
        @buffer = buffer
        @buffer.locked = LOCKED
        @buffer.syntax = ""
      end

      # Gives the view's buffer its head row, the state the host knows for
      # the container and the follow state `following`, and its page, the
      # source lines wrapped for a window of room text cells, for a buffer
      # of a tab or a split.
      #: (Integer) -> void
      def show_head(room)
        @head = Domain::ContainerListener::LogHead.new(kind: HEAD_KIND, state: @names.state_of(@container), follow: Domain::ContainerListener::LogHead::FOLLOWING)
        @page = Domain::ContainerListener::LogPage.new(width: room)
        @head.container = @container.dup
        @buffer.logged = true
        @logs.keep_log(@buffer.id, @head, @page)
        @buffer.styles = @page.tones
      end

      # Why the port refused the job, "" when it did not.
      #: () -> String
      def failure
        @failure
      end

      # Whether the job ended or was cancelled.
      #: () -> bool
      def done?
        @done
      end

      # Whether the plugin of that name follows this job.
      #: (String) -> bool
      def owned_by?(name)
        @owner == name
      end

      # Whether the job is the container's, by its full id.
      #: (String) -> bool
      def follows?(id)
        @container == id
      end

      # The buffer that shows the job's lines.
      #: () -> Domain::Buffer
      def buffer
        @buffer
      end

      # Whether the job is the one of the id that the plugin of that name
      # follows, and is still in flight.
      #: (Integer, String) -> bool
      def runs?(id, name)
        !@done && @job_id == id && @owner == name
      end

      # The response of a follow that finds this view running: its job's id
      # and its buffer's.
      #: () -> PluginApi::LogsResponse
      def logs_response
        PluginApi::LogsResponse.success(@job_id, @buffer.id)
      end

      # Cancels the job on the port, under the id it was given.
      #: (Ports::AsyncPort) -> void
      def cancel_on(tasks)
        tasks.cancel(@job_id)
        nil
      end

      # The job was cancelled: it ends here and tells nothing.
      #: () -> void
      def stop
        @done = true
      end

      # @rbs text: String
      def line(text)
        return if @done || !@armed
        append(clean(text))
      end

      # @rbs status: Integer
      # @rbs failure: String
      def ended(status, failure)
        return if @done || !@armed
        @done = true
        why = clean(failure)
        append(why.empty? ? "[logs ended: status #{status}]" : "[logs ended: #{why}]")
        @head.follow = Domain::ContainerListener::LogHead::ENDED if @head.shown?
      end

      # @rbs failure: String
      def done(failure)
        @failure = failure
      end

      private

      # Puts one line at the end of the buffer, the first replacing its
      # empty line, and drops the oldest lines of a buffer past LIMIT. A
      # buffer with a page gets the rows of the line, wrapped (one set_lines
      # of them), and the page drops the oldest sources, and their rows,
      # past its limits.
      #: (String) -> void
      def append(text)
        @buffer.locked = ""
        if @page.shown?
          append_rows(@page, text)
        else
          append_line(text)
        end
        if @head.shown?
          @head.state = @names.state_of(@container) unless @head.working
          @head.arrived
          @head.read(@page.filter, @page.shown_count, @page.source_count) if @head.filtering?
        end
        @buffer.mark_saved
        @buffer.locked = LOCKED
        @events.flush
      end

      # The rows of the line at the end of the buffer, the first line's
      # replacing its empty row, then the oldest rows past the page's
      # limits dropped. A line a filter hides holds no rows and makes no
      # change of the buffer; a revealed record's rows are one splice.
      #: (Domain::ContainerListener::LogPage, String) -> void
      def append_rows(page, text)
        empty = page.row_count == 0
        rows = page.add(text)
        if rows.empty?
          nil
        elsif empty
          @buffer.set_lines(0, 1, rows)
        else
          count = @buffer.line_count
          @buffer.set_lines(count, count, rows)
        end
        dropped = page.trim
        return if dropped == 0
        @buffer.styles = page.tones
        none = [""]
        none.clear
        @buffer.set_lines(0, dropped, none)
      end

      # One line at the end of the buffer of the 2.25 form, whose lines are
      # the rows.
      #: (String) -> void
      def append_line(text)
        if @rows == 0
          @buffer.set_lines(0, 1, [text])
        else
          count = @buffer.line_count
          @buffer.set_lines(count, count, [text])
        end
        @rows += 1
        if @buffer.line_count > LIMIT
          none = [""]
          none.clear
          @buffer.set_lines(0, TRIM, none)
          @rows -= TRIM
        end
      end

      # The line as safe text (ContainerText.clean).
      #: (String) -> String
      def clean(text)
        ContainerText.clean(text, LINE_BYTES)
      end

      # Text a container's tool answered made safe to show, the one cleaner of
      # the container requests: escape sequences and controls dropped
      # (ControlText.plain), a byte that is not UTF-8 U+FFFD, and each
      # invisible format character, U+202E among them, a space.
      module ContainerText
        # The text as safe text, at most bytes bytes of it read.
        #: (String, Integer) -> String
        def self.clean(text, bytes)
          plain = Domain::ControlText.plain(text, bytes)
          out = +""
          len = plain.bytesize
          i = 0
          while i < len
            b = plain.getbyte(i).to_i
            size = b < 0x80 ? 1 : Domain::Utf8.size_at(plain, i, len)
            code = size == 1 ? b : Domain::Utf8.code_at(plain, i, size)
            out << (Domain::DisplayWidth.format_char?(code) ? " " : plain.byteslice(i, size).to_s)
            i += size
          end
          out
        end
      end

      # The name and the state of each container of the lists the host
      # delivered to a plugin, by id, so a tab of a container's logs is named
      # after the container and never after its id, and its head row reads
      # the state. A name is kept as safe text cut to CELLS display cells and
      # a state as safe text cut to STATE_CELLS; the table holds at most
      # LIMIT ids, the oldest dropped, an id the host never listed is named
      # UNKNOWN, and its state is empty.
      class ContainerNames
        CELLS = 30
        LIMIT = 256
        NAME_BYTES = 256
        STATE_CELLS = 20
        UNKNOWN = "container"
        private_constant :CELLS, :LIMIT, :NAME_BYTES, :STATE_CELLS, :UNKNOWN

        # @rbs @ids: Array[String]
        # @rbs @names: Array[String]
        # @rbs @states: Array[String]

        #: () -> void
        def initialize
          @ids = [""]
          @ids.clear
          @names = [""]
          @names.clear
          @states = [""]
          @states.clear
        end

        # Keeps the container's name, as safe text of at most CELLS cells,
        # and its state, as safe text of at most STATE_CELLS, for its id.
        #: (String, String, String) -> void
        def note(id, name, state)
          shown = Domain::DisplayWidth.cut(ContainerText.clean(name, NAME_BYTES), CELLS).strip
          shown = UNKNOWN if shown.empty?
          mood = Domain::DisplayWidth.cut(ContainerText.clean(state, NAME_BYTES), STATE_CELLS).strip
          at = @ids.index(id)
          if at.nil?
            if @ids.length >= LIMIT
              @ids.delete_at(0)
              @names.delete_at(0)
              @states.delete_at(0)
            end
            @ids << id.dup
            @names << shown
            @states << mood
          else
            @names[at] = shown
            @states[at] = mood
          end
          nil
        end

        # The state the host knows for the id, "" when it never listed it.
        #: (String) -> String
        def state_of(id)
          at = @ids.index(id)
          at.nil? ? "" : @states[at].to_s
        end

        # The name the host knows for the id, UNKNOWN when it never listed it.
        #: (String) -> String
        def name_of(id)
          at = @ids.index(id)
          at.nil? ? UNKNOWN : @names[at].to_s
        end
      end
    end
  end
end
