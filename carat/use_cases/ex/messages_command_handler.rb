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
    # The two hit-enter listings that have a clear, as variants of one class
    # (the way BufferCommandHandler serves the buffer commands).
    #
    # :mes[sages] (variant :messages) shows the message history: one entry on
    # the message row, several as a listing with the hit-enter prompt, none
    # as nothing; the output itself is not kept. :messages clear empties the
    # history, and any other argument is refused as Vim refuses it.
    #
    # :tasks (variant :tasks) shows the background work the async port
    # reports (docs/design.md section 8): the failures, the tasks that run,
    # and the slowest step of the session, as a listing like :messages, or
    # `No background tasks` when there is nothing. Opening it lets the next
    # failure raise its notification again. :tasks clear forgets the failures
    # and the slowest step, and any other argument is refused. The rows are
    # plain text: a control character of a cell is cleaned here, row by row.
    class MessagesCommandHandler < ExHandler
      # The most bytes of a row of the tasks listing.
      ROW_LIMIT = 400
      private_constant :ROW_LIMIT

      # @rbs @tasks: Ports::AsyncPort
      # @rbs @notices: Domain::Notices
      # @rbs @variant: Symbol

      #: (spec: String, tasks: Ports::AsyncPort, notices: Domain::Notices, variant: Symbol) -> void
      def initialize(spec:, tasks:, notices:, variant:)
        super(spec: spec)
        @tasks = tasks
        @notices = notices
        @variant = variant
      end

      # @rbs state: Domain::EditorState
      # @rbs command: Domain::ExCommand
      def call(state, command)
        return background(state, command) if @variant == :tasks
        args = command.args.strip
        history = state.message_history
        if args == "clear"
          history.clear
          return Outcome.none
        end
        return Outcome.failure("E474: Invalid argument") unless args.empty?
        state.show_output(history.to_s) if history.count > 0
        Outcome.none
      end

      # Registers :messages after the language server commands, and :tasks
      # right after it; no Vim command shares the spelling of :tasks.
      #: (ExTable, Ports::AsyncPort, Domain::Notices) -> void
      def self.register(table, tasks, notices)
        table.register(MessagesCommandHandler.new(spec: "mes[sages]", tasks: tasks, notices: notices, variant: :messages), "Show the message history")
        table.register(MessagesCommandHandler.new(spec: "tasks", tasks: tasks, notices: notices, variant: :tasks), "Show the background tasks")
      end

      private

      # :tasks and :tasks clear.
      #: (Domain::EditorState, Domain::ExCommand) -> Outcome
      def background(state, command)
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
