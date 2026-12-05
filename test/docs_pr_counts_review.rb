require_relative "../carat"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The Testing section of the facet-polish pull request text counts the task
# pairs of tasks.md and its review tasks, and the counts follow the file:
# every task with a test line is one pair, and every task marked review is
# a finding closed test first.
module DocsPrCountsReviewTest
  WORDS = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen"]

  # The number of lines of a text that hold a mark.
  def self.count_lines(text, mark)
    n = 0
    text.split("\n").each do |line|
      n += 1 if line.include?(mark)
    end
    n
  end

  def self.main
    t = Carat::Testing.new("docs_pr_counts_review")
    dir = "openspec/changes/archive/2026-12-04-facet-polish"
    tasks = File.read(dir + "/tasks.md")
    pr = File.read(dir + "/pr.md")

    pairs = count_lines(tasks, "(test: ")
    reviews = count_lines(tasks, "[review] (test: ")
    later = reviews - 6

    t.assert_true(pr.include?("confirm all " + pairs.to_s + " task pairs"), "the text counts every task pair of tasks.md")
    t.assert_true(pr.include?("later rounds " + WORDS[later] + " more"), "the text counts the review tasks of the later rounds")
    t.assert_true(pr.include?("all " + WORDS[reviews] + " closed test first"), "the text counts every review task")
    t.assert_true(pr.include?("14.1, and 16.1"), "the text ends the review task list with the last one")

    t.finish
  end
end

DocsPrCountsReviewTest.main if __FILE__ == $0
