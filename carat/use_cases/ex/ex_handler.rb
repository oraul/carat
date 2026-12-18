require_relative "../../domain/editor_state"
require_relative "../../domain/ex_command"
require_relative "../../domain/ex_name"
require_relative "../outcome"

module Carat
  module UseCases
    # The input port of an ex command: the handler carries its name in
    # Vim's notation name[suffix] and runs the parsed command line. The
    # ExTable offers a typed name to each handler in registration order
    # and runs the first that matches.
    class ExHandler
      # @rbs @name: Domain::ExName

      #: (spec: String) -> void
      def initialize(spec:)
        @name = Domain::ExName.parse(spec)
      end

      # Whether text is one or more ASCII digits, the shape of a count or a
      # number the ex handlers read.
      #: (String) -> bool
      def self.digits?(text)
        return false if text.empty?
        i = 0
        while i < text.bytesize
          code = text.getbyte(i).to_i
          return false if code < 48 || code > 57
          i += 1
        end
        true
      end

      # Enters the handler's names into the table's containers, the table
      # registering it at place at: the full name and the abbreviation in
      # the index, the notation and the full name in the lists. A handler
      # with an empty name, the plugin commands, enters none and is
      # accepted; false, and nothing entered, when the full name or the
      # abbreviation is taken.
      #: (Hash[String, Integer], Integer, Array[String], Array[String]) -> bool
      def enter(index, at, names, fulls)
        full = @name.full
        return true if full.empty?
        return false if index.key?(full) || index.key?(@name.short)
        index[full] = at
        index[@name.short] = at
        names << @name.to_s
        fulls << full
        true
      end

      # Whether the typed name names this command.
      # @rbs typed: String
      def matches?(typed)
        @name.match?(typed)
      end

      # Whether the command takes a range: true for a command that
      # resolves one itself, false here, so ExecuteEx answers E481.
      #: () -> bool
      def ranged?
        false
      end

      # Runs the command and returns the Outcome to report. The base answers a
      # failure rather than raising: a raising base joins its nil into the
      # return of every handler, which widens the outcome every caller reports.
      # @rbs state: Domain::EditorState
      # @rbs command: Domain::ExCommand
      def call(state, command)
        Outcome.failure("ExHandler#call: not implemented")
      end
    end
  end
end
