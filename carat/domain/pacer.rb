module Carat
  module Domain
    # What a long piece of work calls once per unit of work (a source line
    # read, a row wrapped, a row tokenized), so its caller can stop it at
    # the unit's end for a while: lap does nothing here, and a task of the
    # async port subclasses it to park at the port's pass every so many
    # laps. NONE is the one pacer that never stops.
    class Pacer
      # One unit of work is done.
      #: () -> void
      def lap
      end

      NONE = Pacer.new
    end
  end
end
