require_relative "../domain/async_task"
require_relative "../domain/container_listener"
require_relative "fake_containers"

module Carat
  module Doubles
    # One request of FakeContainers as the task the async port runs: it
    # parks nothing and answers no text, and the port's tick applies it, the
    # double then answering the listener, or holding the call while a test
    # holds the double. A call cancelled before its tick is noted by the
    # double.
    class FakeContainerCall < Domain::AsyncTask
      # @rbs @containers: FakeContainers
      # @rbs @verb: String
      # @rbs @id: String
      # @rbs @listener: Domain::ContainerListener

      #: (containers: FakeContainers, verb: String, id: String, listener: Domain::ContainerListener) -> void
      def initialize(containers:, verb:, id:, listener:)
        @containers = containers
        @verb = verb
        @id = id
        @listener = listener
      end

      #: () -> String
      def run
        ""
      end

      #: (String) -> void
      def apply(result)
        @containers.arrive(self)
      end

      # Answers the listener, as the double's script says.
      #: () -> void
      def answer
        @containers.answer(@verb, @id, @listener)
        nil
      end

      #: () -> void
      def abandon
        @containers.note_cancelled("#{@verb} #{@id}")
        nil
      end

      #: () -> String
      def owner
        "editor"
      end

      #: () -> String
      def label
        "container #{@verb}"
      end
    end
  end
end
