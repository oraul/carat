require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The real docs/codebase-map.md against the rules test/lint_map.rb pins on
# made-up texts: every file of the five roots is in it, and it reads as
# layers, context groups with a boundary and a Uses: line, and entries that
# list names only, with each class name that several files declare
# qualified. The test runs from the repository root, as make runs it.
module LintMapTreeTest
  # The names of the classes that more than one file under carat/ declares.
  #: () -> Array[String]
  def self.colliding
    texts = []
    Dir.glob("carat/**/*.rb").sort.each { |path| texts << File.read(path).to_s }
    LintTest.colliding_class_names(texts)
  end

  # The groups of the real map with no entry, joined with a comma.
  #: (String) -> String
  def self.empty_groups(text)
    names = []
    LintTest.map_groups(text).each do |row|
      names << row[1].to_s if row.length == LintTest::MAP_ENTRY_FROM
    end
    names.join(",")
  end

  # The number of groups of the real map.
  #: (String) -> Integer
  def self.group_count(text)
    LintTest.map_groups(text).length
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_map_tree")
    text = File.read(LintTest::MAP).to_s

    layout = LintTest.map_layout_problems(text, colliding)
    layout.each { |problem| STDOUT.puts problem }
    t.assert_equal(0, layout.length, "the map reads as layers and groups, each with a boundary, a Uses: line, and names only")

    coverage = LintTest.map_group_problems(LintTest.map_files, text)
    coverage.each { |problem| STDOUT.puts problem }
    t.assert_equal(0, coverage.length, "every file of the five roots is in one group of the map and every path a group names exists")

    t.assert_equal("", empty_groups(text), "every group lists at least one entry")
    t.assert_equal(true, group_count(text) >= 20, "the map has at least twenty context groups")
    t.assert_equal(true, colliding.include?("Plugin") && colliding.include?("Command"), "the tree still declares Plugin and Command in several files")
    t.finish
  end
end

LintMapTreeTest.main if __FILE__ == $0
