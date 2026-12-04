require_relative "../../domain/editor_state"
require_relative "../../domain/ex_grammar"
require_relative "../../domain/ex_command"
require_relative "../../domain/ex_range"
require_relative "../../domain/last_search"
require_relative "../../domain/last_substitute"
require_relative "../../domain/range_finder"
require_relative "../../domain/search_budget"
require_relative "../../domain/messages"
require_relative "../../domain/motions"
require_relative "../outcome"
require_relative "ex_table"
require_relative "command_runner"

module Carat
  module UseCases
    # Parses a command line and runs the ex command it names: the first
    # handler of the ex table, in registration order, whose name the typed
    # name matches from its abbreviation to its full name. The core
    # commands come first and the plugin commands after them; a name no
    # handler takes is E492, and a range before a command that takes none
    # E481. A range with no command moves the cursor to its last line,
    # keeping the wanted column as G does. It knows no command name: each
    # feature registers its handlers in the table, which may still be filled
    # after the runner is built: the plugin host receives the runner first
    # and the plugin command handler, registered last, the host.
    class ExecuteEx < CommandRunner
      attr_reader :commands #: ExTable

      # @rbs @last_search: Domain::LastSearch
      # @rbs @last_substitute: Domain::LastSubstitute
      # @rbs @budget: Domain::SearchBudget

      #: (commands: ExTable, last_search: Domain::LastSearch, last_substitute: Domain::LastSubstitute) -> void
      def initialize(commands:, last_search:, last_substitute:)
        @commands = commands
        @last_search = last_search
        @last_substitute = last_substitute
        @budget = Domain::SearchBudget.new(left: Domain::SearchBudget::SEARCH)
      end

      # Returns the handler's outcome, E492, or E481.
      # @rbs state: Domain::EditorState
      # @rbs text: String
      def call(state, text)
        command = Domain::ExGrammar.parse(text)
        if searched?(command.range)
          lines = pattern_lines(state, command.range)
          return Outcome.failure(lines.error) unless lines.ok?
          command = numbered(command, lines)
        end
        if command.name.empty?
          return unknown(text) unless command.args.empty?
          return command.range.empty? ? Outcome.none : go_to(state, command.range)
        end
        handler = @commands.find(command.name)
        return unknown(text) if handler.nil?
        return Outcome.failure("E481: No range allowed") unless command.range.empty? || handler.ranged?
        handler.call(state, command)
      end

      private

      # Whether a range holds a pattern address, which the handlers do not
      # read: it is turned into line numbers before they run.
      #: (String) -> bool
      def searched?(range)
        range.include?("/") || range.include?("?")
      end

      # The lines a range with a pattern names, the patterns read under
      # one search budget for the whole command.
      #: (Domain::EditorState, String) -> Domain::ExRange
      def pattern_lines(state, range)
        memory = @last_substitute
        options = state.options
        @budget.reset(Domain::SearchBudget::SEARCH)
        finder = Domain::RangeFinder.new(buffer: state.buffer, last_source: @last_search.pattern, ignorecase: options.ignorecase, smartcase: options.smartcase, previous: memory.previous, previous_kept: memory.previous_kept, budget: @budget, enabled: true)
        Domain::ExRange.resolve_with(range, state.cursor.row, state.buffer.line_count, state.window.last_selection, finder)
      end

      # The command with its range as the line numbers lines holds, one
      # address for one, two for more.
      #: (Domain::ExCommand, Domain::ExRange) -> Domain::ExCommand
      def numbered(command, lines)
        range = lines.addresses == 1 ? (lines.first + 1).to_s : "#{lines.first + 1},#{lines.last + 1}"
        Domain::ExCommand.new(range: range, name: command.name, bang: command.bang, args: command.args, literal: command.literal)
      end

      # A range alone: the cursor to its last line, recording the position
      # left in the window's jump list.
      #: (Domain::EditorState, String) -> Outcome
      def go_to(state, range)
        cursor = state.cursor
        lines = Domain::ExRange.resolve(range, cursor.row, state.buffer.line_count, state.window.last_selection)
        return Outcome.failure(lines.error) unless lines.ok?
        state.window.record_jump
        cursor.row = lines.last
        cursor.col = Domain::Motions.wanted_col(state, lines.last)
        Outcome.none
      end

      #: (String) -> Outcome
      def unknown(text)
        shown = text.strip
        shown = shown[1, shown.length - 1] while shown.start_with?(":")
        Outcome.failure(Domain::Messages.not_an_editor_command(shown))
      end
    end
  end
end
