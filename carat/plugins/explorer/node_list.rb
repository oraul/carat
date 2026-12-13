require_relative "node"

module Carat
  module Plugins
    module Explorer
      # The nodes one directory lists, in the order the tree shows them: a
      # list of program objects, so a class of its own with a pinned list
      # and a typed reader, which no caller hands an untyped array to.
      class NodeList
        # @rbs @items: Array[untyped] # a list of program objects behind a typed reader

        #: () -> void
        def initialize
          @items = []
        end

        #: (Node) -> void
        def add(node)
          @items << node
          nil
        end

        #: () -> Integer
        def count
          @items.length
        end

        #: (Integer) -> Node
        def at(i)
          @items[i]
        end
      end
    end
  end
end
