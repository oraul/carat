require_relative "display_width"

module Carat
  module Domain
    # What the head row of a plugin's list panel says besides its title: the
    # count, dim, two cells after the title, and the keys, hints right-aligned
    # to the last text cell. A hint is one entry of the list the plugin gave,
    # its key and its label split at the first space, with the cells the two
    # take and the one between them, measured once when the plugin sets the
    # head, so painting the head allocates nothing. The head is set only by a
    # request of the plugin (set), never per key or per frame. A buffer that
    # holds no list has the shared Buffer::NO_PANEL, which is never changed.
    # A Struct record: mutable, with a reader and a writer per member.
    class PanelHead < Struct.new(:tally, :hint_keys, :hint_labels, :hint_cells, keyword_init: true)
      # The hints a head holds at most, and the bytes of one hint and of the
      # count.
      MAX_HINTS = 8
      MAX_HINT_BYTES = 40
      MAX_COUNT_BYTES = 12

      # @rbs @tally: String
      # @rbs @hint_keys: Array[String]
      # @rbs @hint_labels: Array[String]
      # @rbs @hint_cells: Array[Integer]

      # The empty lists are stored through the writers, so their element
      # types are the pinned ones.
      #: () -> void
      def initialize
        super()
        self.tally = ""
        self.hint_keys = [""]
        self.hint_keys.clear
        self.hint_labels = [""]
        self.hint_labels.clear
        self.hint_cells = [0]
        self.hint_cells.clear
      end

      # Whether the head row is drawn: the head holds a hint.
      #: () -> bool
      def shown?
        !hint_keys.empty?
      end

      # The reason the count and hints are refused, "" when they are plain:
      # a hint is text of at most MAX_HINT_BYTES bytes with no control
      # character, there are at most MAX_HINTS of them, and the count is at
      # most MAX_COUNT_BYTES bytes of the same kind.
      #: (String, Array[String]) -> String
      def self.refusal(count, hints)
        return "Too many hints: at most #{MAX_HINTS}" if hints.length > MAX_HINTS
        return "The count is plain text of at most #{MAX_COUNT_BYTES} bytes" unless plain?(count, MAX_COUNT_BYTES)
        i = 0
        while i < hints.length
          return "A hint is plain text of at most #{MAX_HINT_BYTES} bytes" unless plain?(hints[i].to_s, MAX_HINT_BYTES)
          i += 1
        end
        ""
      end

      # Whether the text is at most the bytes long with no control byte.
      #: (String, Integer) -> bool
      def self.plain?(text, limit)
        return false if text.bytesize > limit
        i = 0
        while i < text.bytesize
          code = text.getbyte(i).to_i
          return false if code < 32 || code == 127
          i += 1
        end
        true
      end

      # Sets the count and the hints, each hint a key and its label split at
      # the first space, and keeps the cells of each; the plugin's request
      # checked them with refusal first.
      #: (String, Array[String]) -> void
      def set(count_text, hints)
        self.tally = count_text
        hint_keys.clear
        hint_labels.clear
        hint_cells.clear
        i = 0
        while i < hints.length
          hint = hints[i].to_s
          space = hint.index(" ")
          key = space.nil? ? hint : hint[0, space].to_s
          label = space.nil? ? "" : hint[space + 1, hint.length].to_s
          hint_keys << key
          hint_labels << label
          width = DisplayWidth.text_width(key, 0)
          width += 1 + DisplayWidth.text_width(label, 0) unless label.empty?
          hint_cells << width
          i += 1
        end
      end
    end
  end
end
