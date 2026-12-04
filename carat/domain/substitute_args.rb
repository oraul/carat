require_relative "delimited_pattern"
require_relative "ex_count"

module Carat
  module Domain
    # The argument of :s or :&, parsed as Vim reads it: whether a pattern
    # and a string were typed (fresh), the pattern ("" for the last one),
    # the replacement string as typed, the flags as typed, the count (-1
    # for none), and the error that refused it ("" when none). A fresh
    # argument starts with its delimiter, which DelimitedPattern reads
    # with the pattern, but not a character that is a flag, a count, '"',
    # or "|" (:s with those is :s with flags or a count); the
    # string ends at the next delimiter no backslash escapes, and a missing
    # delimiter ends it at the end. A Data value.
    class SubstituteArgs < Data.define(:fresh, :pattern, :replacement, :flags, :count, :error)
      # @rbs @fresh: bool
      # @rbs @pattern: String
      # @rbs @replacement: String
      # @rbs @flags: String
      # @rbs @count: Integer
      # @rbs @error: String

      # The flags Vim reads after the string, "&" only first.
      FLAG_CHARS = "cegriIpn#l"
      # The characters after :s that are flags or a count, not a delimiter.
      NOT_DELIMITERS = "0123456789cegriIp|\""

      #: () -> bool
      def ok?
        error.empty?
      end

      #: (String) -> SubstituteArgs
      def self.refused(message)
        SubstituteArgs.new(fresh: false, pattern: "", replacement: "", flags: "", count: -1, error: message)
      end

      # Parses text, the argument after the name, read from its first
      # byte that is not a blank; a pattern is read only when
      # allow_pattern is true (:s, not :&).
      #: (String, bool) -> SubstituteArgs
      def self.parse(text, allow_pattern)
        start = ExCount.blanks_end(text, 0)
        body = start == 0 ? text : text.byteslice(start, text.bytesize - start).to_s
        size = body.bytesize
        first = size > 0 ? body.getbyte(0).to_i : 0
        return tail(false, "", "", body) unless allow_pattern && size > 0 && !listed?(NOT_DELIMITERS, first)
        delimited = DelimitedPattern.parse(body, ":s")
        return refused(delimited.error) unless delimited.ok?
        after = delimited.rest
        cut = string_end(after, first)
        replacement = after.byteslice(0, cut).to_s
        flags = cut < after.bytesize ? after.byteslice(cut + 1, after.bytesize - cut - 1).to_s : ""
        tail(true, delimited.pattern, replacement, flags)
      end

      # The byte where the string ends: the first delimiter no backslash
      # escapes, or the end.
      #: (String, Integer) -> Integer
      def self.string_end(text, delimiter)
        n = text.bytesize
        i = 0
        while i < n
          byte = text.getbyte(i).to_i
          return i if byte == delimiter
          i += byte == 92 && i + 1 < n ? 2 : 1
        end
        n
      end

      # The flags and the count of text, then nothing but blanks or a
      # comment.
      #: (bool, String, String, String) -> SubstituteArgs
      def self.tail(fresh, pattern, replacement, text)
        n = text.bytesize
        i = 0
        i += 1 if n > 0 && text.getbyte(0) == 38
        i += 1 while i < n && listed?(FLAG_CHARS, text.getbyte(i).to_i)
        flags = text.byteslice(0, i).to_s
        i = ExCount.blanks_end(text, i)
        read = ExCount.read(text, i)
        count = read.value
        i = ExCount.blanks_end(text, read.stop)
        if i < n && text.getbyte(i) != 34
          return refused("E488: Trailing characters: #{text.byteslice(i, n - i)}")
        end
        SubstituteArgs.new(fresh: fresh, pattern: pattern, replacement: replacement, flags: flags, count: count, error: "")
      end

      # Whether an ASCII byte is one of the characters of list.
      #: (String, Integer) -> bool
      def self.listed?(list, byte)
        byte < 128 && list.include?(byte.chr)
      end
    end
  end
end
