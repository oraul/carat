require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The end of a link's target (markdown-reading, requirement "The reading
# view keeps the target of each link and its place"), the scenario:
# A target with balanced parentheses is kept whole.
# A target holding balanced parentheses, or an angle-bracket form holding
# one, is kept whole, and the text after the link is drawn as it was.
module DomainReadingLinkParensTest
  D = Carat::Domain

  # The document of a text on the reading surface of a window cols wide.
  #: (untyped, Integer) -> Carat::Domain::DocsText # a table value is mixed
  def self.page(text, cols)
    surface = D::DocsSurface.reading(cols.to_i, true)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, "unicode", raw, limit, surface), "unicode", limit, surface)
  end

  # The targets of a text's links, joined with "|", then the first row.
  #: (untyped) -> String # a table value is mixed
  def self.read(text)
    doc = page(text, 80)
    out = []
    i = 0
    while i < doc.links.count
      out << doc.links.target(i)
      i += 1
    end
    out.join("|") + " / " + doc.line(0).strip
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_link_parens")

    # Rows are [label, input, expected]: the targets, then the drawn row.
    t.table([
      ["a plain target ends at its parenthesis", "[x](a.md) end", "a.md / x end"],
      ["balanced parentheses stay in the target", "[x](a_(b).md) end", "a_(b).md / x end"],
      ["nested parentheses stay in the target", "[x](a_(b(c)).md) end", "a_(b(c)).md / x end"],
      ["an angle form may hold a closing parenthesis", "[x](<a).md>) end", "a).md / x end"],
      ["a title after balanced parentheses is dropped", "[x](a_(b).md \"t\") end", "a_(b).md / x end"],
      ["an escaped parenthesis does not count", "[x](a\\).md) end", "a\\).md / x end"],
      ["an unbalanced target ends at the first parenthesis", "[x](a_(b.md) end", "a_(b.md / x end"],
      ["a second link after balanced parentheses is read", "[x](a_(b).md) [y](c.md)", "a_(b).md|c.md / x y"]
    ]) do |text|
      read(text)
    end

    t.finish
  end
end

DomainReadingLinkParensTest.main if __FILE__ == $0
