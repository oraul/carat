require_relative "container"
require_relative "job_listener"

module Carat
  module Domain
    # What owns a container request: it hears each container of a list as
    # found, in the order the tool listed them, and then, once, done, with
    # the reason the request failed or "" when it went well; a list and a
    # start, stop, or restart end with done. The logs of a container end
    # as a job does, line by line and then ended, so this is a JobListener
    # and a logs request reuses the job's streaming. Every call is made on
    # the editor thread, between keys. The text of a container is raw: its
    # owner cleans it where it shows it.
    class ContainerListener < JobListener
      # Takes one container of a list.
      # @rbs container: Container
      def found(container)
      end

      # Takes the end of a list, a start, a stop, or a restart: the reason
      # it failed ("" when it did not).
      # @rbs failure: String
      def done(failure)
      end
    end
  end
end
