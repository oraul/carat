require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The target of an angle-bracket link (markdown-reading, requirement "The
# reading view keeps the target of each link and its place"), the scenario:
# An angle-bracket target with an escaped bracket.
# The link ends where LinkTarget.close says it does, and the target kept is
# cut at the same ">", the first one a backslash does not escape, so what
# the status bar shows is what is followed.
module DomainReadingLinkAngleTest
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
    t = Carat::Testing.new("domain_reading_link_angle")

    # Rows are [label, input, expected]: the targets, then the drawn row.
    t.table([
      ["a plain angle form is cut at its bracket", "[x](<a.md>) end", "a.md / x end"],
      ["an escaped bracket stays in the target", "[x](<a\\>b>) end", "a>b / x end"],
      ["an escaped backslash does not escape the bracket", "[x](<a\\\\>) end", "a\\\\ / x end"],
      ["an escaped bracket before a title stays in the target", "[x](<a\\>b> \"t\") end", "a>b / x end"],
      ["a second link after an escaped bracket is read", "[x](<a\\>b>) [y](c.md)", "a>b|c.md / x y"]
    ]) do |text|
      read(text)
    end

    t.finish
  end
end

DomainReadingLinkAngleTest.main if __FILE__ == $0
