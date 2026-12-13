require_relative "../carat"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The Changes bullet of the facet-polish pull request text that documents
# the new look names the files the branch changed, and not README.md, which
# the branch leaves unchanged (docs/examples.md holds its language server
# paragraph).
module DocsPrTextReviewTest
  # The line of a text that starts with a prefix, or an empty string.
  #: (String, String) -> String
  def self.line_starting(text, prefix)
    text.split("\n").each do |line|
      return line if line.start_with?(prefix)
    end
    ""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("docs_pr_text_review")
    text = File.read("openspec/changes/archive/2026-12-04-facet-polish/pr.md")
    bullet = line_starting(text, "- Document the new look in")

    t.assert_true(bullet.length > 0, "the bullet that documents the new look is found")
    t.assert_equal(false, bullet.include?("README.md"), "the bullet does not name README.md")
    t.assert_true(bullet.include?("docs/examples.md") && bullet.include?("docs/design.md") && bullet.include?("docs/plugins.md") && bullet.include?("docs/compatibility.md"), "the bullet names the four docs the branch changed")

    t.finish
  end
end

DocsPrTextReviewTest.main if __FILE__ == $0
