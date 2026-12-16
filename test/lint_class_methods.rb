require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rules for the helpers the pinned Spinel no longer needs. A
# public_class_method call: a method that nothing in the program names is
# dropped with no warning, with the call or without it, so the call keeps
# nothing and is refused. Position.sure: a nullable local keeps its type
# after a nil check without widening what its members are stored into, so
# the helper that typed it as never nil is refused (docs/spinel-notes.md).
module LintClassMethodsTest
  # The problem LintTest finds in a line, "" when none. A typed helper: a
  # table value is untyped, and an untyped argument widens the library
  # method it reaches for every test (docs/spinel-notes.md).
  #: (untyped) -> String # a table value is mixed
  def self.problem(line)
    LintTest.class_method_problem(line.to_s)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_class_methods")
    refused = "public_class_method keeps nothing: Spinel drops an unnamed method with no warning, with or without it"
    sure = "Position.sure is gone: a nullable local keeps its type after a nil check and widens nothing, so read the value itself"

    # Rows are [label, a line of code, the problem or "" for none].
    t.table([
      ["a call naming methods", "public_class_method :boundary, :scalar?", refused],
      ["an indented call", "      public_class_method :reply_size, :parse", refused],
      ["a call with parentheses", "public_class_method(:parse)", refused],
      ["a class method definition", "def self.boundary(text, at)", ""],
      ["private_class_method is no such call", "private_class_method :helper", ""],
      ["a comment naming it is no code", "# public_class_method :boundary", ""],
      ["a string naming it is no code", "puts \"public_class_method :a\"", ""],
      ["a name that only starts the same", "public_class_methods = []", ""],
      ["a call of Position.sure", "sure = Position.sure(pos)", sure],
      ["a call of Domain::Position.sure", "      start = Domain::Position.sure(opener)", sure],
      ["a comment naming Position.sure is no code", "# Position.sure(pos) typed it as never nil", ""],
      ["a string naming Position.sure is no code", "puts \"Position.sure(a)\"", ""],
      ["another record's sure is no such call", "other = Region.sure(pos)", ""]
    ]) do |line|
      problem(line)
    end

    t.finish
  end
end

LintClassMethodsTest.main if __FILE__ == $0
