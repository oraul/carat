require_relative "../carat"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The code review bullet of the facet-polish pull request text lists the
# review tasks of tasks.md: 8.1 to 8.6 as a range, every later one by its
# id, the last after "and".
module DocsPrReviewListTest
  # The line of a text that starts with a prefix, or an empty string.
  #: (String, String) -> String
  def self.line_starting(text, prefix)
    text.split("\n").each do |line|
      return line if line.start_with?(prefix)
    end
    ""
  end

  # The ids of the review tasks of tasks.md after round 1 (8.x).
  #: (String) -> Array[String]
  def self.later_ids(tasks)
    ids = []
    tasks.split("\n").each do |line|
      next unless line.include?("[review] (test: ")
      id = line.split(" ")[2]
      ids.push(id) unless id.start_with?("8.")
    end
    ids
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("docs_pr_review_list")
    dir = "openspec/changes/archive/2026-12-04-facet-polish"
    tasks = File.read(dir + "/tasks.md")
    bullet = line_starting(File.read(dir + "/pr.md"), "- Run the code review")
    ids = later_ids(tasks)

    t.assert_true(bullet.include?("8.1 to 8.6"), "the bullet names the first round's range")
    all_named = true
    ids.each do |id|
      all_named = false unless bullet.include?(id)
    end
    t.assert_true(ids.length > 0 && all_named, "the bullet names every later review task")
    t.assert_true(bullet.include?("and " + ids[ids.length - 1] + ","), "the bullet ends the list with the last review task")

    t.finish
  end
end

DocsPrReviewListTest.main if __FILE__ == $0
