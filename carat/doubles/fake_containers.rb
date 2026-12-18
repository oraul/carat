require_relative "../ports/container_port"
require_relative "../ports/async_port"
require_relative "../domain/container"
require_relative "fake_container_call"

module Carat
  module Doubles
    # The container port over a scripted list, for the panel and the logs
    # to be tested against: add gives it containers, every request is
    # recorded in calls, a request is a task of the async port a test ticks,
    # fail_with makes each answer fail with a reason, hold keeps each
    # request unanswered at its tick until release answers them, as a slow
    # tool does, refuse_with makes each request refused at once, as the
    # adapter refuses them when no tool is found, and script_logs gives a
    # container's logs, or stream_logs leaves a container's logs open after
    # their tick for push_line to give lines and finish_logs to end. A request with
    # an id that is not 12 to 64 hexadecimal digits is refused as the
    # adapter refuses it: done with a reason, nothing submitted. A request
    # cancelled before its tick is listed in cancelled and answers nothing.
    class FakeContainers < Ports::ContainerPort
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @ids: Array[String]
      # @rbs @names: Array[String]
      # @rbs @images: Array[String]
      # @rbs @states: Array[String]
      # @rbs @calls: Array[String]
      # @rbs @cancelled: Array[String]
      # @rbs @failure: String
      # @rbs @refusal: String
      # @rbs @held: bool
      # @rbs @waiting: Array[FakeContainerCall]
      # @rbs @log_ids: Array[String]
      # @rbs @log_lines: Array[String]
      # @rbs @log_statuses: Array[Integer]
      # @rbs @streams: Array[String]
      # @rbs @open_ids: Array[String]
      # @rbs @open_listeners: Array[Domain::ContainerListener]

      # Every request that was accepted, as its verb and its id (list has
      # none), in the order asked.
      attr_reader :calls #: Array[String]
      # The accepted requests cancelled before their tick, in order.
      attr_reader :cancelled #: Array[String]

      #: (tasks: Ports::AsyncPort) -> void
      def initialize(tasks:)
        @tasks = tasks
        @ids = []
        @names = []
        @images = []
        @states = []
        @calls = []
        @cancelled = []
        @failure = ""
        @refusal = ""
        @held = false
        @waiting = []
        @log_ids = []
        @log_lines = []
        @log_statuses = []
        @streams = []
        @open_ids = []
        @open_listeners = []
      end

      # Gives the list a container.
      #: (String, String, String, String) -> void
      def add(id, name, image, state)
        @ids << id
        @names << name
        @images << image
        @states << state
      end

      # Makes each answer end with the failure, a list holding no container;
      # "" makes them go well again.
      #: (String) -> void
      def fail_with(reason)
        @failure = reason
      end

      # Makes each request refused at once, the listener hearing done with
      # the reason and no task submitted, as with no tool found; "" makes
      # them be accepted again.
      #: (String) -> void
      def refuse_with(reason)
        @refusal = reason
      end

      # Keeps each request unanswered at its tick until release.
      #: () -> void
      def hold
        @held = true
      end

      # Answers every held request, in the order it was asked, and stops
      # holding.
      #: () -> void
      def release
        @held = false
        count = @waiting.length
        i = 0
        while i < count
          call = waiting_first
          @waiting.shift
          call.answer
          i += 1
        end
        nil
      end

      # Gives the container's logs: the lines its request answers, then
      # its end with the status.
      #: (String, Array[String], Integer) -> void
      def script_logs(id, lines, status)
        @log_ids << id
        @log_lines << lines.join("\n")
        @log_statuses << status
      end

      # Leaves the container's logs open after their tick: a request for
      # them hears nothing until push_line gives it a line or finish_logs
      # ends it, as a job that follows a running container does.
      #: (String) -> void
      def stream_logs(id)
        @streams << id
      end

      # Gives the line to each open logs request of the container.
      #: (String, String) -> void
      def push_line(id, text)
        i = 0
        while i < @open_ids.length
          open_at(i).line(text.dup) if @open_ids[i] == id
          i += 1
        end
      end

      # Ends each open logs request of the container with the status, and
      # the failure the double holds, once.
      #: (String, Integer) -> void
      def finish_logs(id, status)
        i = 0
        kept = []
        while i < @open_ids.length
          if @open_ids[i] == id
            open_at(i).ended(status, @failure)
          else
            kept << i
          end
          i += 1
        end
        keep(kept)
        nil
      end

      #: (Domain::ContainerListener) -> Integer
      def list(listener)
        request("list", "", listener)
      end

      #: (String, Domain::ContainerListener) -> Integer
      def start(id, listener)
        request("start", id, listener)
      end

      #: (String, Domain::ContainerListener) -> Integer
      def stop(id, listener)
        request("stop", id, listener)
      end

      #: (String, Domain::ContainerListener) -> Integer
      def restart(id, listener)
        request("restart", id, listener)
      end

      #: (String, Domain::ContainerListener) -> Integer
      def logs(id, listener)
        request("logs", id, listener)
      end

      # The tick applied the call: answers it, or keeps it while held.
      #: (FakeContainerCall) -> void
      def arrive(call)
        if @held
          @waiting << call
        else
          call.answer
        end
        nil
      end

      # Tells the listener what the script says of the request.
      #: (String, String, Domain::ContainerListener) -> void
      def answer(verb, id, listener)
        if verb == "logs"
          answer_logs(id, listener)
          return
        end
        if verb == "list" && @failure.empty?
          i = 0
          while i < @ids.length
            listener.found(Domain::Container.new(id: @ids[i], name: @names[i], image: @images[i], state: @states[i]))
            i += 1
          end
        end
        listener.done(@failure)
        nil
      end

      # Notes a request cancelled before its tick.
      #: (String) -> void
      def note_cancelled(call)
        @cancelled << call
      end

      private

      # Refuses a bad id at once, else submits the request as a task and
      # answers its id.
      #: (String, String, Domain::ContainerListener) -> Integer
      def request(verb, id, listener)
        unless @refusal.empty?
          listener.done(@refusal)
          return 0
        end
        if verb != "list" && !Domain::Container.id?(id)
          listener.done("not a container id")
          return 0
        end
        @calls << (id.empty? ? verb : "#{verb} #{id}")
        @tasks.submit(FakeContainerCall.new(containers: self, verb: verb, id: id, listener: listener))
      end

      #: () -> FakeContainerCall # the element reader of a pinned list
      def waiting_first
        @waiting[0]
      end

      #: (Integer) -> Domain::ContainerListener
      def open_at(i)
        @open_listeners[i]
      end

      # Keeps the open requests at the indexes, which rise, forgetting the
      # others. The lists are packed in place, the listeners read through
      # open_at: a store of an element read straight from the same pinned
      # array (docs/spinel-notes.md) leaves the array boxed.
      #: (Array[Integer]) -> void
      def keep(indexes)
        at = 0
        indexes.each do |i|
          @open_ids[at] = @open_ids[i]
          @open_listeners[at] = open_at(i)
          at += 1
        end
        while @open_ids.length > at
          @open_ids.pop
          @open_listeners.pop
        end
        nil
      end

      # Each scripted line of the container's logs, then the end; a
      # streamed container's request stays open.
      #: (String, Domain::ContainerListener) -> void
      def answer_logs(id, listener)
        if @streams.include?(id)
          @open_ids << id
          @open_listeners << listener
          return
        end
        at = @log_ids.index(id)
        status = 0
        unless at.nil?
          text = @log_lines[at]
          status = @log_statuses[at]
          text.split("\n").each { |line| listener.line(line) } unless text.empty?
        end
        listener.ended(status, @failure)
        nil
      end

      # The lines of a container's logs a test or the key benchmark pushes
      # into a log page: line i of a Rails-style stream, one in five long
      # (an error with a request id and a long message that wraps over
      # several rows), the others short or medium, so a page of 10000 of them
      # is a page with long lines, and the word ERROR in the long ones only,
      # one line in five, which a search finds. The same text for the same
      # i, so a budget measured on it holds.
      module LogLines
        # The text of line i.
        #: (Integer) -> String
        def self.line(i)
          stamp = "2026-12-09T08:14:#{(i % 60).to_s.rjust(2, "0")}.#{(i % 1000).to_s.rjust(6, "0")}"
          id = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a#{(i % 100000).to_s.rjust(6, "0")}]"
          kind = i % 5
          if kind == 0
            "E, [#{stamp} #1] ERROR -- : #{id} PaymentGateway::TimeoutError (gateway did not answer within 1000ms: POST /v2/charges idempotency_key=ord-#{i}-1 attempt=3/3) #{"detail " * 20}"
          elsif kind == 1
            "I, [#{stamp} #1]  INFO -- : #{id} Completed 200 OK in #{i % 90}ms"
          else
            "I, [#{stamp} #1]  INFO -- : #{id} Started GET /api/v1/orders/#{i} for 203.0.113.42 (ActiveRecord: 3.2ms)"
          end
        end
      end
    end
  end
end
