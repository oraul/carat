# frozen_string_literal: true

# A probe of make rbs-probes that nothing widens and nothing contradicts: the
# guard must pass it, so a check that fails every compile fails here too.
class CleanProbe
  #: (Array[String]) -> Integer
  def count(names)
    names.size
  end
end

puts CleanProbe.new.count(["a", "b"])
