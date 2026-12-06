require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The edges of the reading view (markdown-reading, requirements "The
# reading view draws fenced code as a band" and "The reading view keeps to
# one right edge"): a code band from the margin less 2 cells to the widest
# code row or the measure, its code at the margin, and no drawn character
# of prose, a list, a quote, a callout, or a record past the measure.
module DomainReadingEdgesTest
  D = Carat::Domain
  RAISE = "@markup.raise"

  # The document of a text in a window cols wide, parsed and wrapped as
  # the reading view does. A typed helper: a table value is untyped, and
  # an untyped argument widens the library method it reaches for every
  # test (docs/spinel-notes.md).
  def self.page(text, set, cols)
    surface = D::DocsSurface.reading(cols.to_i, true)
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

  # The columns of the band whose first row is row 0 of the document, as
  # "first-last", then the column its code starts at.
  def self.band_cols(doc)
    found = span_names(doc).split(" ").first.to_s
    parts = found.split(":").last.to_s.split("+")
    from = parts[0].to_s.to_i
    last = from + parts[1].to_s.to_i - 1
    "#{from}-#{last} code at #{doc.texts[0].to_s.index("x").to_i}"
  end

  # The band of a code block of one line of count x's in a window cols
  # wide: its columns and where its code starts.
  def self.band_of(count, cols)
    band_cols(page("```\n" + "x" * count.to_i + "\n```", "unicode", cols))
  end

  # The widest row of a document, in cells, among the rows that are no
  # figure.
  def self.widest(doc)
    most = 0
    row = 0
    while row < doc.count
      cells = D::DisplayWidth.text_width(doc.line(row), 0)
      most = cells if cells > most && !doc.figure?(row)
      row += 1
    end
    most
  end

  # A page of every kind of prose block the reading view draws, each long
  # enough to wrap, and a table that is drawn as records.
  def self.prose
    words = "word " * 40
    long = "w" * 100
    lines = []
    lines << "# Title #{words}"
    lines << ""
    lines << "A paragraph #{words}"
    lines << ""
    lines << "## Heading #{words}"
    lines << ""
    lines << "- bullet #{words}"
    lines << "  - nested #{words}"
    lines << "    - deeper #{words}"
    lines << "- [ ] task #{words}"
    lines << "- #{long}"
    lines << ""
    lines << "9. nine #{words}"
    lines << "10. ten #{words}"
    lines << "11. #{long}"
    lines << ""
    lines << "> quote #{words}"
    lines << "> > nested #{words}"
    lines << "> > > third #{words}"
    lines << ""
    lines << "> [!WARNING]"
    lines << "> callout #{words}"
    lines << ""
    lines << "| A | B | C | D | E | F | G | H |"
    lines << "|---|---|---|---|---|---|---|---|"
    lines << "| one #{words} | two | three | four | five | six | seven | eight |"
    lines << ""
    lines << "text[^n] #{words}"
    lines << ""
    lines << "[^n]: A note #{words}"
    lines.join("\n")
  end

  def self.main
    t = Carat::Testing.new("domain_reading_edges")

    # markdown-reading, scenario "A code band at 80 columns", and the
    # bands of the other windows: from max(2, margin - 2) to the measure
    # less the window's edge, the code at the margin.
    t.table([
      ["A code band at 80 columns: columns 2 to 77, its code at column 4", "5 80", "2-77 code at 4"],
      ["A code band at 60, 100, and 160 columns: at 60 columns 2 to 57, its code at column 2", "5 60", "2-57 code at 2"],
      ["a code band at 100 columns: columns 12 to 87, its code at column 14", "5 100", "12-87 code at 14"],
      ["a code band at 160 columns: columns 42 to 117, its code at column 44", "5 160", "42-117 code at 44"],
      ["A wide code row widens the band: 90 cells at 100 columns reach column 97, the window's edge", "90 100", "12-97 code at 14"],
      ["a code row of 90 cells at 160 columns widens the band to hold it whole", "90 160", "42-135 code at 44"],
      ["a code row of 70 cells at 80 columns leaves the band as it is", "70 80", "2-77 code at 4"]
    ]) do |spec|
      pair = spec.split(" ")
      band_of(pair[0].to_s.to_i, pair[1].to_s.to_i)
    end

    # markdown-reading, scenario "A code line wider than the band": at 60
    # columns the line wraps at the measure and the continuation row starts
    # with the mark, its code 2 cells in.
    doc = page("```\n" + "a" * 80 + "\n```", "unicode", 60)
    t.assert_equal(["  " + "a" * 56, "  ↪ " + "a" * 24], [doc.texts[0].rstrip, doc.texts[1].rstrip], "A code line wider than the band wraps at the measure and the continuation row starts with the mark, the lead of a band at the margin leaving it no cell")
    # At 100 columns a 90-cell line wraps at the band's room, 84 cells, and
    # the continuation row's mark stands in the lead, 2 cells left of its
    # code.
    doc = page("```\n" + "a" * 90 + "\n```", "unicode", 100)
    t.assert_equal(["#{" " * 14}#{"a" * 84}", "#{" " * 12}↪ #{"a" * 6}"], [doc.texts[0].rstrip, doc.texts[1].rstrip], "a code line wider than the widest the band can be wraps at its room and the mark stands in the lead")

    # markdown-reading, scenario "A band and a table are parted from the
    # text around them": the band keeps no padding row, and a band that
    # follows a paragraph is as wide as the code needs.
    doc = page("para\n\n```\nx = 1\n\nyy = 22\n```\n\nmore", "unicode", 80)
    t.assert_equal([7, "", "", "    more"], [doc.count, doc.texts[1], doc.texts[5], doc.texts[6]], "a band has no padding row above or below it, one blank row parts it from the paragraphs around it")

    # markdown-reading, scenario "The reading view keeps to one right
    # edge": no row of prose, a list, a quote, a callout, or a record is
    # wider than the margin and the measure, in any window.
    t.table([
      ["No drawn character of prose, a list, a quote, a callout, or a record passes the measure: 60 columns, 58 cells", "60 58", "within 58"],
      ["80 columns, at most 76 cells", "80 76", "within 76"],
      ["100 columns, at most 86 cells", "100 86", "within 86"],
      ["160 columns, at most 116 cells", "160 116", "within 116"]
    ]) do |spec|
      pair = spec.split(" ")
      doc = page(prose, "unicode", pair[0].to_s.to_i)
      edge = pair[1].to_s.to_i
      widest(doc) <= edge ? "within #{edge}" : "past #{edge}: #{widest(doc)}"
    end

    t.finish
  end
end

DomainReadingEdgesTest.main if __FILE__ == $0
