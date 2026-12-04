module Carat
  module Domain
    # The one reader of the decimal number in ex text, which ExRange,
    # SubstituteArgs, and RegisterCount share, so a line number, a :s
    # count, and a :d count agree on the cap and the blanks: value, the
    # number read, capped at MAX, or -1 when no digit is there, and stop,
    # the byte after its digits (from when there are none). A Data value.
    class ExCount < Data.define(:value, :stop)
      # @rbs @value: Integer
      # @rbs @stop: Integer

      # A number is read up to this, which no buffer reaches.
      MAX = 1_000_000_000

      # The number text holds at byte from.
      #: (String, Integer) -> ExCount
      def self.read(text, from)
        n = text.bytesize
        i = from
        value = 0
        while i < n && digit?(text.getbyte(i).to_i)
          value = value * 10 + text.getbyte(i).to_i - 48 if value < MAX
          i += 1
        end
        return ExCount.new(value: -1, stop: from) if i == from
        ExCount.new(value: value > MAX ? MAX : value, stop: i)
      end

      # The first byte at or after i that is not a blank.
      #: (String, Integer) -> Integer
      def self.blanks_end(text, i)
        j = i
        j += 1 while j < text.bytesize && (text.getbyte(j) == 32 || text.getbyte(j) == 9)
        j
      end

      #: (Integer) -> bool
      def self.digit?(byte)
        byte >= 48 && byte <= 57
      end
    end
  end
end
