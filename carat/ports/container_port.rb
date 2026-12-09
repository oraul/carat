require_relative "../domain/container_listener"

module Carat
  module Ports
    # The containers of the machine, however a tool lists them: a request
    # names the operation and its listener, runs as a task on the async
    # port so the editor thread never waits on it, and answers plain
    # values to the listener on the editor thread, a container's id, name,
    # image, and state. Each method answers the task's id, a positive
    # number the caller may cancel on the async port, or 0 when the request
    # was refused before any task: an id that is not 12 to 64 hexadecimal
    # digits, or no container tool to run. The listener has then heard done
    # with the reason, and nothing ran. Nothing here says which tool runs.
    # The base answers nothing; the adapter is the one that knows.
    class ContainerPort
      # Lists every container, running or not: the listener hears found for
      # each, then done.
      # @rbs listener: Domain::ContainerListener
      def list(listener)
        raise NotImplementedError, "ContainerPort#list"
      end

      # Starts the container; the listener hears done.
      # @rbs id: String
      # @rbs listener: Domain::ContainerListener
      def start(id, listener)
        raise NotImplementedError, "ContainerPort#start"
      end

      # Stops the container; the listener hears done.
      # @rbs id: String
      # @rbs listener: Domain::ContainerListener
      def stop(id, listener)
        raise NotImplementedError, "ContainerPort#stop"
      end

      # Restarts the container; the listener hears done.
      # @rbs id: String
      # @rbs listener: Domain::ContainerListener
      def restart(id, listener)
        raise NotImplementedError, "ContainerPort#restart"
      end

      # Follows the container's logs: the listener hears line for each line
      # as it comes and ended once, when the job ends; cancelling the task
      # ends the job and its child and the listener hears nothing more.
      # @rbs id: String
      # @rbs listener: Domain::ContainerListener
      def logs(id, listener)
        raise NotImplementedError, "ContainerPort#logs"
      end
    end
  end
end
