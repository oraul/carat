require_relative "../../ports/async_port"
require_relative "plugin_task"

module Carat
  module UseCases
    # The tasks the plugins have submitted and not yet seen end, each held
    # by its owner's name: the one place that knows how many a plugin runs,
    # so the host can refuse more than MAX_PER_PLUGIN.
    class PluginTasks
      MAX_PER_PLUGIN = 16
      private_constant :MAX_PER_PLUGIN

      # @rbs @port: Ports::AsyncPort
      # @rbs @jobs: Array[PluginTask]

      #: (port: Ports::AsyncPort) -> void
      def initialize(port:)
        @port = port
        @jobs = []
      end

      # How many tasks the named plugin runs.
      #: (String) -> Integer
      def held(owner)
        n = 0
        i = 0
        while i < @jobs.length
          n += 1 if @jobs[i].plugin_name == owner
          i += 1
        end
        n
      end

      # Whether the plugin may submit another task.
      #: (String) -> bool
      def room?(owner)
        held(owner) < MAX_PER_PLUGIN
      end

      # Hands the job to the port and holds it until it ends; returns the
      # id the port gave it. Named hold_job, not hold: a method of a name the
      # program calls elsewhere is compiled in a test that builds no
      # PluginTask, and --strict-rbs refuses its class as the AsyncTask the
      # port takes (docs/spinel-notes.md).
      #: (PluginTask) -> Integer
      def hold_job(job)
        id = submit_job(job)
        job.task_id = id
        @jobs << job
        id
      end

      # Cancels the plugin's own task with the id on the port and forgets it;
      # returns how many it cancelled, 0 when the plugin runs none with that
      # id.
      #: (String, Integer) -> Integer
      def cancel(owner, id)
        i = 0
        while i < @jobs.length
          job = @jobs[i]
          if job.task_id == id && job.plugin_name == owner
            @port.cancel(id)
            release(job)
            return 1
          end
          i += 1
        end
        0
      end

      # Cancels every task of the plugin, as it is disabled or deactivated.
      #: (String) -> void
      def cancel_all(owner)
        mine = []
        i = 0
        while i < @jobs.length
          mine << @jobs[i] if @jobs[i].plugin_name == owner
          i += 1
        end
        i = 0
        while i < mine.length
          @port.cancel(mine[i].task_id)
          release(mine[i])
          i += 1
        end
        nil
      end

      # Forgets a task that ended.
      #: (PluginTask) -> void
      def release(job)
        kept = []
        i = 0
        while i < @jobs.length
          kept << @jobs[i] unless @jobs[i].equal?(job)
          i += 1
        end
        @jobs = kept
        nil
      end

      private

      # Hands the job to the port as the base type: the port's entry takes the
      # class of its call's argument (docs/spinel-notes.md), and another
      # caller passes another subclass.
      #: (Domain::AsyncTask) -> Integer
      def submit_job(job)
        @port.submit(job)
      end
    end
  end
end
