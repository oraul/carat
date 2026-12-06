require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lists of the reading view (markdown-reading, requirements "The
# reading view draws bullets and tasks with faint marks" and "The reading
# view right-aligns the numbers of an ordered list"): faint bullets,
# nested levels, hanging numbers, and task lists.
module DomainReadingListsTest
  D = Carat::Domain

  # The document of a text read as the reading view reads it in an icon
  # set at width cells with no margin, so the rows are the text's own, or
  # as a documentation float reads it. A typed helper: a table value is
  # untyped, and an untyped argument widens the library method it reaches
  # for every test (docs/spinel-notes.md).
  def self.page(text, set, width, reading)
    cells = width.to_i
    surface = reading ? D::DocsSurface.new(page: true, band: true, measure: cells, margin: 0, figure: cells) : D::DocsSurface.float(cells)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, set.to_s, raw, limit, surface), set.to_s, limit, surface)
  end

  # The spans of a document, each as row:start+length name, joined with
  # spaces.
  def self.span_names(doc)
    quads = doc.spans
    out = []
    i = 0
    while i + 3 < quads.length
      out << "#{quads[i]}:#{quads[i + 1]}+#{quads[i + 2]} #{D::Highlight.name_of(quads[i + 3])}"
      i += 4
    end
    out.join(" ")
  end

  # The rows and the spans of a document at 40 cells, joined with " / ".
  def self.drawn(text)
    doc = page(text, "unicode", 40, true)
    "#{doc.texts.join("|")} / #{span_names(doc)}"
  end

  # The rows of a document in an icon set at width cells, joined with "|".
  def self.rows(text, set, width)
    page(text, set, width, true).texts.join("|")
  end

  # The rows of a documentation float at 40 cells, joined with "|".
  def self.floated(text)
    page(text, "unicode", 40, false).texts.join("|")
  end

  # A list of count ordered items, "1. a" to "N. x" with the letters
  # repeated.
  def self.numbered(count)
    out = []
    i = 1
    while i <= count
      out << "#{i}. #{(96 + i).chr}"
      i += 1
    end
    out.join("\n")
  end

  def self.main
    t = Carat::Testing.new("domain_reading_lists")

    # Rows are [label, document, rows and spans].
    t.table([
      # markdown-reading, scenario "A bullet list nests up to four levels".
      ["A bullet list nests up to four levels, a fifth drawn at the fourth", "- a\n  - b\n    - c\n      - d\n        - e", "•  a|   ◦  b|      ◦  c|         ◦  d|         ◦  e / 0:0+1 @markup.mark 1:3+1 @markup.mark 2:6+1 @markup.mark 3:9+1 @markup.mark 4:9+1 @markup.mark"],
      ["a nested level is told by the items it is inside of, not by its spaces", "- a\n    - b\n        - c", "•  a|   ◦  b|      ◦  c / 0:0+1 @markup.mark 1:3+1 @markup.mark 2:6+1 @markup.mark"],
      ["a list after a paragraph starts again at the first level, a blank row parting each block", "- a\n  - b\ntext\n  - c", "•  a|   ◦  b||text||•  c / 0:0+1 @markup.mark 1:3+1 @markup.mark 5:0+1 @markup.mark"],
      ["a blank row between items stays one row", "- a\n\n- b", "•  a||•  b / 0:0+1 @markup.mark 2:0+1 @markup.mark"],
      ["a blank row between lists stays one row", "- a\n\ntext\n\n* b", "•  a||text||•  b / 0:0+1 @markup.mark 4:0+1 @markup.mark"],
      ["an item's inline marks are drawn after its mark", "- **a** `b`", "•  a b / 0:0+1 @markup.mark 0:3+1 @markup.strong 0:5+1 @markup.raise"],
      # markdown-reading, scenario "An ordered list aligns its numbers".
      ["An ordered list aligns its numbers: 9. under 10., its numbers dim", numbered(10), " 1. a| 2. b| 3. c| 4. d| 5. e| 6. f| 7. g| 8. h| 9. i|10. j / 0:1+2 @markup.heading.minor 1:1+2 @markup.heading.minor 2:1+2 @markup.heading.minor 3:1+2 @markup.heading.minor 4:1+2 @markup.heading.minor 5:1+2 @markup.heading.minor 6:1+2 @markup.heading.minor 7:1+2 @markup.heading.minor 8:1+2 @markup.heading.minor 9:0+3 @markup.heading.minor"],
      ["a list of nine items keeps one-digit numbers, its text at the bullet-text column", "1. a\n2. b", "1. a|2. b / 0:0+2 @markup.heading.minor 1:0+2 @markup.heading.minor"],
      ["a later list is aligned apart from the one before it", "1. a\n\ntext\n\n10. b", "1. a||text||10. b / 0:0+2 @markup.heading.minor 4:0+3 @markup.heading.minor"],
      ["a nested ordered list is aligned apart from its parent", "- a\n  1. b\n  2. c", "•  a|   1. b|   2. c / 0:0+1 @markup.mark 1:3+2 @markup.heading.minor 2:3+2 @markup.heading.minor"],
      ["a closing parenthesis stays the number's delimiter", "1) a", "1) a / 0:0+2 @markup.heading.minor"],
      # markdown-reading, scenario "A task list".
      ["A task list: an open task on the mark, a done one dim with its text", "- [ ] open\n- [x] done\n- [X] big", "○  open|✓  done|✓  big / 0:0+1 @markup.mark 1:0+7 @markup.heading.minor 2:0+6 @markup.heading.minor"],
      ["a task mark with no text still draws", "- [ ]\n- [x]", "○|✓ / 0:0+1 @markup.mark 1:0+1 @markup.heading.minor"],
      ["a bracket pair with no space after it is text", "- [x]text\n- [y] z", "•  [x]text|•  [y] z / 0:0+1 @markup.mark 1:0+1 @markup.mark"],
      ["a task inside a nested list takes its level", "- a\n  - [ ] b", "•  a|   ○  b / 0:0+1 @markup.mark 1:3+1 @markup.mark"]
    ]) do |text|
      drawn(text)
    end

    # markdown-reading, scenario "A wrapped item hangs under its text".
    t.table([
      ["A wrapped item hangs under its text", "- " + "word " * 8, "•  word word word word word word|   word word"],
      ["a wrapped ordered item hangs under its text", "1. " + "word " * 8, "1. word word word word word word|   word word"]
    ]) do |text|
      rows(text, "unicode", 35)
    end

    # The row of a wide list's wrapped item, from its second row on.
    wrapped = rows(numbered(10) + "\n11. " + "word " * 8, "unicode", 35).split("|")
    t.assert_equal(["11. word word word word word word", "    word word"], [wrapped[wrapped.length - 2], wrapped[wrapped.length - 1]], "an ordered item of a list with two-digit numbers hangs at its text column, 4 cells in")

    # markdown-reading, scenario "List marks under ascii" and "The ascii
    # set draws plain characters".
    t.table([
      ["List marks under ascii: *, -, o, and x", "- a\n  - b\n\n- [ ] c\n- [x] d", "*  a|   -  b||o  c|x  d"],
      ["The ascii set draws plain characters in a list of ordered items too", "1. a\n   - b", "1. a|   -  b"]
    ]) do |text|
      rows(text, "ascii", 40)
    end
    ascii = rows("# T\n\n- a\n  - b\n\n- [ ] c\n- [x] d\n\n1. e\n\n> q\n\n---\n\n```\nx\n```", "ascii", 40)
    t.assert_equal(true, ascii.bytesize == ascii.length && !ascii.empty?, "The ascii set draws plain characters: a reading document under the ascii set holds no code point above 127")

    # The documentation floats keep their bullets and their indentation.
    t.table([
      ["a float keeps its bullet and its indentation", "- a\n  - b\n1. c", "• a|  • b|1. c"],
      ["a float draws no task mark", "- [ ] a", "• [ ] a"]
    ]) do |text|
      floated(text)
    end

    t.finish
  end
end

DomainReadingListsTest.main if __FILE__ == $0
