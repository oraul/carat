module Carat
  module Plugins
    module Dockerfile
      # The instructions of a Dockerfile, found in any case by comparing
      # the bytes of the word in place, so no string is made for it. A word
      # is an instruction only when it is the whole run of bytes between
      # blanks, so FROMAGE is not FROM.
      module Keywords
        NONE = 0
        PLAIN = 1
        ONBUILD = 2
        FROM = 3
        HEREDOC = 4

        WORDS = [
          "FROM", "RUN", "CMD", "LABEL", "MAINTAINER", "EXPOSE", "ENV", "ADD", "COPY", "ENTRYPOINT",
          "VOLUME", "USER", "WORKDIR", "ARG", "ONBUILD", "STOPSIGNAL", "HEALTHCHECK", "SHELL"
        ]

        # The kind of each word of WORDS; RUN, ADD, and COPY may hold a
        # here-document.
        KINDS = [
          FROM, HEREDOC, PLAIN, PLAIN, PLAIN, PLAIN, PLAIN, HEREDOC, HEREDOC, PLAIN,
          PLAIN, PLAIN, PLAIN, PLAIN, ONBUILD, PLAIN, PLAIN, PLAIN
        ]

        # The kind of the instruction the bytes [from, to) of text spell, in
        # any case, NONE for another word.
        #: (String, Integer, Integer) -> Integer
        def self.kind(text, from, to)
          size = to - from
          i = 0
          while i < WORDS.length
            return KINDS[i] if WORDS[i].bytesize == size && same?(text, from, WORDS[i])
            i += 1
          end
          NONE
        end

        # Whether the bytes of text from from are the uppercase word, in
        # any case: a letter's case is the 0x20 bit, which no other byte
        # of the word's range shares.
        #: (String, Integer, String) -> bool
        def self.same?(text, from, word)
          i = 0
          while i < word.bytesize
            return false unless (text.getbyte(from + i).to_i & 0xDF) == word.getbyte(i).to_i
            i += 1
          end
          true
        end
      end
    end
  end
end
