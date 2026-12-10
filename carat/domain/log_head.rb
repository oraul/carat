module Carat
  module Domain
    # What the head row of a log tab says besides the container's name,
    # which is the buffer's title: kind, the word the status bar names the
    # buffer's type with (`logs`, "" for a buffer with no head row), state,
    # the container's state as the host's last list gave it, and follow,
    # whether the view follows the job's tail. The host's log view sets
    # the strings when a line arrives or the state changes, so painting the
    # head allocates nothing. A buffer that is no log has the shared
    # Buffer::NO_HEAD, which is never changed. A Struct record: mutable,
    # with a reader and a writer per member.
    class LogHead < Struct.new(:kind, :state, :follow, keyword_init: true)
      # @rbs @kind: String
      # @rbs @state: String
      # @rbs @follow: String

      #: (kind: String, state: String, follow: String) -> void
      def initialize(kind:, state:, follow:)
        super()
        self.kind = kind
        self.state = state
        self.follow = follow
      end

      # Whether the head row is drawn: the buffer is a log.
      #: () -> bool
      def shown?
        !kind.empty?
      end
    end
  end
end
