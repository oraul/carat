require_relative "../carat"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The start screen section of docs/compatibility.md states the minimum size
# of the gem (StartArt's WIDTH by HEIGHT), the progress spinner, and the
# hints in two columns with the version row.
module DocsStartScreenReviewTest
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
    t = Carat::Testing.new("docs_start_screen_review")
    doc = File.read("docs/compatibility.md")
    intro = line_with(doc, "Started with no argument or on a directory")
    notes = line_with(doc, "The gem takes the theme's")
    width = Carat::Domain::StartArt::WIDTH
    height = Carat::Domain::StartArt::HEIGHT

    t.assert_true(notes.include?("smaller than #{width} columns or #{height} rows shows only the wordmark"), "the minimum size is the art's width by height")
    t.assert_true(notes.include?("progress spinner") && !notes.include?("progress bar"), "the note names the progress spinner, not a bar")
    t.assert_true(intro.include?("six key hints in two columns") && intro.include?("version"), "the introduction names the version row and the six hints in two columns")
    t.assert_equal(6, Carat::Domain::StartArt::HINTS.length / 2, "the art holds six hints")

    t.finish
  end
end

DocsStartScreenReviewTest.main if __FILE__ == $0
