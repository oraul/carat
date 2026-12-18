require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The reading view without colour (markdown-reading, requirement "The
# reading view keeps code indented without colour"): the whole editor over
# MemoryFiles, the terminal double set to 16 colours or to NO_COLOR, keys
# typed as a user types them.
module UseCasesReadingColourTest
  D = Carat::Domain
  NOTES = "Text\n\n```ruby\nx = 1\n```\n"

  # A 24 by cols editor on notes.md holding text, the terminal showing
  # colours colours (and no colour at all when plain).
  #: (String, Integer, Integer, bool) -> Carat::Doubles::EditorHarness
  def self.session(text, cols, colours, plain)
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", text)
    h = Carat::Doubles::EditorHarness.default(files, 24, cols)
    h.terminal.colors = colours
    h.terminal.no_color = plain
    h.open("notes.md")
    h.type("<Space>dr")
    h
  end

  # The spans of a row of the view as (start, length, group) triples.
  #: (Carat::Doubles::EditorHarness, Integer) -> Array[Integer]
  def self.tokens(h, row)
    h.buffer.style_at(row, h.buffer.line(row)).tokens
  end

  # Whether any row of the lines holds the mark of a wrapped row.
  #: (Array[String]) -> bool
  def self.marked?(lines)
    lines.join("|").include?("↪")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_reading_colour")

    # markdown-reading, scenario "Code without colour".
    sixteen = session(NOTES, 80, D::ColorDepth::COLORS_16, false)
    t.assert_equal(["    Text", "", "      x = 1"], sixteen.lines, "at 16 colours the code keeps a 2-cell indent past the prose column and no band")
    t.assert_equal([6, 5, D::Highlight::MARKUP_RAW_BLOCK], tokens(sixteen, 2), "its row holds the raw block span alone, no raise and no label")

    plain = session(NOTES, 80, D::ColorDepth::TRUECOLOR, true)
    t.assert_equal(["    Text", "", "      x = 1"], plain.lines, "under NO_COLOR the code keeps the same indent")
    t.assert_equal([6, 5, D::Highlight::MARKUP_RAW_BLOCK], tokens(plain, 2), "and the same span")

    colour = session(NOTES, 80, D::ColorDepth::COLORS_256, false)
    t.assert_equal(["    Text", "", " " * 78, "  " + "  x = 1" + " " * 63 + "ruby  ", " " * 78], colour.lines, "at 256 colours the same block is a band")
    truecolour = session(NOTES, 80, D::ColorDepth::TRUECOLOR, false)
    t.assert_equal(colour.lines, truecolour.lines, "and at 24 bits")

    # A long line wraps with no mark and no row holds a label.
    long = session("```text\n" + "a" * 80 + "\n```\n", 60, D::ColorDepth::COLORS_16, false)
    t.assert_equal([false, 2, false], [marked?(long.lines), long.lines.length, long.lines.join("|").include?("text")], "a code line wider than the measure wraps with no wrapped-row mark and no label")

    t.finish
  end
end

UseCasesReadingColourTest.main if __FILE__ == $0
