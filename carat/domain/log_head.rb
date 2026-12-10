module Carat
  module Domain
    # What the head row of a log tab says besides the container's name,
    # which is the buffer's title: kind, the word the status bar names the
    # buffer's type with (`logs`, "" for a buffer with no head row), state,
    # the container's state as the host's last list gave it, and follow,
    # the view's follow state: FOLLOWING while the cursor is on the last
    # row, PAUSED when a motion left it, ENDED once the job ended; fresh,
    # the source lines that arrived since the pause, and news, its text
    # (`3 new`, "" for none). ArrangeView settles the state after every key
    # (settle), the log view counts a line arriving (arrived), and both set
    # the strings only when the state or the count changes, so painting the
    # head allocates nothing. A buffer that is no log has the shared
    # Buffer::NO_HEAD, which is never changed. A Struct record: mutable,
    # with a reader and a writer per member.
    class LogHead < Struct.new(:kind, :state, :follow, :fresh, :news, keyword_init: true)
      FOLLOWING = "following"
      PAUSED = "paused"
      ENDED = "ended"
      NO_NEWS = ""

      # @rbs @kind: String
      # @rbs @state: String
      # @rbs @follow: String
      # @rbs @fresh: Integer
      # @rbs @news: String

      #: (kind: String, state: String, follow: String) -> void
      def initialize(kind:, state:, follow:)
        super()
        self.kind = kind
        self.state = state
        self.follow = follow
        self.fresh = 0
        self.news = NO_NEWS
      end

      # The follow state after a key or a change: following when the cursor
      # is on the last row, with the count of new lines reset, else paused;
      # an ended job stays ended.
      #: (bool) -> void
      def settle(on_last)
        return if follow == ENDED
        if on_last
          return if follow == FOLLOWING
          self.follow = FOLLOWING
          self.fresh = 0
          self.news = NO_NEWS
        else
          self.follow = PAUSED if follow != PAUSED
        end
      end

      # A source line arrived: counted when the view is paused.
      #: () -> void
      def arrived
        return unless follow == PAUSED
        self.fresh = fresh + 1
        self.news = "#{fresh} new"
      end

      # Whether the head row shows the count of new lines after the
      # follow state.
      #: () -> bool
      def counting?
        fresh > 0 && follow == PAUSED
      end

      # Whether the head row is drawn: the buffer is a log.
      #: () -> bool
      def shown?
        !kind.empty?
      end
    end
  end
end
