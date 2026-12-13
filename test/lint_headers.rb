require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rule that makes a class header comment the class documentation
# (docs/conventions.md, Coding conventions): the line before a class line is
# a comment line, so a reader of the class, ruby-lsp or a person, finds what
# it is for above it. A class under carat/ with no header is refused.
module LintHeadersTest
  # The problems header_problems finds in a text, joined with a bar. A typed
  # helper: a table value is untyped, and an untyped argument widens the
  # library method it reaches for every test (docs/spinel-notes.md).
  #: (untyped) -> String # a table value is mixed
  def self.problems(text)
    LintTest.header_problems(text.to_s).join("|")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_headers")

    # Rows are [label, a source text, the problems joined with a bar].
    t.table([
      ["a class under a comment passes", "# What it is.\nclass Buffer\nend\n", ""],
      ["a class with no comment is refused", "class Buffer\nend\n", "1: class Buffer has no header comment"],
      ["a nested class is read by its own line", "module Domain\n  # The buffer.\n  class Buffer\n  end\n\n  class Cursor\n  end\nend\n", "6: class Cursor has no header comment"],
      ["a class under a module line is refused", "# The module.\nmodule Domain\n  class Buffer\n  end\nend\n", "3: class Buffer has no header comment"],
      ["a blank line between comment and class is refused", "# Stray.\n\nclass Buffer\nend\n", "3: class Buffer has no header comment"],
      ["a class with a superclass is named without it", "class Error < StandardError\nend\n", "1: class Error has no header comment"],
      ["a several-line header passes", "# What it is.\n#\n# And more.\nclass Parser\nend\n", ""],
      ["a signature comment counts as the line before", "# @rbs skip\nclass Parser\nend\n", ""],
      ["the singleton class is no class", "class << self\nend\n", ""],
      ["a record is no class line", "Point = Struct.new(:x)\n", ""],
      ["two classes without headers are both refused", "class A\nend\nclass B\nend\n", "1: class A has no header comment|3: class B has no header comment"]
    ]) do |text|
      problems(text)
    end

    t.finish
  end
end

LintHeadersTest.main if __FILE__ == $0
