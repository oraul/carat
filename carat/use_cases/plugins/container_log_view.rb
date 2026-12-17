require_relative "../../plugin_api"
require_relative "../../ports/async_port"
require_relative "../../domain/buffer"
require_relative "../../domain/container_listener"
require_relative "../../domain/control_text"
require_relative "../../domain/display_width"
require_relative "../../domain/utf8"
require_relative "plugin_events"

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
    # them, since no key may come for a long while.
    class ContainerLogView < Domain::ContainerListener
      LOCKED = "E21: Cannot make changes, 'modifiable' is off"
      LIMIT = 10_000
      TRIM = 1000
      LINE_BYTES = 4096
      private_constant :LOCKED, :LIMIT, :TRIM, :LINE_BYTES

      # @rbs @events: PluginEvents
      # @rbs @owner: String
      # @rbs @container: String
      # @rbs @buffer: Domain::Buffer
      # @rbs @rows: Integer
      # @rbs @failure: String
      # @rbs @armed: bool
      # @rbs @done: bool
      # @rbs @job_id: Integer

      #: (events: PluginEvents, owner: String, container: String) -> void
      def initialize(events:, owner:, container:)
        @events = events
        @owner = owner
        @container = container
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

      # The line as safe text: escape sequences and controls dropped, a
      # byte that is not UTF-8 U+FFFD, and each invisible format character
      # a space.
      #: (String) -> String
      def clean(text)
        plain = Domain::ControlText.plain(text, LINE_BYTES)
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
  end
end
