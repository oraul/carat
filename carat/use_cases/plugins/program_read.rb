require_relative "../../ports/async_port"
require_relative "../../ports/process_port"

module Carat
  module UseCases
    # One program read by a task: it starts the program through the process
    # port without waiting and reads its output on the async port, which
    # parks the task while nothing can be read, so the loop keeps turning
    # while the child runs. read answers what run_program answers: the
    # output, at most LIMIT bytes cut before a character, and "" with
    # failure saying why when the program cannot start ("cannot run NAME"),
    # runs past SECONDS and is killed ("NAME ran past 2 seconds"), or
    # answers bytes that are not UTF-8; failure is "" after a read that
    # went well.
    class ProgramRead
      LIMIT = 65_536
      SECONDS = 2.0
      private_constant :LIMIT, :SECONDS

      # @rbs @processes: Ports::ProcessPort
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @failure: String

      # Why the last read failed, "" when it did not.
      attr_reader :failure #: String

      #: (processes: Ports::ProcessPort, tasks: Ports::AsyncPort) -> void
      def initialize(processes:, tasks:)
        @processes = processes
        @tasks = tasks
        @failure = ""
      end

      # Runs the program with the variables added to its environment and
      # reads its output, as the task that calls it.
      #: (Array[String], Hash[String, String]) -> String
      def read(argv, environment)
        @failure = ""
        output = @processes.begin_capture(argv, environment)
        if output.nil?
          @failure = "cannot run #{argv[0]}"
          return ""
        end
        text = @tasks.read_within(output, LIMIT, SECONDS)
        if text.nil?
          @processes.end_capture(output, true)
          @failure = "#{argv[0]} ran past 2 seconds"
          return ""
        end
        @processes.end_capture(output, false)
        text = text.byteslice(0, cut_point(text)).to_s if text.bytesize > LIMIT
        unless text.valid_encoding?
          @failure = "#{argv[0]} answered bytes that are not UTF-8"
          return ""
        end
        text
      end

      private

      # The byte offset at or below LIMIT where text can be cut without
      # splitting a UTF-8 character: back past the continuation bytes (0x80
      # to 0xBF) at the limit, at most three, the most a character holds
      # after its lead byte, so a cut of valid text stays valid and a cut of
      # other bytes stays near the limit.
      #: (String) -> Integer
      def cut_point(text)
        at = LIMIT
        steps = 0
        while steps < 3 && at > 0 && (text.getbyte(at).to_i & 0xC0) == 0x80
          at -= 1
          steps += 1
        end
        at
      end
    end
  end
end
