require_relative "../ports/process_port"
require_relative "../domain/json"

module Carat
  module Doubles
    # Child processes that are never started: a command starts only when a
    # test installed it, so by default no language server runs; spawns
    # (the refused ones counted too), written bodies, and stops are
    # recorded for a test to read. A capture answers the output a test
    # scripted for the command, "" for an installed command with none,
    # and nil for one not installed or one a test made time out, after
    # which timed_out? is true until the next capture. begin_capture
    # answers a pipe holding the scripted output, ended, for a task to read
    # (what a pipe holds, 64 KiB, is the most it keeps), or a pipe that
    # stays open and silent for a command made to time out, or one a test
    # holds until it releases it with the output; end_capture records the
    # end and whether the child was killed.
    class FakeProcesses < Ports::ProcessPort
      # @rbs @installed: Array[String]
      # @rbs @spawned: Array[String]
      # @rbs @bodies: Array[String]
      # @rbs @stopped: Array[Integer]
      # @rbs @broken: Array[Integer]
      # @rbs @scripted: Array[String]
      # @rbs @outputs: Array[String]
      # @rbs @captured: Array[String]
      # @rbs @environments: Array[String]
      # @rbs @slow: Array[String]
      # @rbs @timed_out: bool
      # @rbs @attempts: Integer
      # @rbs @holding: Array[String]
      # @rbs @waiting: Array[String]
      # @rbs @writers: Array[IO]
      # @rbs @begun: Array[IO]
      # @rbs @held: Array[IO]
      # @rbs @killed: Array[bool]
      # @rbs @exit_commands: Array[String]
      # @rbs @exit_codes: Array[Integer]
      # @rbs @jobs: Array[IO]
      # @rbs @job_commands: Array[String]
      # @rbs @job_ends: Array[bool]

      attr_reader :spawned #: Array[String]
      attr_reader :bodies #: Array[String]
      attr_reader :stopped #: Array[Integer]
      attr_reader :captured #: Array[String]
      attr_reader :environments #: Array[String]
      # Every spawn asked for, one refused for a command not installed
      # included.
      attr_reader :attempts #: Integer
      # For each output begin_capture answered and end_capture closed, in
      # the order closed, whether the child was killed.
      attr_reader :killed #: Array[bool]
      # For each output begin_job answered and end_job closed, in the order
      # closed, whether the job was cancelled.
      attr_reader :job_ends #: Array[bool]

      #: () -> void
      def initialize
        @installed = []
        @spawned = []
        @bodies = []
        @stopped = []
        @broken = []
        @scripted = []
        @outputs = []
        @captured = []
        @environments = []
        @slow = []
        @timed_out = false
        @attempts = 0
        @holding = []
        @waiting = []
        @writers = []
        @begun = []
        @held = []
        @killed = []
        @exit_commands = []
        @exit_codes = []
        @jobs = []
        @job_commands = []
        @job_ends = []
      end

      # Gives the command, its words joined by spaces, the output a capture
      # answers, replacing an earlier one.
      #: (String, String) -> void
      def script(command, output)
        at = @scripted.index(command)
        if at.nil?
          @scripted << command
          @outputs << output
        else
          @outputs[at] = output
        end
        nil
      end

      # Makes a capture of the command, its words joined by spaces, run
      # past its deadline: recorded, answering nil, timed_out? true.
      #: (String) -> void
      def time_out(command)
        @slow << command
      end

      # Makes a begun capture of the command, its words joined by spaces,
      # answer nothing until release gives it its output, as a slow child.
      #: (String) -> void
      def hold(command)
        @holding << command
      end

      # Gives the oldest held capture of the command its output and ends it,
      # as a child that answered at last; nothing when none waits.
      #: (String, String) -> void
      def release(command, output)
        found = @waiting.index(command)
        return if found.nil?
        at = found.to_i
        writer = writer_at(at)
        @waiting.delete_at(at)
        @writers.delete_at(at)
        fill(writer, output)
        writer.close
        nil
      end

      # Lets a command start.
      #: (String) -> void
      def install(command)
        @installed << command
        nil
      end

      # Makes a handle's input fail, as a broken pipe.
      #: (Integer) -> void
      def break_input(handle)
        @broken << handle
        nil
      end

      # The handle of the last spawn, the number of spawns so far.
      #: (Array[String]) -> Integer
      def spawn(argv)
        @attempts += 1
        return 0 if argv.empty? || !@installed.include?(argv[0])
        @spawned << argv.join(" ")
        @spawned.length
      end

      # Records the body of the frame, without its header.
      # @rbs handle: Integer
      # @rbs bytes: String
      def write(handle, bytes)
        return false if @broken.include?(handle) || @stopped.include?(handle)
        at = bytes.byteindex("\r\n\r\n").to_i
        @bodies << bytes.byteslice(at + 4, bytes.bytesize - at - 4).to_s
        true
      end

      #: (Integer) -> void
      def stop(handle)
        @stopped << handle
        nil
      end

      # Records the command and the variables added to its environment, as
      # NAME=value words in the order given, and answers its scripted
      # output.
      # @rbs argv: Array[String]
      # @rbs environment: Hash[String, String]
      def capture(argv, environment)
        @timed_out = false
        return nil if argv.empty? || !@installed.include?(argv[0])
        command = argv.join(" ")
        @captured << command
        words = []
        environment.each { |name, value| words << "#{name}=#{value}" }
        @environments << words.join(" ")
        if @slow.include?(command)
          @timed_out = true
          return nil
        end
        at = @scripted.index(command)
        at.nil? ? "" : @outputs[at]
      end

      # Records the command as capture does and answers a pipe: with the
      # scripted output and at its end, or, for a command made to time out,
      # open and silent. Nil for a command not installed.
      # @rbs argv: Array[String]
      # @rbs environment: Hash[String, String]
      def begin_capture(argv, environment)
        start_pipe(argv, environment)
      end

      # Closes the output and records whether the child was killed.
      # @rbs output: IO
      # @rbs kill: bool
      def end_capture(output, kill)
        at = 0
        at += 1 while at < @begun.length && !@begun[at].equal?(output)
        return if at >= @begun.length
        @begun.delete_at(at)
        output.close unless output.closed?
        @killed << kill
        nil
      end

      # Gives the job of the command, its words joined by spaces, the exit
      # status job_status answers, 0 by default.
      #: (String, Integer) -> void
      def exit_with(command, status)
        at = @exit_commands.index(command)
        if at.nil?
          @exit_commands << command
          @exit_codes << status
        else
          @exit_codes[at] = status
        end
        nil
      end

      # Starts the job as begin_capture starts a capture, with the scripted
      # output on a pipe at its end, or open and silent for a command made
      # to time out.
      # @rbs argv: Array[String]
      # @rbs environment: Hash[String, String]
      def begin_job(argv, environment)
        output = start_pipe(argv, environment)
        return nil if output.nil?
        @jobs << output
        @job_commands << argv.join(" ")
        output
      end

      # The status given with exit_with, 0 for a command with none; -1 for
      # an output that is not an open job's.
      # @rbs output: IO
      def job_status(output)
        at = job_at(output)
        return -1 if at < 0
        code = @exit_commands.index(@job_commands[at])
        code.nil? ? 0 : @exit_codes[code]
      end

      # Closes the output and records whether the job was cancelled.
      # @rbs output: IO
      # @rbs cancel: bool
      def end_job(output, cancel)
        at = job_at(output)
        return if at < 0
        @jobs.delete_at(at)
        @job_commands.delete_at(at)
        at = 0
        at += 1 while at < @begun.length && !@begun[at].equal?(output)
        @begun.delete_at(at) if at < @begun.length
        output.close unless output.closed?
        @job_ends << cancel
        nil
      end

      # Whether the command was installed by a test; a bool.
      # @rbs name: String
      def installed?(name)
        @installed.include?(name)
      end

      # Whether the last capture was of a command made to time out; a
      # bool.
      # @rbs skip
      def timed_out?
        @timed_out
      end

      # The method names of the bodies written, in order.
      #: () -> Array[String]
      def methods_sent
        names = []
        @bodies.each do |body|
          value = Json.parse(body)
          names << (value.is_a?(Hash) && Json.field(value, "method").is_a?(String) ? Json.field(value, "method").to_s : "result")
        end
        names
      end

      private

      # The held writer at the index, read through a typed reader of the
      # pinned list.
      #: (Integer) -> IO # the element reader of a pinned list
      def writer_at(i)
        @writers[i]
      end

      # Records the command as capture does and answers the read end of its
      # pipe, typed, so begin_capture and begin_job answer an IO or nil and not
      # what their family of methods answers. IO.pipe answers two IO objects
      # as an array Spinel types untyped, so they are taken apart by a
      # multiple assignment, which types them.
      #: (Array[String], Hash[String, String]) -> IO?
      def start_pipe(argv, environment)
        return nil if argv.empty? || !@installed.include?(argv[0])
        command = argv.join(" ")
        @captured << command
        words = []
        environment.each { |name, value| words << "#{name}=#{value}" }
        @environments << words.join(" ")
        reader, writer = IO.pipe
        pipe_for(command, reader, writer)
      end

      # Answers the read end of the pipe of a command: filled and closed, or
      # open and silent for a command made to time out, or held until
      # release.
      #: (String, IO, IO) -> IO
      def pipe_for(command, reader, writer)
        @held << writer
        if @slow.include?(command)
          @begun << reader
          return reader
        end
        if @holding.include?(command)
          @waiting << command
          @writers << writer
          @begun << reader
          return reader
        end
        at = @scripted.index(command)
        fill(writer, at.nil? ? "" : @outputs[at])
        writer.close
        @begun << reader
        reader
      end

      # The place of the output among the open jobs, -1 when it is none.
      #: (IO) -> Integer
      def job_at(output)
        at = 0
        while at < @jobs.length
          return at if @jobs[at].equal?(output)
          at += 1
        end
        -1
      end

      # Writes as much of the text as the pipe takes without waiting.
      #: (IO, String) -> void
      def fill(pipe, text)
        written = 0
        while written < text.bytesize
          count = pipe.write_nonblock(text.byteslice(written, text.bytesize - written).to_s, exception: false)
          break unless count.is_a?(Integer)
          written += count
        end
        nil
      end
    end
  end
end
