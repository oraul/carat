module Carat
  module Domain
    # What MarkdownText.parse remembers while it reads a file top to
    # bottom for a surface: reading, whether it is the reading surface
    # (the documentation floats keep their look, so none of the rest is
    # touched on one), and titled, whether the first level-one heading,
    # the title, was drawn. A Struct record: mutable, with a reader and a
    # writer per member.
    class ReadingState < Struct.new(:reading, :titled, keyword_init: true)
      # @rbs @reading: bool
      # @rbs @titled: bool

      #: (reading: bool) -> void
      def initialize(reading:)
        super(reading: reading, titled: false)
      end
    end
  end
end
