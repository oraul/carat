require_relative "../domain/container_listener"
require_relative "../domain/control_text"
require_relative "../domain/job_listener"

module Carat
  module Adapters
    # The listener of the job behind a start, stop, or restart: it keeps the
    # last line the tool wrote and, when the job ends, tells the request's
    # listener how it went, once: done with "" for a status of 0, else the
    # tool's name, the status, and the last line cleaned of controls, or the
    # reason the tool could not run.
    class ContainerOutcome < Domain::JobListener
      NOTE_BYTES = 160
      private_constant :NOTE_BYTES

      # @rbs @listener: Domain::ContainerListener
      # @rbs @tool: String
      # @rbs @last: String

      #: (listener: Domain::ContainerListener, tool: String) -> void
      def initialize(listener:, tool:)
        @listener = listener
        @tool = tool
        @last = ""
      end

      # @rbs text: String
      def line(text)
        @last = text unless text.empty?
      end

      # @rbs status: Integer
      # @rbs failure: String
      def ended(status, failure)
        unless failure.empty?
          @listener.done(failure)
          return nil
        end
        if status == 0
          @listener.done("")
          return nil
        end
        note = Domain::ControlText.plain(@last, NOTE_BYTES)
        @listener.done(note.empty? ? "#{@tool} ended with status #{status}" : "#{@tool} ended with status #{status}: #{note}")
        nil
      end
    end
  end
end
