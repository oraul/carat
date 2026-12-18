require_relative "../carat"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The finder's typed-text row of docs/compatibility.md gives the sentence the
# finder draws when nothing matches (the plugin's EMPTY), dim in PmenuExtra;
# the palette's own `No match` stays.
module DocsFinderEmptyReviewTest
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
    t = Carat::Testing.new("docs_finder_empty_review")
    doc = File.read("docs/compatibility.md")
    finder = line_starting(doc, "| typed text | finder |")
    palette = line_starting(doc, "| `<leader>p`, `<F1>` | `palette.open`")
    empty = Carat::Plugins::Finder::Plugin::EMPTY

    t.assert_true(finder.include?("`#{empty}`") && finder.include?("`PmenuExtra`"), "the finder row gives the empty-list sentence, dim in PmenuExtra")
    t.assert_equal(false, finder.include?("`No match`"), "the finder row no longer says No match")
    t.assert_true(palette.include?("No match"), "the palette row keeps its own No match")

    t.finish
  end
end

DocsFinderEmptyReviewTest.main if __FILE__ == $0
