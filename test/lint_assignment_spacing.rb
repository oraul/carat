require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rule for the space after an assignment's "=": a line that writes
# `rest =action` reads as a typo of a unary "=", so the style of the files
# (`rest = action`) is kept by the lint.
module LintAssignmentSpacingTest
  # The problem LintTest finds in a line, "" when none. A typed helper: a
  # table value is untyped, and an untyped argument widens the library
  # method it reaches for every test (docs/spinel-notes.md).
  def self.problem(line)
    LintTest.spacing_problem(line.to_s)
  end

  def self.main
    t = Carat::Testing.new("lint_assignment_spacing")
    missing = "an assignment needs a space after the =: write `a = b`"

    # Rows are [label, a line of code, the problem or "" for none].
    t.table([
      ["a space on both sides", "rest = action.start_with?(prefix)", ""],
      ["no space after the =", "rest =action.start_with?(prefix) ? 1 : 2", missing],
      ["an indented line with no space after", "          rest =action.length", missing],
      ["a local named by one letter", "i =0", missing],
      ["a default argument with no space", "def self.walk(dir, limit =10)", missing],
      ["an equality test", "x ==y", ""],
      ["a match", "text =~/a/", ""],
      ["a hash rocket", "key =>value", ""],
      ["a comparison", "a <=b", ""],
      ["an inequality", "a !=b", ""],
      ["a compound assignment", "n +=1", ""],
      ["a line that ends with the =", "text =", ""],
      ["a comment names it", "# rest =action", ""],
      ["a string names it", "puts \"rest =action\"", ""],
      ["the begin of a block comment", "=begin", ""]
    ]) do |line|
      problem(line)
    end

    t.finish
  end
end

LintAssignmentSpacingTest.main if __FILE__ == $0
