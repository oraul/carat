require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# How a table of the reading view is fitted to the page (markdown-reading,
# requirement "The reading view fits a table to the measure and keeps
# identifiers whole"): a column of single words is fixed and kept whole,
# the others share the room, the table is drawn at the measure, or at the
# figure width, or as records at the measure. The rhythm of its blank rows
# is the next test's.
module DomainReadingTableFitTest
  D = Carat::Domain

  # Four short rows: every column fits at its natural width.
  SHORT = "| Code | Meaning | Retry |\n|---:|---|---|\n| 200 | OK | no |\n| 404 | Not found | no |\n| 429 | Too many requests | after `Retry-After` |\n| 503 | Unavailable | with backoff |"
  # A reference table: single-word keys and defaults, long sentences.
  REFERENCE = "| Key | Default | Description |\n|---|---|---|\n| `server.host` | `0.0.0.0` | Address the HTTP listener binds to. |\n| `server.read_timeout` | `30s` | Longest time to read a whole request, body included, before the connection is closed. |\n| `queue.backoff` | `exponential` | exponential or fixed; exponential doubles the wait after each failure, up to 10 minutes. |\n| `db.statement_timeout` | `15s` | Sent to the database on every new connection; queries running longer are cancelled by the server. |"
  # Eight columns, two of them long text.
  ENDPOINTS = "| Method | Path | Auth | Scope | Rate limit | Timeout | Idempotent | Notes |\n|---|---|---|---|---:|---:|---|---|\n| GET | `/v1/projects` | token | projects:read | 600 | 5s | yes | Paged, 50 a page; follow the next cursor. |\n| POST | `/v1/projects` | token | projects:write | 60 | 10s | with key | Send an Idempotency-Key header to retry safely. |\n| DELETE | `/v1/projects/{id}` | session | projects:admin | 10 | 30s | yes | Soft delete; restorable for 30 days. |\n| GET | `/v1/projects/{id}/builds` | token | builds:read | 600 | 5s | yes | Newest first. |\n| POST | `/v1/projects/{id}/builds` | token | builds:write | 30 | 60s | no | Starts a build and answers 202 with its id. |"
  # Four rows whose columns are all single words.
  CODES = "| Code | Name | HTTP | Retry |\n|---:|---|---:|---|\n| 1001 | `bad_request` | 400 | no |\n| 1024 | `checksum_mismatch` | 422 | no |\n| 1011 | `rate_limited` | 429 | yes |"

  # The document of a text read in an icon set in a reading window of
  # width cells, the surface DocsSurface.reading gives. A typed helper: a
  # table value is untyped, and an untyped argument widens the library
  # method it reaches for every test (docs/spinel-notes.md).
  #: (String, String, Integer) -> Carat::Domain::DocsText
  def self.page(text, set, width)
    surface = D::DocsSurface.reading(width.to_i, true)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, set.to_s, raw, limit, surface), set.to_s, limit, surface)
  end

  # The rows of a document, joined with "|", from the first row that
  # starts with head (past its spaces) and count rows long, or fewer at
  # the end.
  #: (String, String, Integer, String, Integer) -> String
  def self.slice(text, set, width, head, count)
    rows = page(text, set, width).texts
    at = 0
    at += 1 while at < rows.length && !rows[at].strip.start_with?(head.to_s)
    out = Array.new(0, "")
    i = at
    while i < rows.length && i < at + count.to_i
      out << rows[i]
      i += 1
    end
    out.join("|")
  end

  # The widest row of a document, in cells.
  #: (String, Integer) -> Integer
  def self.widest(text, width)
    rows = page(text, "unicode", width).texts
    most = 0
    i = 0
    while i < rows.length
      most = rows[i].length if rows[i].length > most
      i += 1
    end
    most
  end

  # Whether some row of the document holds the string.
  #: (String, Integer, String) -> bool
  def self.holds?(text, width, part)
    page(text, "unicode", width).texts.any? { |row| row.include?(part.to_s) }
  end

  # The spans of the first rows of a document, each as row:start+length
  # name, joined with spaces.
  #: (String, Integer, Integer) -> String
  def self.span_names(text, width, rows)
    quads = page(text, "unicode", width).spans
    out = Array.new(0, "")
    i = 0
    while i + 3 < quads.length
      out << "#{quads[i]}:#{quads[i + 1]}+#{quads[i + 2]} #{D::Highlight.name_of(quads[i + 3])}" if quads[i] < rows.to_i
      i += 4
    end
    out.join(" ")
  end

  # The margin of a reading window width cells wide, as spaces.
  #: (Integer) -> String
  def self.lead(width)
    margin = (width.to_i - 72) / 2
    margin = 2 if margin < 2
    " " * margin
  end

  # The cells before the first character of the first row.
  #: (String, Integer) -> Integer
  def self.start_of(text, width)
    row = page(text, "unicode", width).texts[0].to_s
    row.length - row.lstrip.length
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_table_fit")

    # markdown-reading, scenario "A short table keeps its natural width":
    # the columns are 4, 17, and 17 cells at the margin of 2, 4, and 14.
    short = ["Code   Meaning             Retry", "─" * 44, " 200   OK                  no", " 404   Not found           no", " 429   Too many requests   after Retry-After", " 503   Unavailable         with backoff"]
    [60, 80, 100].each do |width|
      expected = short.map { |row| lead(width) + row }.join("|")
      t.assert_equal(expected, slice(SHORT, "unicode", width, "Code", 6), "A short table keeps its natural width at #{width} columns, from the margin")
    end

    # markdown-reading, scenario "A reference table at 80 and 100 columns":
    # 72 cells, the key column 20 and the default column 11, and
    # db.statement_timeout whole.
    header = "Key                    Default       Description"
    stop = "db.statement_timeout   15s           Sent to the database on every new|" + " " * 37 + "connection; queries running longer"
    [80, 100].each do |width|
      pad = lead(width)
      t.assert_equal(pad + header + "|" + pad + "─" * 72, slice(REFERENCE, "unicode", width, "Key", 2), "A reference table at #{width} columns is 72 cells wide from the margin, its header and rule")
      t.assert_equal(pad + stop.gsub("|", "|" + pad), slice(REFERENCE, "unicode", width, "db.statement_timeout", 2), "db.statement_timeout is drawn whole at #{width} columns, the description wrapped at 35 cells")
    end

    # markdown-reading, scenario "A reference table at 60 columns": records
    # at the measure from the margin, label 11 and 2 cells, values 43.
    t.assert_equal("  Key          db.statement_timeout|  Default      15s|  Description  Sent to the database on every new|" + " " * 15 + "connection; queries running longer are|" + " " * 15 + "cancelled by the server.", slice(REFERENCE, "unicode", 60, "Key          db.statement_timeout", 5), "A reference table at 60 columns is records at the measure from the margin, db.statement_timeout whole")
    t.assert_equal("  Key          server.host|  Default      0.0.0.0|  Description  Address the HTTP listener binds to.", slice(REFERENCE, "unicode", 60, "Key          server.host", 3), "the first record of the reference table at 60 columns")

    # markdown-reading, scenario "A table of many columns is records".
    [60, 80, 100].each do |width|
      first = ["Method      GET", "Path        /v1/projects", "Auth        token", "Scope       projects:read", "Rate limit  600", "Timeout     5s", "Idempotent  yes", "Notes       Paged, 50 a page; follow the next cursor."]
      t.assert_equal(first.map { |row| lead(width) + row }.join("|"), slice(ENDPOINTS, "unicode", width, "Method", 8), "A table of many columns is records at the measure from the margin at #{width} columns")
      t.assert_equal(true, holds?(ENDPOINTS, width, "Path        /v1/projects/{id}/builds"), "a path of 24 cells is drawn whole in a record at #{width} columns")
      t.assert_equal(true, widest(ENDPOINTS, width) <= lead(width).length + (width - 4 < 72 ? width - 4 : 72), "no row of the records passes the measure at #{width} columns")
    end

    # markdown-reading, scenario "A table that needs the figure width is
    # centred": three columns of 24 cells are 78 wide, over the measure of
    # 72 and within the figure width of 96 at 100 columns; at 80 columns
    # the figure width is 76 and the table is records.
    wide = "| " + "a" * 24 + " | " + "b" * 24 + " | " + "c" * 24 + " |\n|---|---|---|\n| " + "d" * 24 + " | " + "e" * 24 + " | " + "f" * 24 + " |"
    t.assert_equal([11, 78], [start_of(wide, 100), widest(wide, 100) - 11], "A table that needs the figure width is centred, 78 cells wide from column 11 at 100 columns")
    t.assert_equal("    " + "a" * 24 + "  " + "d" * 24, slice(wide, "unicode", 80, "a" * 24, 1), "a table the figure width cannot hold is records at the margin")

    # Every column of single words is fixed, the table as wide as they are.
    expected = "    Code   Name                HTTP   Retry|    " + "─" * 39
    t.assert_equal(expected, slice(CODES, "unicode", 80, "Code", 2), "a table of single words is as wide as its columns, 39 cells, from the margin")

    # The header's group and the rule's group (markdown-reading,
    # scenario "A three-column table at 100 columns").
    t.assert_equal("0:14+4 @markup.table.head 0:21+7 @markup.table.head 0:41+5 @markup.table.head 1:14+44 @markup.mark", span_names(SHORT, 100, 2), "the header draws in @markup.table.head and the rule in @markup.mark")

    # markdown-reading, scenario "A table under ascii".
    rows = page(SHORT, "ascii", 80).texts
    t.assert_equal(["    Code   Meaning             Retry", "    " + "-" * 44, true], [rows[0], rows[1], rows.join.bytesize == rows.join.length], "the rule is drawn with - under ascii and no row holds a character above code point 127")

    t.finish
  end
end

DomainReadingTableFitTest.main if __FILE__ == $0
