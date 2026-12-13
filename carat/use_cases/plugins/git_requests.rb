require_relative "../../plugin_api"
require_relative "../../domain/async_task"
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
    # The push and the pull are the other host request, transport: its one
    # input is the word push or pull, from which the host builds `git push`
    # or `git pull --ff-only --no-edit` itself, so no remote, URL, or
    # refspec of a plugin reaches the argv, and runs it as a job the same
    # way, one at a time, under a trusted root. mark_changed is what a pull
    # that moved HEAD asks for the files it changed: each open buffer of
    # one becomes modified, as the buffer of a deleted file does.
    class GitRequests
      NOTE = "hooks and signing are off for this commit"
      WORDS = ["push", "pull"]
      WORD_ONLY = "A transport takes the word push or pull"
      TRANSPORT_RUNNING = "A push or pull is already running"
      PROTOCOLS = "https:ssh"
      # The variables that name a program git runs for a connection: not in
      # the push's or the pull's environment, so the editor's own never
      # reaches them (a leading minus removes a variable, ProcessPort).
      UNSET = ["-GIT_SSH_COMMAND", "-GIT_SSH", "-GIT_ASKPASS", "-SSH_ASKPASS"]
      MESSAGE_BYTES = 16_384
      private_constant :NOTE, :MESSAGE_BYTES, :WORDS, :WORD_ONLY, :TRANSPORT_RUNNING, :PROTOCOLS, :UNSET

      # @rbs @state: Domain::EditorState
      # @rbs @router: PluginRouter
      # @rbs @events: PluginEvents
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @processes: Ports::ProcessPort
      # @rbs @programs: FileRequests
      # @rbs @commit: CommitListener?
      # @rbs @transport: CommitListener?

      #: (state: Domain::EditorState, router: PluginRouter, events: PluginEvents, tasks: Ports::AsyncPort, processes: Ports::ProcessPort, programs: FileRequests) -> void
      def initialize(state:, router:, events:, tasks:, processes:, programs:)
        @state = state
        @router = router
        @events = events
        @tasks = tasks
        @processes = processes
        @programs = programs
        @commit = nil
        @transport = nil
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
        listener = CommitListener.new(state: @state, router: @router, events: @events, owner: name, label: "git commit", refresh: false)
        job = ProgramJob.new(processes: @processes, tasks: @tasks, listener: listener, argv: commit_words(message.dup), environment: environment)
        id = submit_job(job)
        listener.job_id = id
        @commit = listener
        listener.line(NOTE)
        PluginApi::Response.success("", id)
      end

      # Starts the push or the pull as a job; the response's number is the
      # job's id. The word is the only input: anything else (a remote, a
      # URL, a refspec, an option, another spelling) is refused, as is a
      # request outside a trusted root and one while a push or a pull runs.
      #: (String, String) -> PluginApi::Response
      def transport(name, word)
        return PluginApi::Response.failure(WORD_ONLY) unless WORDS.include?(word)
        why = @programs.trusted_refusal
        return PluginApi::Response.failure(why) unless why.empty?
        running = @transport
        return PluginApi::Response.failure(TRANSPORT_RUNNING) if !running.nil? && !running.done?
        listener = CommitListener.new(state: @state, router: @router, events: @events, owner: name, label: "git #{word}", refresh: true)
        job = ProgramJob.new(processes: @processes, tasks: @tasks, listener: listener, argv: transport_words(word), environment: transport_environment)
        id = submit_job(job)
        listener.job_id = id
        @transport = listener
        PluginApi::Response.success("", id)
      end

      # Marks the listed buffers of the paths as changed on disk: each
      # becomes modified, keeping its text, so a write or a quit asks first.
      # A path is absolute or taken from the working directory; the number
      # of the response is how many buffers were marked.
      #: (Array[String]) -> PluginApi::Response
      def mark_changed(paths)
        here = @programs.files.cwd
        wanted = [""]
        wanted.clear
        paths.each { |path| wanted << PluginApi::Paths.absolute(here, path) }
        list = @events.buffers
        marked = 0
        i = 0
        while i < list.count
          buffer = list.buffer_at(i)
          path = buffer.path
          if !path.nil? && !buffer.scratch? && wanted.include?(PluginApi::Paths.absolute(here, path))
            buffer.mark_unsaved
            marked += 1
          end
          i += 1
        end
        PluginApi::Response.success("", marked)
      end

      # Cancels the push or the pull the plugin started, the job with the
      # id: its child is ended and the job tells nothing more, and another
      # may start. Failed with "No task N" for an id that is not the
      # running job of this plugin.
      #: (String, Integer) -> PluginApi::Response
      def cancel(name, id)
        running = @transport
        return PluginApi::Response.failure("No task #{id}") if running.nil? || running.done? || running.job_id != id || !running.owned_by?(name)
        @tasks.cancel(id)
        running.stop
        PluginApi::Response.success("", 0)
      end

      # Whether the id is the push or the pull of the plugin that runs now.
      #: (String, Integer) -> bool
      def transport?(name, id)
        running = @transport
        !running.nil? && !running.done? && running.job_id == id && running.owned_by?(name)
      end

      private

      # Hands the job to the port as the base type: the port's entry takes the
      # class of its call's argument (docs/spinel-notes.md), and another
      # caller passes another subclass.
      #: (Domain::AsyncTask) -> Integer
      def submit_job(job)
        @tasks.submit(job)
      end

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

      # The argv of the push or the pull: the safety words, the settings
      # that outrank the repository's own configuration (no hook, ssh
      # without a prompt, no credential helper or askpass program, no
      # signing, no gpg program), and the command the word names, the pull
      # only a fast-forward and with no editor.
      #: (String) -> Array[String]
      def transport_words(word)
        words = ["git", "-c", "protocol.ext.allow=never", "-c", "core.fsmonitor=false"]
        ["core.hooksPath=/dev/null", "core.sshCommand=ssh -o BatchMode=yes", "credential.helper=", "core.askPass=", "push.gpgSign=false", "merge.verifySignatures=false", "gpg.program=", "gpg.ssh.program="].each do |setting|
          words << "-c"
          words << setting
        end
        words << word
        words << "--ff-only" << "--no-edit" if word == "pull"
        words
      end

      # The environment of the push and the pull, the only programs that may
      # reach a remote: the transports https and ssh allowed (file, git, and
      # ext stay refused), no terminal prompt, and the variables of the
      # editor's own environment that name a program for the connection
      # removed. The plugin gives none of it.
      #: () -> Hash[String, String]
      def transport_environment
        environment = @programs.program_environment
        environment["GIT_ALLOW_PROTOCOL"] = PROTOCOLS
        environment["GIT_TERMINAL_PROMPT"] = "0"
        UNSET.each { |name| environment[name] = "" }
        environment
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
