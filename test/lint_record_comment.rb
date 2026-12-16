require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rule for a record's members (docs/conventions.md, Coding
# conventions): a trailing comment on the class line of a record is no part
# of its code, so a comment ending in " end" does not make the record a
# one-line record, and its pins are read as those of any other record.
module LintRecordCommentTest
  # The problems the inline RBS rule finds in a text, as its lines joined
  # with a bar, the path being the one given. A typed helper: the block
  # converts the table value before the call, since an untyped argument
  # widens the library method it reaches for every test
  # (docs/spinel-notes.md).
  #: (String) -> String
  def self.problems(input)
    parts = input.split("@@")
    LintTest.inline_rbs_problems(parts[0].to_s, parts[1].to_s.lines).join("|")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_record_comment")

    spaced = "class P < Data.define(:a) # the end\n  # @rbs @a: Integer\nend\n"
    tight = "class P < Data.define(:a) # up to the;end\n  # @rbs @a: Integer\nend\n"
    plain = "class P < Data.define(:a) # a record\n  # @rbs @a: Integer\nend\n"
    missing = "class P < Data.define(:a) # the end\nend\n"
    one = "class P < Data.define(:a); end # the end\nclass Q < Data.define(:a)\n  # @rbs @a: Integer\nend\n"
    commented = "class P < Data.define(:a); end\nclass Q < Data.define(:a)\n  # @rbs @a: Integer\nend\n"
    pa = "the record P has no # @rbs @a: pin for its member a"

    # Rows are [label, a path and a source text joined with @@, the problems
    # joined with a bar].
    t.table([
      ["a comment ending in ' end' leaves the pins of the record read", "carat/domain/x.rb" + "@@" + spaced, ""],
      ["a comment ending in ';end' leaves the pins of the record read", "carat/domain/x.rb" + "@@" + tight, ""],
      ["a comment of another ending leaves the pins of the record read", "carat/domain/x.rb" + "@@" + plain, ""],
      ["a record with a comment ending in ' end' and no pin is refused", "carat/domain/x.rb" + "@@" + missing, "carat/domain/x.rb:1: " + pa],
      ["a one-line record with that comment is still refused", "carat/domain/x.rb" + "@@" + one, "carat/domain/x.rb:1: " + pa],
      ["a one-line record is still refused, not given a later pin", "carat/domain/x.rb" + "@@" + commented, "carat/domain/x.rb:1: " + pa]
    ]) do |input|
      problems(input.to_s)
    end

    t.finish
  end
end

LintRecordCommentTest.main if __FILE__ == $0
