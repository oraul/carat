module Carat
  module Domain
    # One match of a pattern in a line, read from the engine's MatchData,
    # which Spinel cannot pin, so a search answers this typed value: the
    # code point where the whole match and each group starts and stops, -1
    # for a group that took no part. A Data value.
    class SearchMatch < Data.define(:starts, :stops)
      # @rbs @starts: Array[Integer]
      # @rbs @stops: Array[Integer]

      # How many groups the match holds, the whole match counted.
      #: () -> Integer
      def size
        starts.length
      end

      # The code point where group group starts, the whole match for 0.
      #: (Integer) -> Integer
      def begin(group)
        starts[group].to_i
      end

      # The code point after the last one of group group.
      #: (Integer) -> Integer
      def end(group)
        stops[group].to_i
      end

      # Whether the group exists and took part in the match.
      #: (Integer) -> bool
      def taken?(group)
        group >= 0 && group < starts.length && starts[group].to_i >= 0
      end
    end
  end
end
