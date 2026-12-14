# frozen_string_literal: true

# A probe of make rbs-probes: count takes an Array[String] and the call hands
# it the value of a hash built empty, which Spinel types untyped, so
# --strict-rbs refuses the compile for a call that drops its signature. The
# guard must fail it; this file is never part of the program.
class ContradictProbe
  #: (Array[String]) -> Integer
  def count(names)
    names.size
  end
end

table = {}
table["a"] = ["x"]
puts ContradictProbe.new.count(table.fetch("a"))
