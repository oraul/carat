require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The cells of a table (markdown-reading, requirement "The reading view
# draws tables with no frame"): a row sliced into cells at its unescaped
# pipes, and the cut-finding loop that a table cell and a wrapped row
# share, MarkdownText.cut_piece.
module DomainTableCellsTest
  D = Carat::Domain

  # The cells of a table line, joined with "/". A typed helper: a table
  # value is untyped, and an untyped argument widens the library method
  # it reaches for every test (docs/spinel-notes.md).
  #: (untyped) -> String # a table value is mixed
  def self.cells(line)
    D::MarkdownText.split_cells(line.to_s).join("/")
  end

  # Where the piece of a text starting at byte from, column col, with used
  # cells taken, is cut at width cells, its prefix prefix bytes: the cut's
  # byte and column and where the next piece starts, joined with ",". A
  # typed helper, as cells is.
  #: (untyped, untyped, untyped, untyped, untyped, untyped) -> String # a table value is mixed
  def self.cut(text, from, col, used, width, prefix)
    D::MarkdownText.cut_piece(text.to_s, from.to_i, col.to_i, used.to_i, width.to_i, prefix.to_i).join(",")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_table_cells")

    # Rows are [label, line, cells joined with "/"].
    t.table([
      ["a row between pipes is its cells, stripped", "| a | b |", "a/b"],
      ["a row with no outer pipe is its cells", "a | b", "a/b"],
      ["an escaped pipe stays in its cell", "| a \\| b | c |", "a \\| b/c"],
      ["an empty first cell is kept", "|| x |", "/x"],
      ["an empty middle cell is kept", "| a | | b |", "a//b"],
      ["a last empty cell before the closing pipe is kept", "| a | |", "a/"],
      ["a trailing pipe ends the last cell", "a |", "a"],
      ["a multi-byte cell is whole", "| é | 日本 |", "é/日本"],
      ["spaces around the line are dropped", "   | a | b   ", "a/b"],
      ["an empty line is one empty cell", "", ""]
    ]) do |line|
      cells(line)
    end

    # Rows are [label, [text, from, col, used, width, prefix], the cut's
    # byte, column, and the next piece's byte and column].
    t.table([
      ["a piece cuts at its last space before the width", ["ab cd efg", 0, 0, 0, 7, 0], "5,5,6,6"],
      ["a word longer than the width is cut on a character", ["abcdefgh", 0, 0, 0, 3, 0], "3,3,3,3"],
      ["a rest that fits is no cut: it ends at the text's end", ["ab cd", 0, 0, 0, 7, 0], "5,5,5,5"],
      ["cells already used by a hang leave less room", ["ab cd efg", 6, 6, 4, 5, 0], "7,7,7,7"],
      ["a space after used cells fits when the rest does", ["ab cd efg", 6, 6, 2, 5, 0], "9,9,9,9"],
      ["a space inside the prefix is no break: a prefix of 0 breaks there", ["│ abcdef", 0, 0, 0, 4, 0], "3,1,4,2"],
      ["a prefix of 4 bytes keeps the bar with the word", ["│ abcdef", 0, 0, 0, 4, 4], "6,4,6,4"],
      ["a wide character takes two cells", ["日本語日本語", 0, 0, 0, 5, 0], "6,2,6,2"],
      ["the cut is at the first of two spaces", ["ab  cd", 0, 0, 0, 3, 0], "2,2,3,3"],
      ["a leading space is no break", [" abcdef", 0, 0, 0, 4, 0], "4,4,4,4"]
    ]) do |input|
      cut(input[0], input[1], input[2], input[3], input[4], input[5])
    end

    t.finish
  end
end

DomainTableCellsTest.main if __FILE__ == $0
