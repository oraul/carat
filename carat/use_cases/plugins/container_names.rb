require_relative "container_text"
require_relative "../../domain/display_width"

module Carat
  module UseCases
    # The name and the state of each container of the lists the host
    # delivered to a plugin, by id, so a tab of a container's logs is named
    # after the container and never after its id, and its head row reads
    # the state. A name is kept as safe text cut to CELLS display cells and
    # a state as safe text cut to STATE_CELLS; the table holds at most
    # LIMIT ids, the oldest dropped, an id the host never listed is named
    # UNKNOWN, and its state is empty.
    class ContainerNames
      CELLS = 30
      LIMIT = 256
      NAME_BYTES = 256
      STATE_CELLS = 20
      UNKNOWN = "container"
      private_constant :CELLS, :LIMIT, :NAME_BYTES, :STATE_CELLS, :UNKNOWN

      # @rbs @ids: Array[String]
      # @rbs @names: Array[String]
      # @rbs @states: Array[String]

      #: () -> void
      def initialize
        @ids = [""]
        @ids.clear
        @names = [""]
        @names.clear
        @states = [""]
        @states.clear
      end

      # Keeps the container's name, as safe text of at most CELLS cells,
      # and its state, as safe text of at most STATE_CELLS, for its id.
      #: (String, String, String) -> void
      def note(id, name, state)
        shown = Domain::DisplayWidth.cut(ContainerText.clean(name, NAME_BYTES), CELLS).strip
        shown = UNKNOWN if shown.empty?
        mood = Domain::DisplayWidth.cut(ContainerText.clean(state, NAME_BYTES), STATE_CELLS).strip
        at = @ids.index(id)
        if at.nil?
          if @ids.length >= LIMIT
            @ids.delete_at(0)
            @names.delete_at(0)
            @states.delete_at(0)
          end
          @ids << id.dup
          @names << shown
          @states << mood
        else
          @names[at] = shown
          @states[at] = mood
        end
        nil
      end

      # The state the host knows for the id, "" when it never listed it.
      #: (String) -> String
      def state_of(id)
        at = @ids.index(id)
        at.nil? ? "" : @states[at].to_s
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
