require_relative "../../plugin_api"
require_relative "../../domain/editor_state"
require_relative "../../ports/async_port"
require_relative "../../ports/process_port"
require_relative "plugin_router"
require_relative "plugin_events"
require_relative "file_requests"
require_relative "program_job"
require_relative "commit_listener"

module Carat
  module UseCases
    # The git requests of the plugin API, the ones the host builds the argv
    # of itself so no plugin can run them without the policy: the commit,
    # `git commit -m MESSAGE` with the safety words (no ext:: transport, no
    # fsmonitor), hooks off (`core.hooksPath` /dev/null), signing off
    # (`commit.gpgsign` false), and GIT_EDITOR set to true, run as a job on
    # the async port in the working directory, which must be under a trusted
    # root as every program is. The message is the plugin's only input, one
    # word after -m; one commit runs at a time. A CommitListener shows the
    # job's lines, the first of which says hooks and signing are off, and
    # its exit status. The generic program requests refuse a git commit,
    # push, or pull (FileRequests), so this is the one way a plugin commits.
    class GitRequests
      NOTE = "hooks and signing are off for this commit"
      MESSAGE_BYTES = 16_384
      private_constant :NOTE, :MESSAGE_BYTES

      # @rbs @state: Domain::EditorState
      # @rbs @router: PluginRouter
      # @rbs @events: PluginEvents
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @processes: Ports::ProcessPort
      # @rbs @programs: FileRequests
      # @rbs @commit: CommitListener?

      #: (state: Domain::EditorState, router: PluginRouter, events: PluginEvents, tasks: Ports::AsyncPort, processes: Ports::ProcessPort, programs: FileRequests) -> void
      def initialize(state:, router:, events:, tasks:, processes:, programs:)
        @state = state
        @router = router
        @events = events
        @tasks = tasks
        @processes = processes
        @programs = programs
        @commit = nil
      end

      # Starts the commit of the staged changes with the message as a job;
      # the response's number is the job's id. Refused outside a trusted
      # root, for a message with nothing but blanks, holding a NUL, or past
      # MESSAGE_BYTES, and while a commit runs.
      #: (String, String) -> PluginApi::Response
      def commit(name, message)
        why = refusal(message)
        return PluginApi::Response.failure(why) unless why.empty?
        environment = @programs.program_environment
        environment["GIT_EDITOR"] = "true"
        listener = CommitListener.new(state: @state, router: @router, events: @events, owner: name)
        job = ProgramJob.new(processes: @processes, tasks: @tasks, listener: listener, argv: commit_words(message.dup), environment: environment)
        id = @tasks.submit(job)
        listener.job_id = id
        @commit = listener
        listener.line(NOTE)
        PluginApi::Response.success("", id)
      end

      private

      # Why the commit is not started, "" when it may be.
      #: (String) -> String
      def refusal(message)
        why = @programs.trusted_refusal
        return why unless why.empty?
        return "A commit needs a message" if message.strip.empty?
        return "a message holding NUL cannot be run" if message.include?("\0")
        return "a message may hold at most #{MESSAGE_BYTES} bytes" if message.bytesize > MESSAGE_BYTES
        running = @commit
        return "A commit is already running" if !running.nil? && !running.done?
        ""
      end

      # The argv of the commit: the safety words, hooks and signing off,
      # and the message one word after -m.
      #: (String) -> Array[String]
      def commit_words(message)
        ["git", "-c", "protocol.ext.allow=never", "-c", "core.fsmonitor=false", "-c", "core.hooksPath=/dev/null", "-c", "commit.gpgsign=false", "commit", "-m", message]
      end
    end
  end
end
