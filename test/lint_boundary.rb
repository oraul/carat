require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rule for an offset given to byteindex or byterindex: Spinel
# raises IndexError for an offset on a continuation byte, so the offset
# comes from Utf8.boundary (docs/spinel-notes.md).
module LintBoundaryTest
  # The problem LintTest finds in a line, "" when none. A typed helper: a
  # table value is untyped, and an untyped argument widens the library
  # method it reaches for every test (docs/spinel-notes.md).
  #: (untyped) -> String # a table value is mixed
  def self.problem(line)
    LintTest.boundary_problem(line.to_s)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_boundary")
    refused = "byteindex and byterindex take an offset only through Utf8.boundary, which skips a continuation byte"

    # Rows are [label, a line of code, the problem or "" for none].
    t.table([
      ["a byteindex with no offset", "found = text.byteindex(\"\\n\")", ""],
      ["a byterindex with no offset", "slash = path.byterindex(\"/\")", ""],
      ["an offset through Utf8.boundary", "found = text.byteindex(\",\", Utf8.boundary(text, start))", ""],
      ["an offset through the Domain namespace", "found = text.byteindex(\",\", Domain::Utf8.boundary(text, start))", ""],
      ["a bare offset", "found = text.byteindex(\",\", start)", refused],
      ["an offset counted by hand", "found = text.byteindex(\"/\", from + 1)", refused],
      ["a byterindex with a bare offset", "slash = path.byterindex(\"/\", last)", refused],
      ["an offset that only mentions the guard", "found = text.byteindex(\",\", start + Utf8.boundary(text, 0))", refused],
      ["a needle holding a comma has no offset", "found = text.byteindex(\",\")", ""],
      ["a needle built by a call of two arguments has no offset", "found = text.byteindex(join(a, b))", ""],
      ["a bare offset after a needle built by a call", "found = text.byteindex(join(a, b), start)", refused],
      ["the second call of a line is read too", "a = x.byteindex(\"a\"); b = y.byteindex(\"b\", at)", refused],
      ["a trailing comment is no code", "found = text.byteindex(\"a\") # byteindex(\"a\", at)", ""],
      ["another method named in a string is no call", "puts \"text.byteindex(x, at)\"", ""]
    ]) do |line|
      problem(line)
    end

    t.finish
  end
end

LintBoundaryTest.main if __FILE__ == $0
