require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rule for an untyped in a signature under carat/: its line gives
# a short reason after the signature, as ` # genuinely mixed`, which
# Spinel reads as the same signature (docs/spinel-notes.md).
module LintUntypedReasonsTest
  # The problem LintTest finds in a line, "" when none. A typed helper: a
  # table value is untyped, and an untyped argument widens the library
  # method it reaches for every test (docs/spinel-notes.md).
  #: (untyped) -> String # a table value is mixed
  def self.problem(line)
    LintTest.untyped_reason_problem(line.to_s)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_untyped_reasons")
    refused = "untyped in a signature has no reason: end the line with ` # why` (docs/conventions.md)"

    # Rows are [label, a line of code, the problem or "" for none].
    t.table([
      ["a reasoned parameter", "#: (untyped) -> Integer # JSON values are mixed", ""],
      ["an unreasoned parameter", "#: (untyped) -> Integer", refused],
      ["an indented unreasoned return", "      #: (String) -> untyped", refused],
      ["a reasoned element type", "#: (Array[untyped], Integer) -> Edit # the edit list is mixed", ""],
      ["an unreasoned element type", "#: (Array[untyped], Integer) -> Edit", refused],
      ["a reasoned pin", "# @rbs @items: Array[untyped] # a list of program objects", ""],
      ["an unreasoned pin", "# @rbs @items: Array[untyped]", refused],
      ["an unreasoned parameter line", "# @rbs edits: Array[untyped]", refused],
      ["a reasoned attribute", "attr_reader :value #: untyped # a JSON value", ""],
      ["an unreasoned attribute", "attr_reader :value #: untyped", refused],
      ["a typed signature needs no reason", "#: (String) -> Integer", ""],
      ["a typed pin needs no reason", "# @rbs @name: String", ""],
      ["a typed attribute needs no reason", "attr_reader :name #: String", ""],
      ["an empty reason is none", "#: (untyped) -> Integer #", refused],
      ["a reason of blanks is none", "#: (untyped) -> Integer #   ", refused],
      ["a prose comment naming untyped is no signature", "# The value stays untyped here.", ""],
      ["a code line naming untyped is no signature", "x = value.is_a?(untyped)", ""],
      ["a name that only holds the word is no untyped", "#: (untypedness) -> Integer", ""],
      ["a skip needs no reason", "# @rbs skip", ""]
    ]) do |line|
      problem(line)
    end

    # The programs' own count stays within the held budget: a test helper
    # that adds a reasoned untyped takes it past PROGRAM_UNTYPED_REASONS.
    found = 0
    ["test/", "bench/", "bin/"].each do |root|
      Dir.glob("#{root}**/*.rb").sort.each do |path|
        File.read(path).lines.each { |line| found += 1 if LintTest.untyped_reasoned?(line) }
      end
    end
    t.assert_equal("", LintTest.program_untyped_reasons_problem(found, LintTest::PROGRAM_UNTYPED_REASONS), "the programs hold no more reasoned untyped than the budget")

    t.finish
  end
end

LintUntypedReasonsTest.main if __FILE__ == $0
