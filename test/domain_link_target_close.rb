require_relative "../carat/domain/link_target"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# LinkTarget.close (markdown-reading, requirement "The reading view keeps
# the target of each link and its place"): the byte index of the parenthesis
# that ends a target, -1 for none, from any offset, also one inside a
# character, from which the search of a target that never balances starts
# at the next boundary (byteindex raises IndexError on a continuation byte).
module DomainLinkTargetCloseTest
  D = Carat::Domain

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_link_target_close")

    # Rows are [label, [text, from], expected]: the index, -1 for none.
    t.cases([
      ["a plain target ends at its parenthesis", ["a)", 0], 1],
      ["a balanced pair is passed", ["(b))", 0], 3],
      ["a target that never balances ends at the first parenthesis", ["(b)", 0], 2],
      ["an offset inside a character starts at the next boundary", ["é(b)", 1], 4],
      ["an offset inside a character finds no parenthesis", ["é(b", 1], -1],
      ["an offset inside a character before a plain end", ["éb)", 1], 3]
    ]) do |input|
      D::LinkTarget.close(input[0].to_s, input[1].to_i)
    end

    t.finish
  end
end

DomainLinkTargetCloseTest.main if __FILE__ == $0
