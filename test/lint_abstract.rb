require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rule for an abstract base method (docs/conventions.md, Coding
# conventions): a method of a class with no superclass whose only statement
# raises NotImplementedError carries a return signature, a whole `#:` line
# or a `# @rbs return:` line beside its parameter pins, since Spinel applies
# a return only when every definition of the family declares it, and a base
# with its return in prose widens the return of the whole family to untyped.
# A base whose return Spinel refuses is held in ABSTRACT_UNSIGNED with the
# reason, and an entry whose method is signed or gone fails.
module LintAbstractTest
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
    t = Carat::Testing.new("lint_abstract")

    base = "class Port\n  # Does it.\n  # @rbs id: Integer\n  def go(id)\n    raise NotImplementedError, \"Port#go\"\n  end\nend\n"
    signed = "class Port\n  # Does it.\n  #: (Integer) -> String\n  def go(id)\n    raise NotImplementedError, \"Port#go\"\n  end\nend\n"
    returned = "class Port\n  # Does it.\n  # @rbs id: Integer\n  # @rbs return: String\n  def go(id)\n    raise NotImplementedError, \"Port#go\"\n  end\nend\n"
    skipped = "class Port\n  # Does it.\n  # @rbs skip\n  def go\n    raise NotImplementedError, \"Port#go\"\n  end\nend\n"
    kid = "class Kid < Port\n  # @rbs id: Integer\n  def go(id)\n    raise NotImplementedError, \"Kid#go\"\n  end\nend\n"
    body = "class Port\n  # @rbs id: Integer\n  def go(id)\n    id + 1\n  end\nend\n"
    more = "class Port\n  # @rbs id: Integer\n  def go(id)\n    log(id)\n    raise NotImplementedError, \"Port#go\"\n  end\nend\n"
    nested = "module Carat\n  module Ports\n    class Port\n      # @rbs id: Integer\n      def go(id)\n        raise NotImplementedError, \"Port#go\"\n      end\n    end\n  end\nend\n"
    held = "class Port\n  # Lists them.\n  # @rbs skip\n  def running\n    raise NotImplementedError, \"Port#running\"\n  end\nend\n"
    stale = "class Port\n  #: () -> Integer\n  def running\n    raise NotImplementedError, \"Port#running\"\n  end\nend\n"
    no_base = "class Port\n  #: () -> Integer\n  def other\n    1\n  end\nend\n"
    held_path = "carat/ports/async_port.rb"
    reason = "ABSTRACT_UNSIGNED holds running, which is signed or gone: remove its entry"

    # Rows are [label, a path and a source text joined with @@, the problems
    # joined with a bar].
    t.table([
      ["a base with parameter pins and no return is refused", "carat/ports/x.rb" + "@@" + base, "carat/ports/x.rb:4: def go(id) raises NotImplementedError and has no return signature: sign it with #: or # @rbs return:"],
      ["a base with a whole signature passes", "carat/ports/x.rb" + "@@" + signed, ""],
      ["a base with a return pin beside its parameter pins passes", "carat/ports/x.rb" + "@@" + returned, ""],
      ["a base marked skip is refused", "carat/ports/x.rb" + "@@" + skipped, "carat/ports/x.rb:4: def go raises NotImplementedError and has no return signature: sign it with #: or # @rbs return:"],
      ["a method of a class with a superclass is no base", "carat/ports/x.rb" + "@@" + kid, ""],
      ["a method that does more than raise is no abstract method", "carat/ports/x.rb" + "@@" + more, ""],
      ["a method that does not raise passes", "carat/ports/x.rb" + "@@" + body, ""],
      ["a nested class is read by its own line", "carat/ports/x.rb" + "@@" + nested, "carat/ports/x.rb:5: def go(id) raises NotImplementedError and has no return signature: sign it with #: or # @rbs return:"],
      ["a test program is read as carat is", "test/x.rb" + "@@" + base, "test/x.rb:4: def go(id) raises NotImplementedError and has no return signature: sign it with #: or # @rbs return:"],
      ["a bench program is read as carat is", "bench/x.rb" + "@@" + base, "bench/x.rb:4: def go(id) raises NotImplementedError and has no return signature: sign it with #: or # @rbs return:"],
      ["a base held in ABSTRACT_UNSIGNED passes", held_path + "@@" + held, ""],
      ["the same name in another file is refused", "carat/ports/x.rb" + "@@" + held, "carat/ports/x.rb:4: def running raises NotImplementedError and has no return signature: sign it with #: or # @rbs return:"],
      ["a held entry whose method is signed fails", held_path + "@@" + stale, held_path + ":1: " + reason],
      ["a held entry whose method is gone fails", held_path + "@@" + no_base, held_path + ":1: " + reason]
    ]) do |input|
      problems(input.to_s)
    end

    t.finish
  end
end

LintAbstractTest.main if __FILE__ == $0
