require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rule for public_class_method: at the pinned Spinel a method that
# nothing in the program names is dropped with no warning, with the call or
# without it, so the call keeps nothing and is refused (docs/spinel-notes.md).
# And for Position.sure: at the pinned Spinel the nullable value read after
# a nil check is no longer widened at the sites that needed it, so the
# helper and its calls are refused (docs/spinel-notes.md, Signatures).
module LintClassMethodsTest
  # The problem LintTest finds in a line, "" when none. A typed helper: a
  # table value is untyped, and an untyped argument widens the library
  # method it reaches for every test (docs/spinel-notes.md).
  def self.problem(line)
    LintTest.class_method_problem(line.to_s)
  end

  def self.main
    t = Carat::Testing.new("lint_class_methods")
    refused = "public_class_method keeps nothing: Spinel drops an unnamed method with no warning, with or without it"
    sure = "Position.sure is gone: read the nullable value after its nil check, as Spinel no longer widens it"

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
      ["an indented call of Position.sure", "        stop = Position.sure(found)", sure],
      ["the definition of sure", "def self.sure(pos)", sure],
      ["a comment naming Position.sure is no code", "# Position.sure(pos) said never nil", ""],
      ["a string naming Position.sure is no code", "puts \"Position.sure(a)\"", ""],
      ["a name that only starts the same as sure", "Position.surely(pos)", ""],
      ["another receiver's sure is no Position.sure", "Other.sure(pos)", ""]
    ]) do |line|
      problem(line)
    end

    t.finish
  end
end

LintClassMethodsTest.main if __FILE__ == $0
