require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The winbar of a reading view (breadcrumbs, requirement "A reading view
# shows a winbar with its section"): the file name in the text color, a
# faint separator, and the section the cursor is in in dim, on the page's
# background, the name shown once.
module AdaptersWinbarReadingTest
  D = Carat::Domain
  H = D::Highlight
  BAR = Carat::Adapters::Winbar.new(symbols: D::SymbolRequest.new)

  # The window of a reading view of path whose rows are named by outline
  # (a heading's text on its row, "" on another), the cursor on row,
  # width cells wide.
  #: (String, Array[String], Integer, Integer) -> Carat::Domain::Window
  def self.reading(path, outline, row, width)
    rows = []
    outline.each { |_| rows << "text" }
    buffer = D::Buffer.new(lines: rows, path: nil, line_ending: "\n")
    buffer.owner = D::Buffer::READING_OWNER
    buffer.title = D::Buffer::READING_TITLE + path
    buffer.outline = outline
    window = D::Window.new(buffer: buffer)
    window.width = width
    window.cursor.move_to(row, 0)
    window
  end

  # reading with the heading level of each row set (0 for a row that is no
  # heading's), the cursor on row.
  #: (String, Array[String], Array[Integer], Integer, Integer) -> Carat::Domain::Window
  def self.titled(path, outline, levels, row, width)
    window = reading(path, outline, row, width)
    window.buffer.levels = levels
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
    t = Carat::Testing.new("adapters_winbar_reading")
    outline = ["Buffer guide", "", "", "Quick facts", "", "Commands", ""]

    # breadcrumbs, scenario "The winbar names the file and the section".
    top = painted(reading("docs/sample.md", outline, 0, 30), false)
    t.assert_equal(" sample.md › Buffer guide", top.row_text(0), "a reading winbar is the file name, a separator, and the section, the path's folder left out")
    # breadcrumbs, scenario "The section follows the cursor".
    t.assert_equal(" sample.md › Quick facts", painted(reading("docs/sample.md", outline, 4, 30), false).row_text(0), "the section is the nearest heading above the cursor's row")
    t.assert_equal(" sample.md › Quick facts", painted(reading("docs/sample.md", outline, 3, 30), false).row_text(0), "and a cursor on the heading's own row names it")
    t.assert_equal(" sample.md › Commands", painted(reading("docs/sample.md", outline, 6, 30), false).row_text(0), "a cursor past the last heading names the last")

    # No heading at or above the cursor: the name alone.
    plain = painted(reading("sample.md", ["", "", "Later"], 1, 30), false)
    t.assert_equal(" sample.md", plain.row_text(0), "with no heading at or above the cursor the winbar is the file name alone")
    t.assert_equal(" sample.md", painted(reading("sample.md", [""], 0, 30), false).row_text(0), "and a view with no heading shows the name alone")

    # The name once, never the reading title.
    t.assert_equal([false, false], [top.row_text(0).include?("[reading]"), top.row_text(0).include?("docs/")], "the title's [reading] and the folder are not drawn")

    # The tones: the text color, faint, dim, on the page's background.
    t.assert_equal([H::NORMAL] + [H::MARKUP_HEADING] * 9 + [H::MARKUP_MARK] * 3 + [H::MARKUP_MINOR] * 12 + [H::NORMAL] * 5, groups(top, 0, 30), "the name is @markup.heading, the separator @markup.mark, the section @markup.heading.minor, the rest of the row Normal")

    # option.icons ascii.
    t.assert_equal(" sample.md > Buffer guide", painted(reading("docs/sample.md", outline, 0, 30), true).row_text(0), "under ascii the separator is >")

    # Cut at the window's right edge.
    t.assert_equal(" sample.md › …e", painted(reading("sample.md", outline, 0, 15), false).row_text(0), "a narrow window cuts the section from the left, the end of it after the ellipsis")

    # The buffer's side of it.
    reader = reading("docs/sample.md", outline, 0, 30).buffer
    t.assert_equal([true, "[reading] docs/sample.md", 15], [reader.reading?, reader.title, reader.reading_name_start], "a reading buffer says so and where its file name starts in its title")
    t.assert_equal([10, false], [reading("notes.md", outline, 0, 30).buffer.reading_name_start, D::Buffer.new(lines: ["x"], path: "a.txt", line_ending: "\n").reading?], "a file name with no folder starts past the prefix, and a file buffer is not a reading buffer")

    # breadcrumbs, scenario "The title stands before the first heading".
    heads = ["", "", "Buffer guide", "", "Commands", ""]
    levels = [0, 0, 1, 0, 2, 0]
    t.assert_equal(" sample.md › Buffer guide", painted(titled("sample.md", heads, levels, 0, 30), false).row_text(0), "above the first heading the section is the title")
    t.assert_equal(" sample.md › Buffer guide", painted(titled("sample.md", heads, levels, 1, 30), false).row_text(0), "on any row above the first heading too")
    t.assert_equal(" sample.md › Commands", painted(titled("sample.md", heads, levels, 4, 30), false).row_text(0), "a heading at or above the cursor still names the section")
    t.assert_equal(" sample.md > Buffer guide", painted(titled("sample.md", heads, levels, 0, 30), true).row_text(0), "the title shows under ascii with its separator")
    t.assert_equal(" sample.md › Guide", painted(titled("sample.md", ["", "Intro", "Guide"], [0, 2, 1], 0, 30), false).row_text(0), "the title is the first level-one heading, whatever comes before it")
    # breadcrumbs, scenario "A view with no title shows the name alone".
    t.assert_equal(" sample.md", painted(titled("sample.md", ["", "Commands", ""], [0, 2, 0], 0, 30), false).row_text(0), "with no level-one heading the winbar above the first heading shows the name alone")

    # breadcrumbs, scenario "A long section is cut from the left".
    long = "A very long heading text here"
    cut = painted(titled("sample.md", [long], [2], 0, 30), false)
    t.assert_equal(" sample.md › …eading text here", cut.row_text(0), "a section longer than its room is cut from the left with an ellipsis")
    t.assert_equal([H::MARKUP_MINOR] * 17, groups(cut, 13, 17), "the ellipsis and the end of the section are dim")
    t.assert_equal(" sample.md > ...ding text here", painted(titled("sample.md", [long], [2], 0, 30), true).row_text(0), "under ascii the cut is three dots")
    t.assert_equal(" sample.md › Seventeen letters", painted(titled("sample.md", ["Seventeen letters"], [2], 0, 30), false).row_text(0), "a section that fills its room exactly is not cut")
    t.assert_equal(" sample.md › …ghteen letters!!", painted(titled("sample.md", ["Eighteen letters!!"], [2], 0, 30), false).row_text(0), "a section one cell over its room is cut")

    # A file buffer keeps its winbar.
    file = D::Window.new(buffer: D::Buffer.new(lines: ["x"], path: "a.txt", line_ending: "\n"))
    file.width = 30
    t.assert_equal([" a.txt", H::TAB_LINE_NAME], [painted(file, false).row_text(0), painted(file, false).cell(0, 1).hl], "a file buffer's winbar is still its path in the tab line")

    t.finish
  end
end

AdaptersWinbarReadingTest.main if __FILE__ == $0
