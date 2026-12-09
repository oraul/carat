module Carat
  module Plugins
    module Dockerfile
      # The state at the end of a line, packed into one integer of 44 bits
      # so the editor can compare and keep it:
      #
      #   bit 0       the line is continued by a backslash
      #   bit 1       the next line is in a here-document
      #   bit 2       the continued instruction may hold a here-document
      #               (RUN, COPY, or ADD)
      #   bit 3       the here-document's end may follow tabs (<<-)
      #   bits 4-11   the length in bytes of the word that ends it, 1 to 255
      #   bits 12-43  the FNV-1a hash of that word
      #
      # The word is held as its length and hash so that a state is a number
      # of a fixed size; a line is its end when its length and its hash are
      # the word's, so two words of one length and one hash, a chance of one
      # in four billion, end each other's here-documents.
      module LineState
        CONTINUED = 1
        BODY = 2
        CAPABLE = 4
        DASH = 8

        LENGTH_SHIFT = 4
        MAX_LENGTH = 255
        HASH_SHIFT = 12
        HASH_MASK = 0xFFFFFFFF
        BASIS = 2166136261
        PRIME = 16777619

        #: (Integer) -> Integer
        def self.continued(state)
          state & CONTINUED
        end

        #: (Integer) -> Integer
        def self.body(state)
          (state & BODY) >> 1
        end

        #: (Integer) -> Integer
        def self.capable(state)
          (state & CAPABLE) >> 2
        end

        #: (Integer) -> Integer
        def self.dash(state)
          (state & DASH) >> 3
        end

        #: (Integer) -> Integer
        def self.length(state)
          (state >> LENGTH_SHIFT) & MAX_LENGTH
        end

        #: (Integer) -> Integer
        def self.hash_of(state)
          (state >> HASH_SHIFT) & HASH_MASK
        end

        # The state of a line that ends in a backslash.
        #: (bool) -> Integer
        def self.pack_continued(capable)
          capable ? CONTINUED | CAPABLE : CONTINUED
        end

        # The state of a line that opens a here-document: the word's length
        # and hash, and whether tabs may precede its end.
        #: (bool, Integer, Integer) -> Integer
        def self.pack_body(dash, length, hash)
          (dash ? BODY | DASH : BODY) | (length << LENGTH_SHIFT) | (hash << HASH_SHIFT)
        end

        # The hash after one more byte.
        #: (Integer, Integer) -> Integer
        def self.fold(hash, byte)
          ((hash ^ byte) * PRIME) & HASH_MASK
        end
      end
    end
  end
end
