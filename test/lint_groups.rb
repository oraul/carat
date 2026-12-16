require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rule that every file sits in exactly one group of
# docs/codebase-map.md: a file named in two groups is refused, and so is a
# file named in none, which includes one the text names only outside a group,
# in prose or under the delivered changes. A test's snapshot goes with its
# test, and a path a group names must exist.
module LintGroupsTest
  # The problems map_group_problems finds for made-up files, given as a
  # comma-joined list, in a map text, joined with a bar. A typed helper: a
  # table value is untyped, and an untyped argument widens the library
  # method it reaches for every test (docs/spinel-notes.md).
  #: (untyped, untyped) -> String # a table value is mixed
  def self.problems(files, text)
    LintTest.map_group_problems(files.to_s.split(","), text.to_s).join("|")
  end

  # The map text of the rows: a layer with an Edits group and a Drawing group
  # holding the given entry lines.
  #: (String, String) -> String
  def self.map(edits, drawing)
    "# Map\n\n## Domain\n\n### Edits\n\nBelongs: edits.\n\nStays out: drawing.\n\nUses: none\n\n#{edits}\n## Adapters\n\n### Drawing\n\nBelongs: frames.\n\nStays out: edits.\n\nUses: Edits\n\n#{drawing}"
  end

  # The problems of the real map against every file of the five roots.
  #: () -> Array[String]
  def self.real
    LintTest.map_group_problems(LintTest.map_files, File.read(LintTest::MAP).to_s)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_groups")
    one = map("- `carat/a.rb`: `A`\n- `carat/b.rb`\n", "- `carat/c.rb`\n")

    # Rows are [label, [the files joined with a comma, a map text], the
    # problems joined with a bar].
    t.cases([
      ["each file in exactly one group passes", ["carat/a.rb,carat/b.rb,carat/c.rb", one], ""],
      ["a file in two groups is refused", ["carat/a.rb,carat/c.rb", map("- `carat/a.rb`\n- `carat/c.rb`\n", "- `carat/c.rb`\n")], "carat/c.rb is in more than one group of docs/codebase-map.md: Edits, Drawing"],
      ["a file in no group is refused", ["carat/a.rb,carat/b.rb,carat/c.rb,carat/d.rb", one], "carat/d.rb is in no group of docs/codebase-map.md"],
      ["a file named only in prose is in no group", ["carat/a.rb,carat/b.rb,carat/c.rb", "#{one}\nSee `carat/z.rb` for more.\n"], ""],
      ["a file named only under the delivered changes is in no group", ["carat/a.rb,carat/z.rb", "#{map("- `carat/a.rb`\n", "")}\n## Delivered changes\n\n- `carat/z.rb`\n"], "carat/z.rb is in no group of docs/codebase-map.md"],
      ["a file named under a layer outside a group is in no group", ["carat/a.rb,carat/z.rb", "## Domain\n\n- `carat/z.rb`\n\n#{map("- `carat/a.rb`\n", "")}"], "carat/z.rb is in no group of docs/codebase-map.md"],
      ["a file named twice in one group is in one group", ["carat/a.rb", map("- `carat/a.rb`\n- `carat/a.rb`: `A`\n", "")], ""],
      ["a snapshot goes with its test", ["test/t.rb,test/t.rb.expected", map("- `test/t.rb`\n", "")], ""],
      ["a path a group names that does not exist is refused", ["carat/a.rb", map("- `carat/a.rb`\n- `carat/gone.rb`\n", "")], "docs/codebase-map.md names carat/gone.rb, which does not exist"]
    ]) do |input|
      problems(input[0], input[1])
    end

    found = real
    found.each { |problem| STDOUT.puts problem }
    t.assert_equal(0, found.length, "every file of the five roots is in exactly one group of the real map")
    t.finish
  end
end

LintGroupsTest.main if __FILE__ == $0
