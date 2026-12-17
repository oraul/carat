require_relative "../../domain/control_text"
require_relative "../../domain/editor_state"
require_relative "../../domain/messages"
require_relative "../../domain/notices"
require_relative "../../ports/async_port"
require_relative "../outcome"
require_relative "ex_handler"
require_relative "ex_table"

module Carat
  module UseCases
    # :tasks shows the background work the async port reports (docs/design.md
    # section 8): the failures, the tasks that run, and the slowest step of
    # the session, as a listing like :messages (one row on the message row,
    # several with the hit-enter prompt), or `No background tasks` when
    # there is nothing. Opening it lets the next failure raise its
    # notification again. :tasks clear forgets the failures and the slowest
    # step, and any other argument is refused. The rows are plain text: a
    # control character of a cell is cleaned here, row by row.
    class TasksCommandHandler < ExHandler
      # The most bytes of a row of the listing.
      ROW_LIMIT = 400
      private_constant :ROW_LIMIT

      # @rbs @tasks: Ports::AsyncPort
      # @rbs @notices: Domain::Notices

      #: (spec: String, tasks: Ports::AsyncPort, notices: Domain::Notices) -> void
      def initialize(spec:, tasks:, notices:)
        super(spec: spec)
        @tasks = tasks
        @notices = notices
      end

      # @rbs state: Domain::EditorState
      # @rbs command: Domain::ExCommand
      def call(state, command)
        args = command.args.strip
        if args == "clear"
          @tasks.clear_report
          return Outcome.none
        end
        return Outcome.failure(Domain::Messages.invalid_argument(args)) unless args.empty?
        @notices.reopen_failures
        text = @tasks.report
        return Outcome.success("No background tasks") if text.empty?
        state.show_output(clean(text))
        Outcome.none
      end

      # Registers :tasks after :messages; no Vim command shares its spelling.
      #: (ExTable, Ports::AsyncPort, Domain::Notices) -> void
      def self.register(table, tasks, notices)
        table.register(TasksCommandHandler.new(spec: "tasks", tasks: tasks, notices: notices), "Show the background tasks")
      end

      private

      # The report with each row cleaned of control characters.
      #: (String) -> String
      def clean(text)
        rows = text.split("\n")
        out = []
        i = 0
        while i < rows.length
          out << Domain::ControlText.line(rows[i], ROW_LIMIT)
          i += 1
        end
        out.join("\n")
      end
    end
  end
end
