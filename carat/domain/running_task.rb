module Carat
  module Domain
    # One task the async port runs, as a list of the running tasks shows it:
    # the id submit answered, the owner (the editor, or a plugin's name), the
    # one-line label, and the time the port stamped at submit, in the
    # clock's seconds. A Data value.
    class RunningTask < Data.define(:id, :owner, :task_label, :submitted_at)
      # @rbs @id: Integer
      # @rbs @owner: String
      # @rbs @task_label: String
      # @rbs @submitted_at: Float

      # The seconds since the task was submitted, at the time now.
      #: (Float) -> Float
      def age(now)
        now - submitted_at
      end
    end
  end
end
