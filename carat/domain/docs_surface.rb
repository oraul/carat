module Carat
  module Domain
    # Where documentation markdown is drawn and the layout that surface
    # needs: page, whether it is a file's reading view (true) or a
    # documentation float (false); band, whether a fenced block is drawn as
    # a band (the reading view of a terminal that shows colour) or kept
    # indented; measure, the cells prose wraps at;
    # margin, the cells a reading row starts in; figure, the cells a
    # table, a code block, or a drawing may grow to. A Data value. The
    # float surface keeps the documentation floats as they are: its
    # measure and figure are the float's width and it has no margin. The
    # reading surface is a centred page: in a window of W cells prose
    # wraps at min(READING_MEASURE, W - 4) cells, at least 1, from a
    # margin of max(2, (W - READING_MEASURE) / 2) cells, and a figure may
    # grow to W - 4 cells, at least 1.
    class DocsSurface < Data.define(:page, :band, :measure, :margin, :figure)
      # @rbs @page: bool
      # @rbs @band: bool
      # @rbs @measure: Integer
      # @rbs @margin: Integer
      # @rbs @figure: Integer

      READING_MEASURE = 72
      MIN_MARGIN = 2
      EDGE = 4

      # The surface of a documentation float width cells wide.
      #: (Integer) -> DocsSurface
      def self.float(width)
        DocsSurface.new(page: false, band: false, measure: width, margin: 0, figure: width)
      end

      # The surface of a reading view in a window width cells wide, its
      # fenced blocks drawn as bands when band is set.
      #: (Integer, bool) -> DocsSurface
      def self.reading(width, band)
        room = width - EDGE
        room = 1 if room < 1
        measure = room > READING_MEASURE ? READING_MEASURE : room
        margin = (width - READING_MEASURE) / 2
        margin = MIN_MARGIN if margin < MIN_MARGIN
        DocsSurface.new(page: true, band: band, measure: measure, margin: margin, figure: room)
      end

      # The cells a figure of width cells starts in: the margin when it
      # fits the measure, else centred in the window, never left of the
      # window's edge (a code band, the measure and 2 cells at each side,
      # starts there in a window under 76 cells).
      #: (Integer) -> Integer
      def figure_start(width)
        return margin if width <= measure
        start = (figure + EDGE - width) / 2
        start < 0 ? 0 : start
      end

      # Whether this is the reading view's surface.
      #: () -> bool
      def reading?
        page
      end
    end
  end
end
