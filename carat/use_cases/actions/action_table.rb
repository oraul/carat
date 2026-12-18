require_relative "action_handler"

module Carat
  module UseCases
    # The registered action handlers, in registration order, with an index
    # from action name to position. A name is registered once; a second
    # registration is refused. One namespace handler may stand for every
    # name under a prefix that no exact entry takes, which is how the
    # plugin.<name>.<action> actions reach the plugin host. Each name is
    # registered with a short description of what it does, which the key
    # hints show beside its keys; a plugin's actions are described by its
    # manifest instead. The kind the grammar reads an action as is found
    # once, when its handler is registered, by asking the handler.
    class ActionTable
      # The kinds the grammar reads an action as, :action last: the one
      # every action of another kind completes as.
      GRAMMAR_KINDS = [:motion, :find, :operator, :text_object, :register, :char, :search, :action]
      private_constant :GRAMMAR_KINDS

      # @rbs @handlers: Array[untyped] # a list of program objects behind a typed reader
      # @rbs @index: Hash[String, Integer]
      # @rbs @names: Array[String]
      # @rbs @descriptions: Array[String]
      # @rbs @kinds: Array[Integer] # places in GRAMMAR_KINDS
      # @rbs @namespace_kind: Integer
      # @rbs @prefix: String
      # @rbs @namespace: ActionHandler?

      #: () -> void
      def initialize
        @handlers = []
        @index = {}
        @names = []
        @descriptions = []
        @kinds = []
        @namespace_kind = GRAMMAR_KINDS.length - 1
        @prefix = ""
        @namespace = nil
      end

      # Registers the handler under the name with its description; false,
      # and nothing added, when the name is already registered.
      #: (String, ActionHandler, String) -> bool
      def register(name, handler, description)
        return false if @index.key?(name)
        @index[name] = @handlers.length
        @handlers << handler
        @names << name
        @descriptions << description
        @kinds << kind_in(handler)
        true
      end

      # Registers the handler for every name that starts with prefix and
      # has no entry of its own; false when a namespace is registered.
      #: (String, ActionHandler) -> bool
      def register_namespace(prefix, handler)
        return false unless @namespace.nil?
        @prefix = prefix
        @namespace = handler
        @namespace_kind = kind_in(handler)
        true
      end

      # The handler for the name, or nil when none is registered.
      #: (String) -> ActionHandler?
      def find(name)
        at = @index[name]
        return handler_at(at) unless at.nil?
        return @namespace if !@prefix.empty? && name.start_with?(@prefix)
        nil
      end

      # How the grammar reads the action: the kind its handler was
      # registered with, or :action for a name with no handler.
      #: (String) -> Symbol
      def kind_of(name)
        at = @index[name]
        return GRAMMAR_KINDS[@kinds[at]] unless at.nil?
        return GRAMMAR_KINDS[@namespace_kind] if !@prefix.empty? && name.start_with?(@prefix)
        :action
      end

      # The description the name was registered with, or "" for a name
      # with no entry of its own.
      #: (String) -> String
      def describe(name)
        at = @index[name]
        return "" if at.nil?
        @descriptions[at]
      end

      #: (String) -> bool
      def include?(name)
        @index.key?(name)
      end

      # The registered names, in registration order.
      #: () -> Array[String]
      def names
        @names
      end

      #: () -> Integer
      def count
        @handlers.length
      end

      #: (Integer) -> ActionHandler
      def handler_at(i)
        @handlers[i]
      end

      private

      # The place in GRAMMAR_KINDS of the kind the handler reads as, the
      # last (:action) when none.
      #: (ActionHandler) -> Integer
      def kind_in(handler)
        last = GRAMMAR_KINDS.length - 1
        i = 0
        i += 1 while i < last && !handler.reads_as?(GRAMMAR_KINDS[i])
        i
      end
    end
  end
end
