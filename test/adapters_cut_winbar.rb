require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The winbar's cut has one shape (docs/design.md section 9, truncation): a
# reading view's section longer than its room is cut from the left, the
# cut mark and then the end of the text, with no blank between them, in the
# dim tone, and the row's last cell stays free.
#
# Scenario: A section cut at a blank keeps no blank after the mark.
# Scenario: A section cut inside a word keeps its shape.
module AdaptersCutWinbarTest
  D = Carat::Domain
  H = D::Highlight
  BAR = Carat::Adapters::Winbar.new(symbols: D::SymbolRequest.new)

  # The window of a reading view of sample.md whose one row is the heading
  # section, the cursor on it, width cells wide.
  #: (String, Integer) -> Carat::Domain::Window
  def self.reading(section, width)
    buffer = D::Buffer.new(lines: ["text"], path: nil, line_ending: "\n")
    buffer.owner = D::Buffer::READING_OWNER
    buffer.title = D::Buffer::READING_TITLE + "sample.md"
    buffer.outline = [section]
    buffer.levels = [2]
    window = D::Window.new(buffer: buffer)
    window.width = width
    window.cursor.move_to(0, 0)
    window
  end

  # The winbar of the window painted on a frame of one row, 30 cells wide.
  #: (Carat::Domain::Window, bool) -> Carat::Domain::Frame
  def self.painted(window, ascii)
    frame = D::Frame.new(rows: 1, cols: 30)
    BAR.paint(frame, window, 0, true, ascii)
    frame
  end

  # The highlight of count cells of the frame's row from column from.
  #: (Carat::Domain::Frame, Integer, Integer) -> Array[Integer]
  def self.groups(frame, from, count)
    out = [0]
    out.clear
    c = from
    while c < from + count
      out << frame.cell(0, c).hl
      c += 1
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_cut_winbar")

    # Scenario: A section cut at a blank keeps no blank after the mark. The
    # 16 cells after the mark start with a blank.
    blank = painted(reading("Some title " + "z" * 15, 30), false)
    t.assert_equal(" sample.md › …" + "z" * 15, blank.row_text(0), "a section cut at a blank shows the mark and the letters after it")
    t.assert_equal([H::MARKUP_MINOR] * 16, groups(blank, 13, 16), "the mark and the letters after it are dim")
    ascii = painted(reading("Some title " + "z" * 13, 30), true)
    t.assert_equal(" sample.md > ..." + "z" * 13, ascii.row_text(0), "under ascii the cut at a blank is three dots and the letters")

    # Scenario: A section cut inside a word keeps its shape.
    word = painted(reading("A very long heading text here", 30), false)
    t.assert_equal(" sample.md › …eading text here", word.row_text(0), "a section cut inside a word keeps the mark and the end of the text")
    t.finish
  end
end

AdaptersCutWinbarTest.main if __FILE__ == $0
