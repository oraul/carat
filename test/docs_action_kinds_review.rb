require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The design of use-case-readers-commands names the kinds the action table
# asks of a handler (ActionTable GRAMMAR_KINDS): each kind, and the count
# the design states.
module DocsActionKindsReviewTest
  # The line of a text that holds a needle, or an empty string.
  #: (String, String) -> String
  def self.line_with(text, needle)
    text.split("\n").each do |line|
      return line if line.include?(needle)
    end
    ""
  end

  # The path of the design in the archive's directory of the change, from
  # the names the archive lists: openspec stamps a directory with the day
  # it ran, so the name is found by its end, never by a date. An empty
  # string when no directory is the change's.
  #: (Array[String]) -> String
  def self.archived_design_path(names)
    names.each do |name|
      return "openspec/changes/archive/#{name}/design.md" if name.end_with?("-use-case-readers-commands")
    end
    ""
  end

  # The path of the change's design: its own directory while the change
  # is open, the archive's once the contributor archived it.
  #: () -> String
  def self.design_path
    open = "openspec/changes/use-case-readers-commands/design.md"
    return open if File.exist?(open)
    archived_design_path(Dir.children("openspec/changes/archive"))
  end

  # The kinds of the table's list, the last one (the
  # kind of any other action) left out.
  #: (String) -> Array[String]
  def self.asked_kinds(source)
    line = line_with(source, "GRAMMAR_KINDS = [")
    inside = line.split("[")[1].to_s.split("]")[0].to_s
    kinds = inside.split(", ")
    kinds.pop
    kinds
  end

  # The kinds a line does not name, joined by a comma.
  #: (String, Array[String]) -> String
  def self.missing(line, kinds)
    out = []
    kinds.each do |kind|
      out << kind unless line.include?("`#{kind}`")
    end
    out.join(",")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("docs_action_kinds_review")
    path = design_path
    t.assert_true(File.exist?(path), "the design is found where the change lives, open or archived")
    design = File.read(path)
    line = line_with(design, "**ActionHandler (task 1.2).**")
    kinds = asked_kinds(File.read("carat/use_cases/actions/action_table.rb"))

    t.assert_equal("", missing(line, kinds), "the design names every kind the table asks of a handler")
    t.assert_true(line.include?("the #{kinds.length == 7 ? "seven" : kinds.length.to_s} kinds the grammar knows"), "the design counts the kinds the table asks")

    t.finish
  end
end

DocsActionKindsReviewTest.main if __FILE__ == $0
