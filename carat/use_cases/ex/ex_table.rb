require_relative "ex_handler"

module Carat
  module UseCases
    # The registered ex command handlers in registration order, which is
    # the order of precedence when two accept a typed name, as in Vim's
    # command table, with an index from each full name and abbreviation
    # to its position. A handler whose full name or abbreviation is
    # already registered is refused. A handler with an empty name, the
    # plugin commands, is matched by asking it, after the named ones.
    # Each named command is registered with a short description, which
    # the command palette shows beside it, as an action is.
    class ExTable
      # @rbs @handlers: Array[untyped] # a list of program objects behind a typed reader
      # @rbs @index: Hash[String, Integer]
      # @rbs @names: Array[String]
      # @rbs @full_names: Array[String]
      # @rbs @fulls: Array[String] # the full name of each handler, "" for an unnamed one
      # @rbs @descriptions: Hash[String, String]

      #: () -> void
      def initialize
        @handlers = []
        @index = {}
        @names = []
        @full_names = []
        @fulls = []
        @descriptions = {}
      end

      # Registers the handler, which enters the name it carries, with the
      # description the palette shows for a named one; false, and nothing
      # added, when its full name or abbreviation is taken.
      #: (ExHandler, String) -> bool
      def register(handler, description)
        before = @full_names.length
        return false unless handler.enter(@index, @handlers.length, @names, @full_names)
        named = @full_names.length > before
        @descriptions[@full_names[before]] = description if named
        @fulls << (named ? @full_names[before] : "")
        @handlers << handler
        true
      end

      # The first handler, in registration order, that the typed name
      # names, or nil.
      #: (String) -> ExHandler?
      def find(typed)
        return nil if typed.empty?
        i = 0
        while i < @handlers.length
          handler = handler_at(i)
          return handler if handler.matches?(typed)
          i += 1
        end
        nil
      end

      # The full name of the first handler, in registration order, that the
      # typed name names; "" for none, and for an unnamed handler.
      #: (String) -> String
      def full_name(typed)
        return "" if typed.empty?
        i = 0
        while i < @handlers.length
          return @fulls[i] if handler_at(i).matches?(typed)
          i += 1
        end
        ""
      end

      # The registered names in Vim's notation, in registration order.
      #: () -> Array[String]
      def names
        @names
      end

      # The full names of the named commands, in registration order.
      #: () -> Array[String]
      def full_names
        @full_names
      end

      # The description of a command by its full name, "" for none.
      #: (String) -> String
      def describe(full)
        text = @descriptions[full]
        text.nil? ? "" : text
      end

      #: () -> Integer
      def count
        @handlers.length
      end

      private

      #: (Integer) -> ExHandler
      def handler_at(i)
        @handlers[i]
      end
    end
  end
end
