require_relative "../carat/domain/last_change"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# LastChange#measure and #unmeasure are declared to answer nothing and the
# dispatcher answers the one or the other from an if: a method ending on
# the symbol it stores would make that if answer a symbol or nil, which
# Spinel widens to untyped (docs/spinel-notes.md).
module DomainLastChangeVoidTest
  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_last_change_void")

    last = Carat::Domain::LastChange.new
    t.assert_equal(true, last.unmeasure.nil?, "unmeasuring answers nothing")
    t.assert_equal(:none, last.next_visual, "unmeasuring leaves no selection to measure")

    t.finish
  end
end

DomainLastChangeVoidTest.main if __FILE__ == $0
