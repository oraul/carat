require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The edges of the reading view (markdown-reading, requirements "The
# reading view draws fenced code as a band" and "The reading view keeps to
# one right edge"): a code band from the margin less 2 cells to the
# measure end plus 2, whatever its widest code row, its code at the
# margin, and no drawn character of prose, a list, a quote, a callout, or
# a record past the measure.
module DomainReadingEdgesTest
  D = Carat::Domain
  RAISE = "@markup.raise"

  # The document of a text in a window cols wide, parsed and wrapped as
  # the reading view does. A typed helper: a table value is untyped, and
  # an untyped argument widens the library method it reaches for every
  # test (docs/spinel-notes.md).
  #: (String, String, Integer) -> Carat::Domain::DocsText
  def self.page(text, set, cols)
    surface = D::DocsSurface.reading(cols.to_i, true)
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

  # The columns of the band whose first row is row 0 of the document, as
  # "first-last", then the column its code starts at.
  #: (Carat::Domain::DocsText) -> String
  def self.band_cols(doc)
    found = span_names(doc).split(" ").first.to_s
    parts = found.split(":").last.to_s.split("+")
    from = parts[0].to_s.to_i
    last = from + parts[1].to_s.to_i - 1
    "#{from}-#{last} code at #{doc.texts[1].to_s.index("x").to_i}"
  end

  # The band of a code block of one line of count x's in a window cols
  # wide: its columns and where its code starts.
  #: (Integer, Integer) -> String
  def self.band_of(count, cols)
    band_cols(page("```\n" + "x" * count.to_i + "\n```", "unicode", cols))
  end

  # The edge-case document of the code bands: a line wider than any
  # window, a block in a list item, a block with a language, one with
  # none, one holding a blank line, and two back to back.
  EDGE = "# Edge cases for code bands\n\nA block whose longest line is wider than the window:\n\n```ruby\nconfig = Carat::Config.load(path: \"/etc/carat/caratrc\", strict: true, fallback: Carat::Config::DEFAULTS, on_error: ->(e) { warn(e.message) })\n```\n\n- a list item that holds a block:\n\n  ```sh\n  make test-one T=test/domain_motion.rb\n  ```\n\n- the next item\n\nA one-line block with a language:\n\n```json\n{\"theme\": \"carat-dark\"}\n```\n\nA block with no language:\n\n```\nplain text in a fence\nsecond line\n```\n\nA block with one blank line inside:\n\n```ruby\ndef a\nend\n\ndef b\nend\n```\n\nTwo blocks back to back:\n\n```sh\necho one\n```\nthen one paragraph line\n```sh\necho two\n```"

  # The columns of the raise bands of the edge-case document in a window
  # cols wide, each distinct "first-last" once in the order they first
  # appear, then how many band rows are not as wide as their band or leave
  # their last 2 cells holding code, then where the config line, the list
  # item's code, and its label start.
  #: (Integer) -> String
  def self.edge_report(cols)
    doc = page(EDGE, "unicode", cols)
    seen = []
    wrong = 0
    row = 0
    while row < doc.count
      tokens = doc.tokens_of(row)
      k = 0
      while k + 2 < tokens.length
        if tokens[k + 2] == D::Highlight::MARKUP_RAISE
          last = tokens[k] + tokens[k + 1] - 1
          seen << "#{tokens[k]}-#{last}" unless seen.include?("#{tokens[k]}-#{last}")
          text = doc.texts[row]
          wrong += 1 if text.length != last + 1 || text.byteslice(text.bytesize - 2, 2) != "  "
        end
        k += 3
      end
      row += 1
    end
    make = 0
    flag = 0
    config = 0
    row = 0
    while row < doc.count
      text = doc.texts[row]
      config = text.index("config").to_i if text.include?("config =")
      if text.include?("make test-one")
        make = text.index("make").to_i
        flag = text.rindex("sh").to_i
      end
      row += 1
    end
    "#{seen.join(" ")} | #{wrong} rows wrong | config at #{config}, make at #{make}, sh at #{flag}"
  end

  # The widest row of a document, in cells, among the rows that are no
  # figure.
  #: (Carat::Domain::DocsText) -> Integer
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
  #: () -> String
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

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_edges")

    # markdown-reading, scenario "A code band at 80 columns", and the
    # bands of the other windows: from max(2, margin - 2) to the measure
    # less the window's edge, the code at the margin.
    t.table([
      ["A code band at 80 columns: columns 2 to 77, its code at column 4", "5 80", "2-77 code at 4"],
      ["A code band at 60, 100, and 160 columns: at 60 columns 2 to 57, its code at column 4", "5 60", "2-57 code at 4"],
      ["a code band at 100 columns: columns 12 to 87, its code at column 14", "5 100", "12-87 code at 14"],
      ["a code band at 160 columns: columns 42 to 117, its code at column 44", "5 160", "42-117 code at 44"],
      ["A wide code row leaves the band as it is: 90 cells at 100 columns keep it to column 87", "90 100", "12-87 code at 14"],
      ["a code row of 90 cells at 160 columns leaves the band at 42 to 117", "90 160", "42-117 code at 44"],
      ["a code row of 70 cells at 80 columns leaves the band as it is", "70 80", "2-77 code at 4"],
      ["a code row of 90 cells at 60 columns wraps inside the band, its code at column 4", "90 60", "2-57 code at 4"]
    ]) do |spec|
      pair = spec.split(" ")
      band_of(pair[0].to_s.to_i, pair[1].to_s.to_i)
    end

    # markdown-reading, scenario "A code line wider than the band": at 60
    # columns the code stands from cell 4 to 55, 2 cells of inset on each
    # side, so the line wraps after 52 cells and the continuation row
    # starts with the mark in the band's first cell.
    doc = page("```\n" + "a" * 80 + "\n```", "unicode", 60)
    t.assert_equal(["    " + "a" * 52, "  ↪ " + "a" * 28], [doc.texts[1].rstrip, doc.texts[2].rstrip], "A code line wider than the band wraps at the band's last code cell, 55 at 60 columns, and the continuation row starts with the mark")

    # markdown-reading, scenario "A code band at 60, 100, and 160 columns"
    # and "A code block in a list item stands on the item's column": the
    # edge-case document, every band of one width whatever its window,
    # 2 cells of inset on each side. At 60 columns the margin is 2, and
    # the item's text column 5: its band starts at 3, its code at 5.
    t.table([
      ["60 columns: the bands are 2 to 57, the list item's 3 to 57, its code at 5 and its label ending at 55", "60", "2-57 3-57 | 0 rows wrong | config at 4, make at 5, sh at 54"],
      ["80 columns: the bands are 2 to 77, the list item's 5 to 77, its code at 7 and its label ending at 75", "80", "2-77 5-77 | 0 rows wrong | config at 4, make at 7, sh at 74"],
      ["100 columns: the bands are 12 to 87, the list item's 15 to 87", "100", "12-87 15-87 | 0 rows wrong | config at 14, make at 17, sh at 84"],
      ["120 columns: the bands are 22 to 97, the list item's 25 to 97", "120", "22-97 25-97 | 0 rows wrong | config at 24, make at 27, sh at 94"],
      ["160 columns: the bands are 42 to 117, the list item's 45 to 117", "160", "42-117 45-117 | 0 rows wrong | config at 44, make at 47, sh at 114"]
    ]) do |cols|
      edge_report(cols.to_s.to_i)
    end
    # At 100 columns a 90-cell line wraps at the measure end, 72 cells in,
    # and the continuation row's mark stands in the lead, 2 cells left of
    # its code.
    doc = page("```\n" + "a" * 90 + "\n```", "unicode", 100)
    t.assert_equal(["#{" " * 14}#{"a" * 72}", "#{" " * 12}↪ #{"a" * 18}"], [doc.texts[1].rstrip, doc.texts[2].rstrip], "a code line wider than the band wraps at the measure end and the mark stands in the lead")

    # markdown-reading, scenario "A band and a table are parted from the
    # text around them": the band holds a fill row above and below, and a band that
    # follows a paragraph is as wide as any other.
    doc = page("para\n\n```\nx = 1\n\nyy = 22\n```\n\nmore", "unicode", 80)
    t.assert_equal([9, "", "", "    more"], [doc.count, doc.texts[1], doc.texts[7], doc.texts[8]], "a band has a fill row above and below it, one blank row beyond each parts it from the paragraphs around it")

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
