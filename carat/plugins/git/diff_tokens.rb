require_relative "../../plugin_api"

module Carat
  module Plugins
    module Git
      # The tokenizer of the diff buffer: a line of a unified diff colored as
      # a whole by its first characters, from the state of the lines before
      # it. The first line decides the buffer: the marker row the diff
      # buffer opens with (MARK, a control character that starts it and that
      # the panel's safe text turns into a space, so no row of the panel
      # holds it, whatever a file is named) makes it a diff (HEADER), any
      # other first line, as the git panel's rows, a plain buffer (PLAIN)
      # that gets no token. In a diff a line
      # `diff --git ` starts a file's header, whose lines are comments up to
      # the first `@@` line, which is folded (dim) and starts a hunk, where an
      # added line (+) is added, a removed line (-) removed, and a
      # context line plain, so a removed `-- x` is a removal and a header's
      # `--- a/x` a comment. The state is a pure function of the line and
      # the state before it, as the host's tokenizer rules ask.
      module DiffTokens
        PLAIN = 1
        HEADER = 2
        HUNK = 3
        FILE_START = "diff --git "
        MARK = "\x01"

        # Appends the line's token, one run over the whole line, to tokens
        # and returns the state at the end of the line. groups holds
        # the group ids in the order comment, folded, added, removed.
        #: (String, Integer, Array[Integer], Array[Integer]) -> Integer
        def self.tokenize(text, state, tokens, groups)
          state = text.start_with?(MARK) ? HEADER : PLAIN if state == 0
          return PLAIN if state == PLAIN
          if text.start_with?(FILE_START)
            state = HEADER
          elsif text.start_with?("@@")
            state = HUNK
            put(text, groups[1].to_i, tokens)
            return state
          end
          if state == HEADER
            put(text, groups[0].to_i, tokens)
          elsif text.start_with?("+")
            put(text, groups[2].to_i, tokens)
          elsif text.start_with?("-")
            put(text, groups[3].to_i, tokens)
          end
          state
        end

        # The token over the whole line, when its group is a real one.
        #: (String, Integer, Array[Integer]) -> void
        def self.put(text, group, tokens)
          return if text.empty? || group < 0
          tokens << 0
          tokens << text.length
          tokens << group
          nil
        end
      end
    end
  end
end
