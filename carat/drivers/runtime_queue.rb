require_relative "../ports/message_queue_port"
require_relative "../domain/service_message"

module Carat
  module Drivers
    # The message queue over the runtime's Queue, the only object a
    # service thread and the editor thread both hold. One consumer, the
    # editor thread, so a pop after empty? never waits.
    class RuntimeQueue < Ports::MessageQueuePort
      # @rbs @queue: untyped # a queue of any message

      #: () -> void
      def initialize
        @queue = Queue.new
      end

      #: (Domain::ServiceMessage) -> void
      def push(message)
        @queue.push(message)
        nil
      end

      # The oldest message, or nil when there is none.
      #: () -> Domain::ServiceMessage?
      def pop
        return nil if @queue.empty?
        message = @queue.pop
        return message if message.is_a?(Domain::ServiceMessage)
        nil
      end
    end
  end
end
