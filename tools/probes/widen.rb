# frozen_string_literal: true

# A probe of make rbs-probes: the parameter of pick is handed an Integer by
# one call and a String by the other, so Spinel widens it, and the return that
# hands it back, to untyped. The guard must fail the compile; this file is
# never part of the program.
class WidenProbe
  def pick(value)
    value
  end
end

probe = WidenProbe.new
puts probe.pick(1)
puts probe.pick("one")
