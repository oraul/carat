require_relative "../../ports/async_port"
require_relative "../../ports/process_port"

module Carat
  module UseCases
    # One program read by a task: it starts the program through the process
    # port without waiting and reads its output on the async port, which
    # parks the task while nothing can be read, so the loop keeps turning
    # while the child runs. read answers the output, the whole of it; when
    # the program cannot start it answers "" and failure says why, "" after
    # a read that went well.
    class ProgramRead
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
      # reads its output to the end, as the task that calls it.
      #: (Array[String], Hash[String, String]) -> String
      def read(argv, environment)
        @failure = ""
        output = @processes.begin_capture(argv, environment)
        if output.nil?
          @failure = "cannot run #{argv[0]}"
          return ""
        end
        text = @tasks.read_all(output)
        @processes.end_capture(output, false)
        text
      end
    end
  end
end
