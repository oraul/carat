require_relative "../ports/message_queue_port"
require_relative "../domain/service_message"

module Carat
  module Doubles
    # The message queue as an array: a test pushes what a server's reader
    # thread would, and the editor pops it.
    class MemoryQueue < Ports::MessageQueuePort
      # @rbs @items: Array[untyped] # a list of program objects behind a typed reader

      #: () -> void
      def initialize
        @items = []
      end

      #: (Domain::ServiceMessage) -> void
      def push(message)
        @items << message
        nil
      end

      # The oldest message, or nil when there is none.
      # @rbs skip
      def pop
        return nil if @items.empty?
        message = first_message
        @items.shift
        message
      end

      # Pushes one body from a server.
      #: (Integer, String) -> void
      def body(handle, text)
        push(Domain::ServiceMessage.new(handle: handle, kind: "body", text: text))
        nil
      end

      # How many messages wait.
      #: () -> Integer
      def count
        @items.length
      end

      private

      # The oldest message, read through a typed reader of the pinned list.
      #: () -> Domain::ServiceMessage # the element reader of a pinned list
      def first_message
        @items[0]
      end
    end
  end
end
