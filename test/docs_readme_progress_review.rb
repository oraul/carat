require_relative "../carat"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The language server line of docs/examples.md (the README held it until its
# rewrite) describes the diagnostic of the
# cursor line after its code in any mode, the underline of the other
# lines' errors and warnings, and the progress segment as a label, a dim
# ellipsis, and one spinner cell, with no bottom-row message and no bar.
module DocsReadmeProgressReviewTest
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
    t = Carat::Testing.new("docs_readme_progress_review")
    readme = File.read("docs/examples.md")
    lsp = line_starting(readme, "- `language.<name>.lsp` names the command")

    t.assert_true(lsp.length > 0, "the paragraph of the language server lines is found")
    t.assert_equal(false, lsp.include?("bottom row"), "the diagnostic message is not in the bottom row")
    t.assert_equal(false, lsp.include?("progress bar"), "no progress bar remains")
    t.assert_true(lsp.include?("message after its code") && lsp.include?("any mode") && lsp.include?("ellipsis"), "the cursor line's message is after its code, in any mode, cut with an ellipsis")
    t.assert_true(lsp.include?("underlined"), "the other lines' errors and warnings are underlined")
    t.assert_true(lsp.include?("dim ellipsis") && lsp.include?("spinner cell") && lsp.include?("0.3 seconds"), "progress is a label, a dim ellipsis, and a spinner cell after 0.3 seconds")

    t.finish
  end
end

DocsReadmeProgressReviewTest.main if __FILE__ == $0
