require_relative "ex_count"
require_relative "registers"

module Carat
  module Domain
    # The "[x] [count]" argument of a line command such as :d: the register
    # named ("" for none), the count (-1 for none), and the error that
    # refused it ("" when none). A register is a character that is not a
    # digit and that a delete may write: a letter, '"', "-", or "_";
    # blanks may follow it, then the count, then only blanks. A Data
    # value.
    class RegisterCount < Data.define(:register, :count, :error)
      # @rbs @register: String
      # @rbs @count: Integer
      # @rbs @error: String

      #: () -> bool
      def ok?
        error.empty?
      end

      #: (String) -> RegisterCount
      def self.refused(message)
        RegisterCount.new(register: "", count: -1, error: message)
      end

      #: (String) -> RegisterCount
      def self.parse(text)
        n = text.bytesize
        i = 0
        register = ""
        if n > 0 && !ExCount.digit?(text.getbyte(0).to_i)
          return trailing(text, 0) unless writable?(text.getbyte(0).to_i)
          register = text.byteslice(0, 1).to_s
          i = ExCount.blanks_end(text, 1)
        end
        read = ExCount.read(text, i)
        count = read.value
        if count >= 0
          return refused("E939: Positive count required") if count == 0
          i = ExCount.blanks_end(text, read.stop)
        end
        return trailing(text, i) if i < n
        RegisterCount.new(register: register, count: count, error: "")
      end

      # The "[count]" argument of a line command that takes no register,
      # such as :j: a leading byte that is not a digit is trailing text.
      #: (String) -> RegisterCount
      def self.parse_count(text)
        return trailing(text, 0) if text.bytesize > 0 && !ExCount.digit?(text.getbyte(0).to_i)
        parse(text)
      end

      # E488 for what is left of text from byte i.
      #: (String, Integer) -> RegisterCount
      def self.trailing(text, i)
        refused("E488: Trailing characters: #{text.byteslice(i, text.bytesize - i)}")
      end

      # Whether the ASCII byte names a register a line command may write:
      # one Registers accepts that is not read only.
      #: (Integer) -> bool
      def self.writable?(byte)
        return false if byte >= 128
        name = byte.chr
        Registers.valid_name?(name) && !Registers.read_only?(name)
      end
    end
  end
end
