module Carat
  module Domain
    # What a pattern address of an ex range found: the 1-based line of the
    # first match, and the error that refused it ("" when none). A Data
    # value.
    class RangeHit < Data.define(:line, :error)
      # @rbs @line: Integer
      # @rbs @error: String

      #: () -> bool
      def ok?
        error.empty?
      end

      #: (String) -> RangeHit
      def self.refused(message)
        RangeHit.new(line: 0, error: message)
      end
    end
  end
end
