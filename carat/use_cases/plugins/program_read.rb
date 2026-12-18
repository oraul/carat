require_relative "../../ports/async_port"
require_relative "../../ports/process_port"

module Carat
  module UseCases
    # One program read by a task: it starts the program through the process
    # port without waiting and reads its output on the async port, which
    # parks the task while nothing can be read, so the loop keeps turning
    # while the child runs. read answers what run_program answers: the
    # output, at most LIMIT bytes cut before a character, and "" with
    # the failure saying why when the program cannot start ("cannot run
    # NAME"), runs past SECONDS and is killed ("NAME ran past 2 seconds"),
    # or answers bytes that are not UTF-8; the failure is "" after a read
    # that went well, and the task is handed both in the one answer. A
    # read that is cancelled midway, abandon, kills and reaps the child,
    # and so does one that stops at the limit.
    class ProgramRead
      # What a read answers: the output and why it failed, "" when it did
      # not. A Data value: equal by value and frozen.
      class Answer < Data.define(:text, :failure)
        # @rbs @text: String
        # @rbs @failure: String
      end

      LIMIT = 65_536
      SECONDS = 2.0
      private_constant :LIMIT, :SECONDS

      # @rbs @processes: Ports::ProcessPort
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @output: IO?
      # @rbs @text: String?

      #: (processes: Ports::ProcessPort, tasks: Ports::AsyncPort) -> void
      def initialize(processes:, tasks:)
        @processes = processes
        @tasks = tasks
        @output = nil
        @text = nil
      end

      # Runs the program with the variables added to its environment and
      # reads its output, as the task that calls it.
      #: (Array[String], Hash[String, String]) -> Answer
      def read(argv, environment)
        @output = @processes.begin_capture(argv, environment)
        output = @output
        return Answer.new(text: "", failure: "cannot run #{argv[0]}") if output.nil?
        @text = @tasks.read_within(output, LIMIT, SECONDS)
        text = @text
        @output = nil
        if text.nil?
          @processes.end_capture(output, true)
          return Answer.new(text: "", failure: "#{argv[0]} ran past 2 seconds")
        end
        past = text.bytesize > LIMIT
        @processes.end_capture(output, past)
        text = text.byteslice(0, cut_point(text)).to_s if past
        return Answer.new(text: "", failure: "#{argv[0]} answered bytes that are not UTF-8") unless text.valid_encoding?
        Answer.new(text: text, failure: "")
      end

      # Kills and reaps the child of a read that is cancelled before it
      # ends; nothing when none runs.
      #: () -> void
      def abandon
        output = @output
        return nil if output.nil?
        @output = nil
        @processes.end_capture(output, true)
        nil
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
