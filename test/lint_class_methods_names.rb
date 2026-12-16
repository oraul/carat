require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The Position.sure rule of LintTest.class_method_problem refuses the
# removed helper, never a name that only ends in Position: the match starts
# at a character that is no part of an identifier (docs/spinel-notes.md).
module LintClassMethodsNamesTest
  # The problem LintTest finds in a line, "" when none. A typed helper: a
  # table value is untyped, and an untyped argument widens the library
  # method it reaches for every test (docs/spinel-notes.md).
  #: (untyped) -> String # a table value is mixed
  def self.problem(line)
    LintTest.class_method_problem(line.to_s)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_class_methods_names")
    sure = "Position.sure is gone: a nullable local keeps its type after a nil check and widens nothing, so read the value itself"

    # Rows are [label, a line of code, the problem or "" for none].
    t.table([
      ["a name that only ends in Position", "x = CursorPosition.sure(a)", ""],
      ["a scoped name that only ends in Position", "y = Domain::NotPosition.sure(b)", ""],
      ["a name with an underscore before Position", "z = old_Position.sure(c)", ""],
      ["a call of Position.sure after a paren", "start = f(Position.sure(a))", sure],
      ["a call of Position.sure after a space", "start = Position.sure(a)", sure],
      ["a call of Domain::Position.sure", "start = Domain::Position.sure(a)", sure],
      ["a call of Position.sure after another name", "x = CursorPosition.sure(a) + Position.sure(b)", sure],
      ["a call of Position.sure at the line start", "Position.sure(a)", sure]
    ]) do |line|
      problem(line)
    end

    t.finish
  end
end

LintClassMethodsNamesTest.main if __FILE__ == $0
