require_relative "container_text"
require_relative "../../domain/display_width"

module Carat
  module UseCases
    # The name of each container of the lists the host delivered to a
    # plugin, by id, so a tab of a container's logs is named after the
    # container and never after its id. A name is kept as safe text cut to
    # CELLS display cells; the table holds at most LIMIT ids, the oldest
    # dropped, and an id the host never listed is named UNKNOWN.
    class ContainerNames
      CELLS = 30
      LIMIT = 256
      NAME_BYTES = 256
      UNKNOWN = "container"
      private_constant :CELLS, :LIMIT, :NAME_BYTES, :UNKNOWN

      # @rbs @ids: Array[String]
      # @rbs @names: Array[String]

      #: () -> void
      def initialize
        @ids = [""]
        @ids.clear
        @names = [""]
        @names.clear
      end

      # Keeps the container's name, as safe text of at most CELLS cells,
      # for its id.
      #: (String, String) -> void
      def note(id, name)
        shown = Domain::DisplayWidth.cut(ContainerText.clean(name, NAME_BYTES), CELLS).strip
        shown = UNKNOWN if shown.empty?
        at = @ids.index(id)
        if at.nil?
          if @ids.length >= LIMIT
            @ids.delete_at(0)
            @names.delete_at(0)
          end
          @ids << id.dup
          @names << shown
        else
          @names[at] = shown
        end
        nil
      end

      # The name the host knows for the id, UNKNOWN when it never listed it.
      #: (String) -> String
      def name_of(id)
        at = @ids.index(id)
        at.nil? ? UNKNOWN : @names[at].to_s
      end
    end
  end
end
