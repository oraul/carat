require_relative "../domain/async_task"
require_relative "../domain/container"
require_relative "../domain/container_listener"
require_relative "../domain/control_text"
require_relative "../ports/async_port"
require_relative "../ports/process_port"

module Carat
  module Adapters
    # One list of containers as a task of the async port: it starts the
    # tool's list command as a job through the process port, reads its
    # output on the async port without waiting, so the loop keeps turning
    # while the tool runs, and waits for its exit status. The output is kept
    # as bytes, up to LIMIT, because a name, an image, or a state is data
    # that may hold an escape, U+202E, or bytes that are not UTF-8, and is
    # cleaned only where it is shown. Applied on the editor thread, it hears
    # each row of four tab-separated fields whose first is an id as a
    # container, then done; a tool that ended with a status other than 0
    # fails the list with its first line that is no row, cleaned of
    # controls, and lists nothing. A task cancelled midway ends its child.
    # The list has a deadline: a tool that answers nothing in SILENCE reads
    # of WAIT seconds, or whose exit status stays unknown for POLLS polls
    # after its output ended, is ended with a cancel and fails the list
    # with "did not answer", so a tool waiting on an unreachable daemon
    # never holds its row for ever. ProgramJob, whose action or logs may
    # run long, has none.
    class ContainerListing < Domain::AsyncTask
      LIMIT = 1_048_576
      WAIT = 30.0
      POLL = 0.02
      SILENCE = 4
      POLLS = 1500
      NOTE_BYTES = 160
      private_constant :LIMIT, :WAIT, :POLL, :SILENCE, :POLLS, :NOTE_BYTES

      # @rbs @processes: Ports::ProcessPort
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @listener: Domain::ContainerListener
      # @rbs @argv: Array[String]
      # @rbs @output: IO?
      # @rbs @status: Integer
      # @rbs @failure: String

      #: (processes: Ports::ProcessPort, tasks: Ports::AsyncPort, listener: Domain::ContainerListener, argv: Array[String]) -> void
      def initialize(processes:, tasks:, listener:, argv:)
        @processes = processes
        @tasks = tasks
        @listener = listener
        @argv = argv
        @output = nil
        @status = -1
        @failure = ""
      end

      #: () -> String
      def owner
        "editor"
      end

      #: () -> String
      def label
        "container list"
      end

      private

      # Ends the child with a cancel and fails the list: the tool did not
      # answer in time. Answers no output.
      #: (IO) -> String
      def unanswered(output)
        @failure = "#{@argv[0]} did not answer"
        @output = nil
        @processes.end_job(output, true)
        ""
      end

      public

      # Starts the job and reads it to its end, then its exit status;
      # answers the output.
      #: () -> String
      def run
        @output = @processes.begin_job(@argv, {})
        output = @output
        if output.nil?
          @failure = "cannot run #{@argv[0]}"
          return ""
        end
        text = +""
        silent = 0
        while true
          chunk = @tasks.read_within(output, 0, WAIT)
          if chunk.nil?
            silent += 1
            return unanswered(output) if silent >= SILENCE
            next
          end
          break if chunk.empty?
          text << chunk
          next if text.bytesize <= LIMIT
          @failure = "the list is longer than 1 MiB"
          @output = nil
          @processes.end_job(output, true)
          return ""
        end
        @status = @processes.job_status(output)
        polls = 0
        while @status < 0
          polls += 1
          return unanswered(output) if polls > POLLS
          @tasks.sleep(POLL)
          @status = @processes.job_status(output)
        end
        @output = nil
        @processes.end_job(output, false)
        text
      end

      # Tells the listener each container, then the end.
      #: (String) -> void
      def apply(result)
        unless @failure.empty?
          @listener.done(@failure)
          return nil
        end
        if @status != 0
          note = Domain::ControlText.plain(first_note(result), NOTE_BYTES)
          @listener.done(note.empty? ? "#{@argv[0]} ended with status #{@status}" : "#{@argv[0]} ended with status #{@status}: #{note}")
          return nil
        end
        at = 0
        size = result.bytesize
        while at < size
          stop = line_end(result, at)
          row = row_at(result, at, stop)
          @listener.found(row) unless row.id.empty?
          at = stop + 1
        end
        @listener.done("")
        nil
      end

      # Ends the child of a list cancelled before its end.
      #: () -> void
      def abandon
        @failure = "the list failed" if @failure.empty?
        output = @output
        return nil if output.nil?
        @output = nil
        @processes.end_job(output, true)
        nil
      end

      # A list whose run raised says so, in its own failure: true, so the
      # port raises no notice.
      #: () -> bool
      def crashed
        @failure = "the list failed"
        true
      end

      private

      # The first line of the text that is not a row, "" when every line is
      # one or empty: what the tool said when it failed.
      #: (String) -> String
      def first_note(text)
        at = 0
        size = text.bytesize
        while at < size
          stop = line_end(text, at)
          line = text.byteslice(at, stop - at).to_s
          return line if !blank?(line) && row_at(text, at, stop).id.empty?
          at = stop + 1
        end
        ""
      end

      # The offset of the line break that ends the line starting at from,
      # or the text's end.
      #: (String, Integer) -> Integer
      def line_end(text, from)
        size = text.bytesize
        at = from
        at += 1 while at < size && text.getbyte(at).to_i != 10
        at
      end

      # Whether the line holds only spaces, tabs, and carriage returns.
      #: (String) -> bool
      def blank?(line)
        i = 0
        while i < line.bytesize
          b = line.getbyte(i).to_i
          return false unless b == 32 || b == 9 || b == 13
          i += 1
        end
        true
      end

      # The container of the row between from and to, a carriage return
      # before the end dropped: four fields separated by tabs, the first an
      # id. A line that is no row gives a container with an empty id.
      #: (String, Integer, Integer) -> Domain::Container
      def row_at(text, from, to)
        to -= 1 if to > from && text.getbyte(to - 1).to_i == 13
        tabs = []
        i = from
        while i < to
          tabs << i if text.getbyte(i).to_i == 9
          i += 1
        end
        none = Domain::Container.new(id: "", name: "", image: "", state: "")
        return none unless tabs.length == 3
        id = text.byteslice(from, tabs[0] - from).to_s
        return none unless Domain::Container.id?(id)
        name = text.byteslice(tabs[0] + 1, tabs[1] - tabs[0] - 1).to_s
        image = text.byteslice(tabs[1] + 1, tabs[2] - tabs[1] - 1).to_s
        state = text.byteslice(tabs[2] + 1, to - tabs[2] - 1).to_s
        Domain::Container.new(id: id, name: name, image: image, state: state)
      end
    end
  end
end
