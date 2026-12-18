require_relative "../carat/testing"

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
# The design of containers-log-grep names the task and the method the code
# has: the filter's paced task is the LogTask of reading_rebuild.rb with its
# filtering flag, started by LogRebuild#look, and there is no LogFilterTask.
module DocsLogGrepDesignReviewTest
  # The path of the change's design: its own directory while the change is
  # open, the archive's once archived, found by the end of the directory's
  # name, as openspec stamps it with the day it ran. "" when none.
  #: () -> String
  def self.design_path
    open = "openspec/changes/containers-log-grep/design.md"
    return open if File.exist?(open)
    Dir.children("openspec/changes/archive").each do |name|
      return "openspec/changes/archive/#{name}/design.md" if name.end_with?("-containers-log-grep")
    end
    ""
  end

  # The line of a text that holds a needle, or an empty string.
  #: (String, String) -> String
  def self.line_with(text, needle)
    text.split("\n").each do |line|
      return line if line.include?(needle)
    end
    ""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("docs_log_grep_design_review")
    path = design_path
    t.assert_true(File.exist?(path), "the design is found where the change lives, open or archived")
    design = File.read(path)
    api = line_with(design, "with `filter_container_logs(buffer, pattern)`")

    t.assert_true(!design.include?("LogFilterTask"), "the design names no LogFilterTask, which the code has not")
    t.assert_true(!design.include?("LogRebuild#watch"), "the design puts the check of the wanted pattern in no LogRebuild#watch")
    t.assert_true(api.include?("`LogTask`") && api.include?("`filtering`"), "the design names the LogTask and its filtering flag as the filter's task")
    t.assert_true(api.include?("`LogRebuild#look`"), "the design names LogRebuild#look as the place the frame notices a wanted pattern")

    t.finish
  end
end

DocsLogGrepDesignReviewTest.main if __FILE__ == $0
