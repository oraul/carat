require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rule for a record's members (docs/conventions.md, Coding
# conventions): each member of a Data.define or Struct.new record has its
# "# @rbs @member:" pin in the class body, which runs to the "end" at the
# indent of the class line. A one-line record, whose "end" is on its own
# line, has no body of its own, so a pin of a class after it is never its
# pin.
module LintOneLineRecordTest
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
    t = Carat::Testing.new("lint_one_line_record")

    one = "class P < Data.define(:a); end\n"
    after = "class P < Data.define(:a); end\nclass Q < Data.define(:a)\n  # @rbs @a: Integer\nend\n"
    nested = "module X\n  class P < Data.define(:a); end\n  class Q < Data.define(:a)\n    # @rbs @a: Integer\n  end\nend\n"
    struct = "class R < Struct.new(:a, :b, keyword_init: true); end\nclass Q < Data.define(:a, :b)\n  # @rbs @a: Integer\n  # @rbs @b: Integer\nend\n"
    pinned = "class Q < Data.define(:a)\n  # @rbs @a: Integer\nend\n"
    before = "class Q < Data.define(:a)\n  # @rbs @a: Integer\nend\nclass P < Data.define(:a); end\n"
    missing = "class P < Data.define(:a)\nend\nclass Q < Data.define(:a)\n  # @rbs @a: Integer\nend\n"
    pa = "the record P has no # @rbs @a: pin for its member a"

    # Rows are [label, a path and a source text joined with @@, the problems
    # joined with a bar].
    t.table([
      ["a one-line record is refused, not given the pin of the class after it", "carat/domain/x.rb" + "@@" + after, "carat/domain/x.rb:1: " + pa],
      ["a one-line record alone is refused", "carat/domain/x.rb" + "@@" + one, "carat/domain/x.rb:1: " + pa],
      ["a nested one-line record is refused at its own line", "carat/domain/x.rb" + "@@" + nested, "carat/domain/x.rb:2: " + pa],
      ["a one-line Struct record is refused for each of its members", "test/x.rb" + "@@" + struct, "test/x.rb:1: the record R has no # @rbs @a: pin for its member a|test/x.rb:1: the record R has no # @rbs @b: pin for its member b"],
      ["a one-line record after a pinned record is refused", "carat/domain/x.rb" + "@@" + before, "carat/domain/x.rb:4: " + pa],
      ["a pinned record passes", "carat/domain/x.rb" + "@@" + pinned, ""],
      ["an unpinned record is refused, not given the pin of the class after it", "carat/domain/x.rb" + "@@" + missing, "carat/domain/x.rb:1: " + pa]
    ]) do |input|
      problems(input.to_s)
    end

    t.finish
  end
end

LintOneLineRecordTest.main if __FILE__ == $0
