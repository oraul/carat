require_relative "../../domain/buffer"
require_relative "../../domain/container_listener"
require_relative "plugin_events"
require_relative "container_text"
require_relative "container_names"
require_relative "../../domain/log_head"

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
    # split has a head row (Domain::LogHead): the container's state as the
    # host's list gave it, refreshed when a line arrives, and `following`
    # while the job runs, `ended` after it.
    class ContainerLogView < Domain::ContainerListener
      LOCKED = "E21: Cannot make changes, 'modifiable' is off"
      LIMIT = 10_000
      TRIM = 1000
      LINE_BYTES = 4096
      HEAD_KIND = "logs"
      FOLLOWING = "following"
      ENDED = "ended"
      private_constant :LOCKED, :LIMIT, :TRIM, :LINE_BYTES, :HEAD_KIND, :FOLLOWING, :ENDED

      # The keys of the log buffer, as the keymap lines the host builds
      # for it, bound to core actions only: q closes the tab (the buffer's
      # close cancels the job through buffer_close), G goes to the last
      # row, <C-d> and <C-u> page, and /, n, and N search.
      TAB_KEYS = ["keymap.normal q buffer.delete", "keymap.normal G cursor.buffer_end", "keymap.normal <C-d> scroll.half_page_down", "keymap.normal <C-u> scroll.half_page_up", "keymap.normal / search.forward", "keymap.normal n search.next", "keymap.normal N search.previous"]
      # The keys of the log buffer in the split place, whose window is no
      # tab: q closes the window.
      SPLIT_KEYS = ["keymap.normal q window.close", "keymap.normal G cursor.buffer_end", "keymap.normal <C-d> scroll.half_page_down", "keymap.normal <C-u> scroll.half_page_up", "keymap.normal / search.forward", "keymap.normal n search.next", "keymap.normal N search.previous"]

      # @rbs @events: PluginEvents
      # @rbs @owner: String
      # @rbs @container: String
      # @rbs @names: ContainerNames
      # @rbs @buffer: Domain::Buffer
      # @rbs @rows: Integer
      # @rbs @failure: String
      # @rbs @armed: bool
      # @rbs @done: bool

      # The keymap lines of the log buffer opened in the place: the tab's
      # for "tab", the split's for "split", and none for the 2.25 form's
      # right slot, whose buffer keeps its empty keymap.
      #: (String) -> Array[String]
      def self.keymap_lines(place)
        return TAB_KEYS if place == "tab"
        return SPLIT_KEYS if place == "split"
        none = [""]
        none.clear
        none
      end

      # The id the port gave the job, set once it is submitted.
      attr_reader :job_id #: Integer

      #: (events: PluginEvents, owner: String, container: String, names: ContainerNames) -> void
      def initialize(events:, owner:, container:, names:)
        @events = events
        @owner = owner
        @container = container
        @names = names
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

      # Makes the buffer the view's and refuses every edit of it.
      #: (Domain::Buffer) -> void
      def lock(buffer)
        @buffer = buffer
        @buffer.locked = LOCKED
      end

      # Gives the view's buffer its head row, the state the host knows for
      # the container and the follow state `following`, for a buffer of a
      # tab or a split.
      #: () -> void
      def show_head
        @buffer.head = Domain::LogHead.new(kind: HEAD_KIND, state: @names.state_of(@container), follow: FOLLOWING)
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
        @buffer.head.follow = ENDED if @buffer.head.shown?
      end

      # @rbs failure: String
      def done(failure)
        @failure = failure
      end

      private

      # Puts one line at the end of the buffer, the first replacing its
      # empty line, and drops the oldest lines of a buffer past LIMIT.
      #: (String) -> void
      def append(text)
        @buffer.locked = ""
        if @rows == 0
          @buffer.set_lines(0, 1, [text])
        else
          count = @buffer.line_count
          @buffer.set_lines(count, count, [text])
        end
        @rows += 1
        @buffer.head.state = @names.state_of(@container) if @buffer.head.shown?
        if @buffer.line_count > LIMIT
          none = [""]
          none.clear
          @buffer.set_lines(0, TRIM, none)
          @rows -= TRIM
        end
        @buffer.mark_saved
        @buffer.locked = LOCKED
        @events.flush
      end

      # The line as safe text (ContainerText.clean).
      #: (String) -> String
      def clean(text)
        ContainerText.clean(text, LINE_BYTES)
      end
    end
  end
end
