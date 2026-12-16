require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The Position.sure rule of LintTest.class_method_problem refuses a call of
# the removed helper however it is written: with parentheses, with a space
# before them, with the argument after a space, or with no argument; a name
# that only starts with sure, as Position.surely, is no such call.
module LintClassMethodsCallsTest
  # The problem LintTest finds in a line, "" when none. A typed helper: the
  # block converts the table value before the call, so no untyped argument
  # widens the library method it reaches (docs/spinel-notes.md).
  #: (String) -> String
  def self.problem(line)
    LintTest.class_method_problem(line)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_class_methods_calls")
    sure = "Position.sure is gone: a nullable local keeps its type after a nil check and widens nothing, so read the value itself"

    # Rows are [label, a line of code, the problem or "" for none].
    t.table([
      ["a call with parentheses", "x = Position.sure(a)", sure],
      ["a call with an argument after a space", "x = Position.sure pos", sure],
      ["a call with a space before the parentheses", "x = Position.sure (pos)", sure],
      ["a call of Domain::Position.sure with an argument after a space", "x = Domain::Position.sure pos", sure],
      ["a call with no argument", "x = Position.sure", sure],
      ["a call with a block", "x = Position.sure { 1 }", sure],
      ["a method that only starts with sure", "x = Position.surely(a)", ""],
      ["a method with an underscore after sure", "x = Position.sure_of pos", ""],
      ["a name that only ends in Position, no parentheses", "x = CursorPosition.sure pos", ""],
      ["a comment naming the call is no code", "# x = Position.sure pos", ""]
    ]) do |line|
      problem(line.to_s)
    end

    t.finish
  end
end

LintClassMethodsCallsTest.main if __FILE__ == $0
