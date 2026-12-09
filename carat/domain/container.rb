module Carat
  module Domain
    # One container as a container tool listed it: its id, name, image, and
    # state, strings kept as the tool answered them, an escape, U+202E, or
    # bytes that are not UTF-8 included, and cleaned only where they are
    # shown. A Data value, and the one rule every operation applies to an id
    # before it builds an argument list: 12 to 64 hexadecimal digits.
    class Container < Data.define(:id, :name, :image, :state)
      # @rbs @id: String
      # @rbs @name: String
      # @rbs @image: String
      # @rbs @state: String

      ID_MIN = 12
      ID_MAX = 64

      # Whether the text is a container id: 12 to 64 hexadecimal digits and
      # nothing else, so no option, path, or line break passes for one.
      #: (String) -> bool
      def self.id?(text)
        size = text.bytesize
        return false if size < ID_MIN || size > ID_MAX
        i = 0
        while i < size
          b = text.getbyte(i).to_i
          digit = (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
          return false unless digit
          i += 1
        end
        true
      end
    end
  end
end
