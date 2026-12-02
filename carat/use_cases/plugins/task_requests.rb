require_relative "../../plugin_api"
require_relative "../../ports/async_port"
require_relative "plugin_router"
require_relative "plugin_events"
require_relative "plugin_task"
require_relative "plugin_tasks"
require_relative "program_read"
require_relative "file_requests"

module Carat
  module UseCases
    # The task requests of the plugin API: submitting a task (a sleep, or a
    # program, checked as run_program checks it and run through ProgramRead), cancelling it, which the
    # async port runs apart from the keys, and delivering its result to the
    # plugin on the editor thread, at the tick that applies it, through the
    # router, with the events the plugin caused flushed after. The
    # plugin link has checked that the plugin is enabled. A task of a plugin
    # that is disabled by the time its result arrives delivers nothing.
    class TaskRequests
      SLEEP_MAX = 60_000
      NO_SLEEP = "sleep takes milliseconds, 1 to 60000"
      private_constant :SLEEP_MAX, :NO_SLEEP

      # @rbs @router: PluginRouter
      # @rbs @running: PluginTasks
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @events: PluginEvents
      # @rbs @programs: FileRequests
      # @rbs @processes: Ports::ProcessPort

      #: (router: PluginRouter, running: PluginTasks, tasks: Ports::AsyncPort, events: PluginEvents, programs: FileRequests, processes: Ports::ProcessPort) -> void
      def initialize(router:, running:, tasks:, events:, programs:, processes:)
        @router = router
        @running = running
        @tasks = tasks
        @events = events
        @programs = programs
        @processes = processes
      end

      # Submits a task of the kind for the plugin; the response's number is
      # its id.
      #: (String, String, Array[String]) -> PluginApi::Response
      def submit_task(name, kind, args)
        return submit_program(name, args) if kind == "program"
        return PluginApi::Response.failure("No task kind #{kind}") unless kind == "sleep"
        return PluginApi::Response.failure(NO_SLEEP) unless args.length == 1 && milliseconds?(args[0])
        return PluginApi::Response.failure("Too many tasks") unless @running.room?(name)
        none = [""]
        none.clear
        PluginApi::Response.success("", @running.hold(job_for(name, kind, args[0].to_i, none)))
      end

      # Cancels the plugin's own running task, which delivers nothing.
      #: (String, Integer) -> PluginApi::Response
      def cancel_task(name, id)
        return PluginApi::Response.failure("No task #{id}") if @running.cancel(name, id) == 0
        PluginApi::Response.success("", id)
      end

      # The port applied the task's result: delivers it to its owner.
      #: (PluginTask, String) -> void
      def deliver(job, text)
        @running.release(job)
        @router.task_result(job.plugin_name, job.task_id, text, job.failure)
        @events.flush
      end

      private

      # Submits the program of the words, once run_program's checks hold:
      # a trusted root and words that name a program on the PATH.
      #: (String, Array[String]) -> PluginApi::Response
      def submit_program(name, args)
        why = @programs.program_refusal_for(args)
        return PluginApi::Response.failure(why) unless why.empty?
        return PluginApi::Response.failure("Too many tasks") unless @running.room?(name)
        words = args.map { |word| word.dup }
        PluginApi::Response.success("", @running.hold(job_for(name, "program", 0, words)))
      end

      # The task of the kind for the plugin; the words only a program has.
      #: (String, String, Integer, Array[String]) -> PluginTask
      def job_for(name, kind, milliseconds, words)
        read = ProgramRead.new(processes: @processes, tasks: @tasks)
        PluginTask.new(owner: name, label: kind, kind: kind, milliseconds: milliseconds, argv: words, environment: @programs.program_environment, tasks: @tasks, read: read, requests: self)
      end

      # Whether the text is a number of milliseconds, 1 to SLEEP_MAX, in
      # digits alone.
      #: (String) -> bool
      def milliseconds?(text)
        return false if text.empty? || text.length > 5
        i = 0
        while i < text.length
          c = text[i]
          return false if c < "0" || c > "9"
          i += 1
        end
        n = text.to_i
        n >= 1 && n <= SLEEP_MAX
      end
    end
  end
end
