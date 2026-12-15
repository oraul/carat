require_relative "../../domain/async_task"
require_relative "../../domain/job_listener"
require_relative "../../domain/utf8"
require_relative "../../ports/async_port"
require_relative "../../ports/process_port"

module Carat
  module UseCases
    # One program run as a job, a task with no deadline: it starts the
    # program through the process port without waiting, reads its output on
    # the async port, which parks the task while nothing can be read, and
    # hands each line to its listener as soon as it is read, so the loop
    # keeps turning and the output arrives while the program runs. The error
    # output comes with the standard output, in the order written. When the
    # output ends the job waits for the child's exit status, polling with a
    # sleep, and the port applies the end: the listener hears the status
    # once. A line is cut at LINE_LIMIT bytes before a character, and one
    # that is not UTF-8 is replaced by a note. A job that is cancelled,
    # abandon, has the process port end its child, TERM and then KILL, and
    # its listener hears nothing more. The caller checks the program as
    # run_program does (a trusted root, a name on the PATH).
    class ProgramJob < Domain::AsyncTask
      LINE_LIMIT = 65_536
      # How long one wait for output lasts before the job waits again.
      WAIT = 30.0
      # How long the job sleeps between looks at an ended output's child.
      POLL = 0.02
      NOT_UTF8 = "(bytes that are not UTF-8)"
      private_constant :LINE_LIMIT, :WAIT, :POLL, :NOT_UTF8

      # @rbs @processes: Ports::ProcessPort
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @listener: Domain::JobListener
      # @rbs @argv: Array[String]
      # @rbs @environment: Hash[String, String]
      # @rbs @output: IO?
      # @rbs @status: Integer
      # @rbs @failure: String

      #: (processes: Ports::ProcessPort, tasks: Ports::AsyncPort, listener: Domain::JobListener, argv: Array[String], environment: Hash[String, String]) -> void
      def initialize(processes:, tasks:, listener:, argv:, environment:)
        @processes = processes
        @tasks = tasks
        @listener = listener
        @argv = argv
        @environment = environment
        @output = nil
        @status = -1
        @failure = ""
      end

      #: () -> String
      def owner
        "editor"
      end

      # The program's name, the first word.
      #: () -> String
      def label
        "program #{@argv[0]}"
      end

      # Starts the program and reads it to its end, line by line, then its
      # exit status; answers no text.
      #: () -> String
      def run
        @output = @processes.begin_job(@argv, @environment)
        output = @output
        if output.nil?
          @failure = "cannot run #{@argv[0]}"
          return ""
        end
        pending = +""
        while true
          chunk = @tasks.read_within(output, 0, WAIT)
          next if chunk.nil?
          break if chunk.empty?
          pending << chunk
          pending = lines_of(pending)
        end
        deliver(pending) unless pending.empty?
        @status = @processes.job_status(output)
        while @status < 0
          @tasks.sleep(POLL)
          @status = @processes.job_status(output)
        end
        @output = nil
        @processes.end_job(output, false)
        ""
      end

      # Tells the listener how the job ended, on the editor thread.
      #: (String) -> void
      def apply(result)
        @listener.ended(@status, @failure)
        nil
      end

      # Ends the child of a job cancelled before its end, or whose run raised;
      # a cancelled job is never applied, so the failure it keeps is the one
      # the listener hears of a job that raised.
      #: () -> void
      def abandon
        @failure = "the job failed" if @failure.empty?
        output = @output
        return nil if output.nil?
        @output = nil
        @processes.end_job(output, true)
        nil
      end

      private

      # Delivers each whole line of the text and answers what follows the
      # last line break, cut into lines at LINE_LIMIT when it is longer.
      #: (String) -> String
      def lines_of(text)
        at = 0
        while true
          stop = text.byteindex("\n", Domain::Utf8.boundary(text, at))
          break if stop.nil?
          deliver(text.byteslice(at, stop - at).to_s)
          at = stop + 1
        end
        rest = text.byteslice(at, text.bytesize - at).to_s
        while rest.bytesize > LINE_LIMIT
          cut = cut_point(rest)
          deliver(rest.byteslice(0, cut).to_s)
          rest = rest.byteslice(cut, rest.bytesize - cut).to_s
        end
        rest
      end

      # Where a text over LINE_LIMIT bytes is cut: before the character that
      # holds the byte at the limit, or at the limit itself when only
      # continuation bytes lie before it, so a cut is never at zero.
      #: (String) -> Integer
      def cut_point(text)
        cut = LINE_LIMIT
        cut -= 1 while cut > 0 && (text.getbyte(cut).to_i & 0xC0) == 0x80
        cut == 0 ? LINE_LIMIT : cut
      end

      # Hands one line to the listener, its carriage return dropped, or a
      # note in place of one that is not UTF-8; a line over LINE_LIMIT bytes
      # goes in pieces of at most that, each cut before a character.
      #: (String) -> void
      def deliver(text)
        if text.bytesize > LINE_LIMIT
          cut = cut_point(text)
          deliver(text.byteslice(0, cut).to_s)
          deliver(text.byteslice(cut, text.bytesize - cut).to_s)
          return nil
        end
        line = text
        line = line.byteslice(0, line.bytesize - 1).to_s if line.getbyte(line.bytesize - 1).to_i == 13
        @listener.line(line.valid_encoding? ? line : NOT_UTF8)
        nil
      end
    end
  end
end
