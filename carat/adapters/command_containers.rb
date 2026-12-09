require_relative "../domain/async_task"
require_relative "../domain/container"
require_relative "../domain/container_listener"
require_relative "../ports/async_port"
require_relative "../ports/config_port"
require_relative "../ports/container_port"
require_relative "../ports/process_port"
require_relative "../use_cases/plugins/program_job"
require_relative "container_listing"
require_relative "container_outcome"

module Carat
  module Adapters
    # The one adapter of the container port: any tool with the Docker
    # command line, the program of the user's container.command setting
    # with its leading words, else the first of docker and podman the
    # process port finds on an absolute PATH entry. It alone builds the
    # argument lists, never through a shell: `ps --all --no-trunc --format`
    # with a template of the ID, Names, Image, and State separated by tabs,
    # and `start`, `stop`, `restart`, and `logs --follow` with `--` before
    # the id, an id that is not 12 to 64 hexadecimal digits refused before
    # any list is built. A request is a task of the async port: a list a
    # ContainerListing, an action or a logs request a ProgramJob, so the
    # editor thread never waits on the tool. With no tool to run it answers
    # a message and starts nothing. The setting is read once, on the first
    # request.
    class CommandContainers < Ports::ContainerPort
      TOOLS = ["docker", "podman"]
      LIST_FORMAT = "{{.ID}}\t{{.Names}}\t{{.Image}}\t{{.State}}"
      NO_TOOL = "no container tool was found"
      NOT_ID = "not a container id"
      private_constant :TOOLS, :LIST_FORMAT, :NO_TOOL, :NOT_ID

      # @rbs @processes: Ports::ProcessPort
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @config: Ports::ConfigPort
      # @rbs @words: Array[String]
      # @rbs @read: bool

      #: (processes: Ports::ProcessPort, tasks: Ports::AsyncPort, config: Ports::ConfigPort) -> void
      def initialize(processes:, tasks:, config:)
        @processes = processes
        @tasks = tasks
        @config = config
        @words = [""]
        @words.clear
        @read = false
      end

      # @rbs listener: Domain::ContainerListener
      def list(listener)
        argv = tool_words(listener)
        return 0 if argv.empty?
        argv << "ps"
        argv << "--all"
        argv << "--no-trunc"
        argv << "--format"
        argv << LIST_FORMAT
        submit(ContainerListing.new(processes: @processes, tasks: @tasks, listener: listener, argv: argv))
      end

      # @rbs id: String
      # @rbs listener: Domain::ContainerListener
      def start(id, listener)
        act("start", id, listener)
      end

      # @rbs id: String
      # @rbs listener: Domain::ContainerListener
      def stop(id, listener)
        act("stop", id, listener)
      end

      # @rbs id: String
      # @rbs listener: Domain::ContainerListener
      def restart(id, listener)
        act("restart", id, listener)
      end

      # @rbs id: String
      # @rbs listener: Domain::ContainerListener
      def logs(id, listener)
        return refuse(listener, NOT_ID) unless Domain::Container.id?(id)
        argv = tool_words(listener)
        return 0 if argv.empty?
        argv << "logs"
        argv << "--follow"
        argv << "--"
        argv << id
        submit(UseCases::ProgramJob.new(processes: @processes, tasks: @tasks, listener: listener, argv: argv, environment: {}))
      end

      private

      # A start, stop, or restart of the container as a job whose end the
      # listener hears as done.
      #: (String, String, Domain::ContainerListener) -> Integer
      def act(verb, id, listener)
        return refuse(listener, NOT_ID) unless Domain::Container.id?(id)
        argv = tool_words(listener)
        return 0 if argv.empty?
        tool = argv[0].to_s
        argv << verb
        argv << "--"
        argv << id
        outcome = ContainerOutcome.new(listener: listener, tool: tool)
        submit(UseCases::ProgramJob.new(processes: @processes, tasks: @tasks, listener: outcome, argv: argv, environment: {}))
      end

      # The words of the tool to run, a new array to add the verb to: the
      # user's setting when it names an installed program, else docker, else
      # podman. Empty when there is none, the listener having heard done
      # with why.
      #: (Domain::ContainerListener) -> Array[String]
      def tool_words(listener)
        read_setting
        words = [""]
        words.clear
        if @words.empty?
          TOOLS.each do |name|
            if words.empty? && @processes.installed?(name)
              words << name
            end
          end
          listener.done(NO_TOOL) if words.empty?
          return words
        end
        unless @processes.installed?(@words[0].to_s)
          listener.done("the container command #{@words[0]} was not found")
          return words
        end
        @words.each { |word| words << word }
        words
      end

      # Reads container.command from the configuration, once.
      #: () -> void
      def read_setting
        return if @read
        @read = true
        @words = @config.load.container_command
      end

      # Tells the listener why nothing ran and answers 0, no task.
      #: (Domain::ContainerListener, String) -> Integer
      def refuse(listener, why)
        listener.done(why)
        0
      end

      # Hands the task to the async port as its base type.
      #: (Domain::AsyncTask) -> Integer
      def submit(task)
        @tasks.submit(task)
      end
    end
  end
end
