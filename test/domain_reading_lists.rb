require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lists of the reading view (markdown-reading, requirements "The
# reading view draws bullets and tasks with faint marks" and "The reading
# view right-aligns the numbers of an ordered list"): faint bullets,
# nested levels, hanging numbers, and task lists; and the fenced block
# of a list item (requirement "The reading view draws fenced code as a
# padded band"), a band from 2 cells left of the item's text column.
module DomainReadingListsTest
  D = Carat::Domain

  # The document of a text read as the reading view reads it in an icon
  # set at width cells with no margin, so the rows are the text's own, or
  # as a documentation float reads it. A typed helper: a table value is
  # untyped, and an untyped argument widens the library method it reaches
  # for every test (docs/spinel-notes.md).
  #: (untyped, String, Integer, bool) -> Carat::Domain::DocsText # a table value is mixed
  def self.page(text, set, width, reading)
    cells = width.to_i
    surface = reading ? D::DocsSurface.new(page: true, band: true, measure: cells, margin: 0, figure: cells) : D::DocsSurface.float(cells)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, set.to_s, raw, limit, surface), set.to_s, limit, surface)
  end

  # The spans of a document, each as row:start+length name, joined with
  # spaces.
  #: (Carat::Domain::DocsText) -> String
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

  # The rows of a text on the reading surface of a window cols wide, as the
  # reading view draws them.
  #: (String, Integer) -> Carat::Domain::DocsText
  def self.read(text, cols)
    surface = D::DocsSurface.reading(cols, true)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text, "unicode", raw, limit, surface), "unicode", limit, surface)
  end

  # The margin in a window cols wide (80, 120, and 160 columns).
  #: (Integer) -> Integer
  def self.margin_of(cols)
    return 4 if cols == 80
    cols == 120 ? 24 : 44
  end

  # The band's first cell of a top-level block: the margin less 2.
  #: (Integer) -> Integer
  def self.left_of(cols)
    margin_of(cols) - 2
  end

  # The band's last cell: min(W - 3, m + M + 1), M the measure.
  #: (Integer) -> Integer
  def self.right_of(cols)
    return 77 if cols == 80
    cols == 120 ? 97 : 117
  end

  # A row of the band of a list item's block in a window cols wide: the
  # band starts shift cells right of a top-level band (the item's text
  # column less the margin), 2 cells of inset, the code, and the label
  # ending at the measure end when there is one, 2 cells of inset after
  # it, else spaces to the band's last cell.
  #: (Integer, Integer, String, String) -> String
  def self.item_row(cols, shift, code, label)
    right = right_of(cols)
    row = " " * (left_of(cols) + shift) + "  " + code
    return row + " " * (right + 1 - row.length) if label.empty?
    row + " " * (right - 1 - label.length - row.length) + label + "  "
  end

  # The rows and the spans of a document at 40 cells, joined with " / ".
  #: (untyped) -> String # a table value is mixed
  def self.drawn(text)
    doc = page(text, "unicode", 40, true)
    "#{doc.texts.join("|")} / #{span_names(doc)}"
  end

  # The rows of a document in an icon set at width cells, joined with "|".
  #: (untyped, String, Integer) -> String # a table value is mixed
  def self.rows(text, set, width)
    page(text, set, width, true).texts.join("|")
  end

  # The rows of a documentation float at 40 cells, joined with "|".
  #: (untyped) -> String # a table value is mixed
  def self.floated(text)
    page(text, "unicode", 40, false).texts.join("|")
  end

  # A list of count ordered items, "1. a" to "N. x" with the letters
  # repeated.
  #: (Integer) -> String
  def self.numbered(count)
    out = []
    i = 1
    while i <= count
      out << "#{i}. #{(96 + i).chr}"
      i += 1
    end
    out.join("\n")
  end

  #: () -> void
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

    # markdown-reading, scenario "A code block in a list item stands on
    # the item's column": the band runs from the item's text column less
    # 2 to the band's last cell, its code on the text column, the label at
    # the measure end.
    block = "- a list item that holds a block:\n\n  ```sh\n  make test-one T=test/domain_motion.rb\n  ```\n\n- the next item"
    [80, 120, 160].each do |cols|
      margin = margin_of(cols)
      doc = read(block, cols)
      shown = [" " * margin + "\u2022  a list item that holds a block:", "", item_row(cols, 3, "", ""), item_row(cols, 3, "make test-one T=test/domain_motion.rb", "sh"), item_row(cols, 3, "", ""), "", " " * margin + "\u2022  the next item"]
      t.assert_equal(shown, doc.texts, "the block of a list item has its code on the item's text column, 3 cells in, at #{cols} columns")
      width = right_of(cols) - left_of(cols) - 2
      t.assert_equal([left_of(cols) + 3, width, D::Highlight::MARKUP_RAISE, right_of(cols) - 3, 2, D::Highlight::MARKUP_BAND_LABEL], doc.tokens_of(3), "its band runs from the column 2 cells left of the item's text to the band's last cell, the label at the measure end, at #{cols} columns")
    end

    # The item's indent is stripped from every code row up to the fence
    # line's own indent, deeper indentation stays.
    doc = read("- item\n\n  ```ruby\n  def a\n    b\n  end\n  ```", 80)
    t.assert_equal([" " * 4 + "\u2022  item", "", item_row(80, 3, "", ""), item_row(80, 3, "def a", "ruby"), item_row(80, 3, "  b", ""), item_row(80, 3, "end", ""), item_row(80, 3, "", "")], doc.texts, "the item's indent is stripped from every code row, a deeper indent stays")

    # A fence reads as one up to 3 spaces of indent (fence?), so a block
    # under a nested item, which stands in the top item's text, belongs to
    # the top item, as does one under an ordered item.
    doc = read("- a\n  - b\n\n  ```sh\n  echo\n  ```", 80)
    t.assert_equal([" " * 4 + "\u2022  a", " " * 7 + "\u25E6  b", "", item_row(80, 3, "", ""), item_row(80, 3, "echo", "sh"), item_row(80, 3, "", "")], doc.texts, "a block under a nested item stands on the top item's text column")
    doc = read("1. step\n\n   ```sh\n   x\n   ```", 80)
    t.assert_equal([" " * 4 + "1. step", "", item_row(80, 3, "", ""), item_row(80, 3, "x", "sh"), item_row(80, 3, "", "")], doc.texts, "a block under an ordered item stands on its text column")
    t.assert_equal([5, 73, D::Highlight::MARKUP_RAISE, 74, 2, D::Highlight::MARKUP_BAND_LABEL], doc.tokens_of(3), "its band starts 2 cells left of that column")

    # A fence with no indent after a list is no item's block.
    doc = read("- a\n\n```sh\nx\n```", 80)
    t.assert_equal([" " * 4 + "\u2022  a", "", item_row(80, 0, "", ""), item_row(80, 0, "x", "sh"), item_row(80, 0, "", "")], doc.texts, "a block that is not indented after a list stands on the page's own band")

    # A wrapped row of a list item's block hangs from the text column, its
    # room the cells to the measure end.
    doc = read("- a\n\n  ```\n  " + "x" * 90 + "\n  ```", 80)
    t.assert_equal([" " * 4 + "\u2022  a", "", item_row(80, 3, "", ""), item_row(80, 3, "x" * 69, ""), " " * 5 + "\u21AA " + "x" * 21 + " " * 50, item_row(80, 3, "", "")], doc.texts, "a row wider than the item's room wraps at the measure end, its continuation under the mark at the band's first cell")

    t.finish
  end
end

DomainReadingListsTest.main if __FILE__ == $0
