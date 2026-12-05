module Carat
  module Domain
    # Where documentation markdown is drawn and the layout that surface
    # needs: page, whether it is a file's reading view (true) or a
    # documentation float (false); measure, the cells prose wraps at;
    # margin, the cells a reading row starts in; figure, the cells a
    # table, a code block, or a drawing may grow to. A Data value. The
    # float surface keeps the documentation floats as they are: its
    # measure and figure are the float's width and it has no margin. The
    # reading surface is the window's width capped at READING_MEASURE
    # cells, at least 1.
    class DocsSurface < Data.define(:page, :measure, :margin, :figure)
      # @rbs @page: bool
      # @rbs @measure: Integer
      # @rbs @margin: Integer
      # @rbs @figure: Integer

      READING_MEASURE = 80

      # The surface of a documentation float width cells wide.
      #: (Integer) -> DocsSurface
      def self.float(width)
        DocsSurface.new(page: false, measure: width, margin: 0, figure: width)
      end

      # The surface of a reading view in a window width cells wide.
      #: (Integer) -> DocsSurface
      def self.reading(width)
        cells = width > READING_MEASURE ? READING_MEASURE : width
        cells = 1 if cells < 1
        DocsSurface.new(page: true, measure: cells, margin: 0, figure: cells)
      end

      # Whether this is the reading view's surface.
      #: () -> bool
      def reading?
        page
      end
    end
  end
end
