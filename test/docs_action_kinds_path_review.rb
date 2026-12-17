require_relative "../carat/testing"
require_relative "docs_action_kinds_review"

# A test requires only the files of the names it uses, as carat/domain/buffer
# for Domain::Buffer, never carat.rb or carat/test_support.rb: Spinel analyzes
# every method of every file a program loads, so the analysis follows them,
# and tools/load_budget.txt holds this program's figure of files, which it
# only ever tightens (docs/conventions.md).
#
# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The design of use-case-readers-commands is read where archiving put it:
# openspec stamps the archive directory with the day it ran, so the review
# test finds the directory by its name's end, never by a fixed date.
module DocsActionKindsPathReviewTest
  # The names an archive listing holds, from a comma-joined row value.
  #: (String) -> Array[String]
  def self.names_of(text)
    return [] if text.empty?
    text.split(",")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("docs_action_kinds_path_review")

    # Rows are [label, archive names joined by a comma, the design path].
    t.table([
      ["the day the archive ran is read from the directory", "2026-10-28-command-grammar,2026-12-18-use-case-readers-commands", "openspec/changes/archive/2026-12-18-use-case-readers-commands/design.md"],
      ["another day names another directory", "2027-01-02-use-case-readers-commands", "openspec/changes/archive/2027-01-02-use-case-readers-commands/design.md"],
      ["a name that only ends alike is not the change", "2026-12-18-other-use-case-readers-commands-two", ""],
      ["an empty archive has no design", "", ""]
    ]) do |row|
      DocsActionKindsReviewTest.archived_design_path(names_of(row.to_s))
    end

    t.finish
  end
end

DocsActionKindsPathReviewTest.main if __FILE__ == $0
