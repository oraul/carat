require_relative "../carat/domain/buffer"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The buffer of documentation rows (hover-docs, "Documentation markup is
# drawn in its own groups" and "The pinned split keeps the styles and
# NO_COLOR drops them"): one constructor over the rows and a typed list
# of their styles, for the hover float, the completion documentation, the
# pinned split, and the reading view.
module DomainBufferFromDocsTest
  D = Carat::Domain

  # A style for the text, one token over its first character in group.
  #: (String, Integer) -> Carat::Domain::SyntaxLine
  def self.style(text, group)
    D::SyntaxLine.new(text: text, start: 0, tokens: [0, 1, group], end_state: 0)
  end

  # The documentation of two rows, "ab" with a strong first character and
  # "cd" with an italic one.
  #: () -> Carat::Domain::DocsText
  def self.sample_docs
    doc = D::DocsText.new
    doc.add_row("ab", "", 0)
    doc.add_row("cd", "", 0)
    doc.add_span(0, 0, 1, D::Highlight::MARKUP_STRONG)
    doc.add_span(1, 0, 1, D::Highlight::MARKUP_ITALIC)
    doc
  end

  # The rows of the buffer's lines, copied into a new array as PinHover
  # copies them.
  #: (Carat::Domain::Buffer) -> Array[String]
  def self.copied(buffer)
    out = [""]
    out.clear
    i = 0
    while i < buffer.line_count
      out << buffer.line(i)
      i += 1
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_buffer_from_docs")

    # The list of styles.
    list = D::SyntaxLines.new
    t.assert_equal([0, true], [list.count, list.empty?], "a new list of styles is empty")
    list.add(style("a", D::Highlight::MARKUP_STRONG))
    list.add(style("b", D::Highlight::MARKUP_ITALIC))
    list.insert_first(style("c", D::Highlight::MARKUP_HEADING))
    t.assert_equal([3, false, [D::Highlight::MARKUP_HEADING, D::Highlight::MARKUP_STRONG, D::Highlight::MARKUP_ITALIC]], [list.count, list.empty?, [list.at(0).tokens[2], list.at(1).tokens[2], list.at(2).tokens[2]]], "the list holds its styles in order, one inserted first")

    # The constructor.
    rows = ["ab", "cd"]
    buffer = D::Buffer.from_docs(rows, sample_docs.styles)
    t.assert_equal([["ab", "cd"], true, "\n", true], [buffer.lines, buffer.path.nil?, buffer.line_ending, buffer.styled?], "a buffer from documentation holds its rows, no path, and its styles")
    t.assert_equal([[0, 1, D::Highlight::MARKUP_STRONG], [0, 1, D::Highlight::MARKUP_ITALIC]], [buffer.style_at(0, buffer.line(0)).tokens, buffer.style_at(1, buffer.line(1)).tokens], "each row has its tokens, kept for the row's own string")
    t.assert_equal(2, sample_docs.styles.count, "the documentation gives a style per row")

    # The pinned split: a copy of the rows, the same styles.
    pinned = D::Buffer.from_docs(copied(buffer), buffer.styles)
    t.assert_equal([true, [0, 1, D::Highlight::MARKUP_STRONG]], [pinned.styles.equal?(buffer.styles), pinned.style_at(0, pinned.line(0)).tokens], "a pinned buffer shares the styles of the float it was made from")

    # Without styles, or without rows.
    plain = D::Buffer.from_docs(["x"], D::SyntaxLines.new)
    t.assert_equal([false, false], [plain.styled?, D::Buffer.new(lines: ["x"], path: nil, line_ending: "\n").styled?], "an empty list of styles leaves the buffer unstyled, as a file buffer is")
    none = [""]
    none.clear
    empty = D::Buffer.from_docs(none, D::SyntaxLines.new)
    t.assert_equal([1, ""], [empty.line_count, empty.line(0)], "a buffer from no rows keeps one empty line")

    t.finish
  end
end

DomainBufferFromDocsTest.main if __FILE__ == $0
