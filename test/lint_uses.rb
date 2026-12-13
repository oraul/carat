require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rule that holds each group's "Uses:" line of docs/codebase-map.md
# to the require_relative edges of its files, the way the layer rule holds
# a require to its rank: a group that names a group its files do not require
# is refused, and so is one that misses a group their edges reach, so a
# group that reaches outside its boundary fails like a layer violation.
module LintUsesTest
  # The problems map_uses_problems finds for a map whose three groups carry
  # the given Uses: lines, over three made-up files, the second of which
  # holds the given text, joined with a bar. A typed helper: a table value is
  # untyped, and an untyped argument widens the library method it reaches
  # for every test (docs/spinel-notes.md).
  #: (untyped, untyped, untyped, untyped) -> String # a table value is mixed
  def self.problems(edits, drawing, fonts, middle)
    text = "## Domain\n\n### Edits\n\nBelongs: edits.\n\nStays out: drawing.\n\nUses: #{edits}\n\n- `carat/domain/a.rb`\n\n## Adapters\n\n### Drawing\n\nBelongs: frames.\n\nStays out: edits.\n\nUses: #{drawing}\n\n- `carat/adapters/b.rb`\n\n### Fonts\n\nBelongs: faces.\n\nStays out: frames.\n\nUses: #{fonts}\n\n- `carat/adapters/c.rb`\n"
    paths = ["carat/domain/a.rb", "carat/adapters/b.rb", "carat/adapters/c.rb"]
    sources = ["class A\nend\n", middle.to_s, "require_relative \"b\"\nclass C\nend\n"]
    LintTest.map_uses_problems(text, paths, sources).join("|")
  end

  # The problems of the real map against the require_relative edges of every
  # Ruby file of the five roots.
  #: () -> Array[String]
  def self.real
    paths = LintTest.map_ruby_files
    sources = []
    paths.each { |path| sources << File.read(path).to_s }
    LintTest.map_uses_problems(File.read(LintTest::MAP).to_s, paths, sources)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_uses")
    edge = "require_relative \"../domain/a\"\nclass B\nend\n"

    # Rows are [label, [the Uses: lines of Edits, Drawing, and Fonts, and the
    # text of the file of Drawing], the problems joined with a bar].
    t.cases([
      ["a Uses line that matches the edges passes", ["none", "Edits", "Drawing", edge], ""],
      ["a group named but not required is refused", ["none", "Edits, Fonts", "Drawing", edge], "Drawing: Uses: names Fonts, which its files do not require"],
      ["a group required but not named is refused", ["none", "none", "Drawing", edge], "Drawing: Uses: misses Edits, which its files require"],
      ["a wrong name and a missing one are both refused", ["none", "Fonts", "Drawing", edge], "Drawing: Uses: names Fonts, which its files do not require|Drawing: Uses: misses Edits, which its files require"],
      ["a name that is no group is refused", ["none", "Edits, Nowhere", "Drawing", edge], "Drawing: Uses: names Nowhere, which is no group of the map"],
      ["a group naming itself is refused", ["Edits", "Edits", "Drawing", edge], "Edits: Uses: names Edits, which is its own group"],
      ["none with no edges passes", ["none", "none", "Drawing", "class B\nend\n"], ""],
      ["a require of a file in no group is no edge", ["none", "Edits", "Drawing", "#{edge}require_relative \"../missing\"\n"], ""],
      ["a require in a comment is no edge", ["none", "none", "Drawing", "# require_relative \"../domain/a\"\nclass B\nend\n"], ""]
    ]) do |input|
      problems(input[0], input[1], input[2], input[3])
    end

    found = real
    found.each { |problem| STDOUT.puts problem }
    t.assert_equal(0, found.length, "every group's Uses: line of the real map matches the require_relative edges of its files")
    t.finish
  end
end

LintUsesTest.main if __FILE__ == $0
