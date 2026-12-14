require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Search in the reading view (markdown-reading, requirement "The reading
# view searches the drawn text"): the whole editor over MemoryFiles, /, ?,
# n, and N typed in a reading view, the cell each leaves the cursor on, the
# markup, the margin, and a wrapped row's mark never matching, the match
# count at the right of the command line, the tones under the search tint,
# and the last search kept over a rebuild.
module UseCasesReadingSearchTest
  # A page with one needle in each kind of block: strong text, a link's
  # text, a list item, a callout, a table cell, a record, and a code row
  # long enough to wrap in its band.
  #: () -> String
  def self.page
    ["# Search page", "",
     "A paragraph with **strongneedle** and a [linkneedle](target.md) here.", "",
     "- itemneedle one", "- item two", "",
     "> [!WARNING]", "> calloutneedle text", "",
     "| Name | Note |", "|---|---|", "| alpha | cellneedle |", "",
     "| Method | Path | Auth | Scope | Rate limit | Timeout | Idempotent | Notes |",
     "|---|---|---|---|---:|---:|---|---|",
     "| GET | `/v1/projects` | token | projects:read | 600 | 5s | yes | recordneedle paged |", "",
     "```ruby",
     "puts \"codeneedle\" + \"" + "x" * 90 + "\"",
     "```", ""].join("\n")
  end

  # A 40 by 80 editor on notes.md, its reading view shown with the cursor
  # on the first row.
  #: () -> Carat::Doubles::EditorHarness
  def self.view
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", page)
    h = Carat::Doubles::EditorHarness.default(files, 40, 80)
    h.open("notes.md")
    h.type("<Space>dr")
    h
  end

  # The run of letters the cursor stands in or at the start of.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.word_at(h)
    at = h.cursor
    line = h.lines[at[0].to_i]
    from = at[1].to_i
    from -= 1 while from > 0 && line.slice(from - 1, 1).to_s.match?(/[a-z]/)
    to = at[1].to_i
    to += 1 while to < line.length && line.slice(to, 1).to_s.match?(/[a-z]/)
    line.slice(from, to - from).to_s
  end

  # The pattern typed from the first row, the cells under the cursor,
  # as many as the pattern has.
  #: (String) -> String
  def self.found(pattern)
    h = view
    h.type("gg/#{pattern}<CR>")
    at = h.cursor
    h.lines[at[0].to_i].slice(at[1].to_i, pattern.length).to_s
  end

  # The pattern typed from the first row, the start of the message.
  #: (String) -> String
  def self.said(pattern)
    h = view
    h.type("gg/#{pattern}<CR>")
    h.message.slice(0, 4).to_s
  end

  # The screen row and column of the first cell of the word.
  #: (Carat::Doubles::EditorHarness, String) -> Array[Integer]
  def self.place(h, word)
    rows = h.screen
    i = 0
    while i < rows.length
      at = rows[i].index(word)
      return [i, at.to_i] unless at.nil?
      i += 1
    end
    [-1, 0]
  end

  # The highlight ids of the cells from..to of the word's drawn cells.
  #: (Carat::Doubles::EditorHarness, String, Integer, Integer) -> Array[Integer]
  def self.tones(h, word, from, to)
    spot = place(h, word)
    out = []
    col = spot[1] + from
    while col < spot[1] + to
      out << h.frame.hl_at(spot[0], col)
      col += 1
    end
    out
  end

  # The highlight ids of the first four cells of the word's row.
  #: (Carat::Doubles::EditorHarness, String) -> Array[Integer]
  def self.edge_tones(h, word)
    spot = place(h, word)
    out = []
    col = 0
    while col < 4
      out << h.frame.hl_at(spot[0], col)
      col += 1
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_reading_search")
    search = Carat::Domain::Highlight::SEARCH

    # The drawn text is what a search reads: a word of any block matches
    # where it is drawn, and a phrase matches across the places the markup
    # stood.
    # markdown-reading, scenario "A word of any block is found where it is drawn".
    # markdown-reading, scenario "A phrase runs across the markup".
    t.cases([
      ["a word inside strong text matches at its drawn column", ["strongneedle"], "strongneedle"],
      ["a phrase matches across the strong and link marks", ["strongneedle and a linkneedle"], "strongneedle and a linkneedle"],
      ["a link's text matches", ["linkneedle"], "linkneedle"],
      ["a list item matches", ["itemneedle"], "itemneedle"],
      ["a callout matches", ["calloutneedle"], "calloutneedle"],
      ["a table cell matches", ["cellneedle"], "cellneedle"],
      ["a record matches", ["recordneedle"], "recordneedle"],
      ["a code row of a band matches", ["codeneedle"], "codeneedle"]
    ]) do |input|
      found(input[0].to_s)
    end

    # The markup is not drawn, so it is never found.
    # markdown-reading, scenario "The markup never matches".
    t.cases([
      ["the strong marks never match", ["\\*\\*"], "E486"],
      ["a link's brackets and parentheses never match", ["]("], "E486"],
      ["a link's target never matches", ["target.md"], "E486"],
      ["a fence line never matches", ["```"], "E486"],
      ["a callout's tag never matches", ["\\[!WARNING"], "E486"],
      ["a table's separator row never matches", ["|---"], "E486"]
    ]) do |input|
      said(input[0].to_s)
    end

    # The margin and a wrapped row's mark are no text: nothing starting
    # there is found, and a space between two words still is.
    # markdown-reading, scenario "The margin and the wrap mark never match".
    t.cases([
      ["a match at the start of a row is in the margin and is not found", ["^ "], "E486"],
      ["the wrap mark of a band row is not found", ["↪"], "E486"],
      ["the blanks that pad a band row are not found", [" $"], "E486"]
    ]) do |input|
      said(input[0].to_s)
    end
    h = view
    h.type("gg/ <CR>")
    at = h.cursor
    t.assert_equal(true, h.lines[at[0].to_i].slice(0, at[1].to_i).to_s.strip.length > 0, "a space between two words is found inside the text")

    # The count: n and N step through the matches and the count stands dim
    # at the right of the command line, ending one cell before the edge,
    # wrapping as everywhere; it goes when the cursor moves off the match.
    # markdown-reading, scenario "The match count".
    h = view
    h.type("gg/needle<CR>")
    t.assert_equal(true, h.message_row.end_with?("[1/7]"), "the first match shows [1/7]")
    t.assert_equal(79, h.row(h.frame.rows - 1).length, "the count ends one cell before the right edge")
    t.assert_equal(Carat::Domain::Highlight::MESSAGE_DIM, h.frame.hl_at(39, 74), "the count is dim")
    h.type("n")
    t.assert_equal([true, "linkneedle"], [h.message_row.end_with?("[2/7]"), word_at(h)], "n goes to the next match and its count")
    h.type("N")
    t.assert_equal([true, "strongneedle"], [h.message_row.end_with?("[1/7]"), word_at(h)], "N goes back and its count")
    h.type("N")
    t.assert_equal([true, true, "codeneedle"], [h.message_row.end_with?("[7/7]"), h.message_row.start_with?("search hit TOP"), word_at(h)], "N from the first match wraps to the last with the wrap message")
    h.type("n")
    t.assert_equal([true, true], [h.message_row.end_with?("[1/7]"), h.message_row.start_with?("search hit BOTTOM")], "n from the last match wraps to the first")
    h.type("j")
    t.assert_equal(false, h.message_row.include?("["), "the count goes when the cursor leaves the match")
    h = view
    h.type("G?needle<CR>")
    t.assert_equal([true, "codeneedle"], [h.message_row.end_with?("[7/7]"), word_at(h)], "? searches backward and shows its count")
    h.type("n")
    t.assert_equal(true, h.message_row.end_with?("[6/7]"), "n after ? goes on backward")

    # The tint: the cells of a match take the Search group, every other
    # cell of the row keeps its tone, and the margin is never tinted.
    # markdown-reading, scenario "The tint covers the match only".
    h = view
    strong = tones(h, "strongneedle", 0, 6)
    link = tones(h, "linkneedle", 0, 4)
    h.type("gg/needle<CR>2n")
    t.assert_equal([strong, [search, search, search, search, search, search]], [tones(h, "strongneedle", 0, 6), tones(h, "strongneedle", 6, 12)], "a match in strong text is tinted and its strong part keeps its tone")
    t.assert_equal([link, [search, search, search, search, search, search]], [tones(h, "linkneedle", 0, 4), tones(h, "linkneedle", 4, 10)], "a match in a link is tinted and its link part keeps its tone")
    h = view
    bar = edge_tones(h, "itemneedle")
    h.type("gg/ <CR>")
    t.assert_equal(bar, edge_tones(h, "itemneedle"), "the margin of a row stays untinted when the pattern is a space")

    # A rebuild keeps the last search: n goes on from the cursor.
    # markdown-reading, scenario "A rebuild keeps the last search".
    h = view
    h.type("gg/needle<CR>2n")
    h.resize(40, 70)
    h.wait
    h.type("n")
    t.assert_equal(["/needle", "itemneedle"], [h.message.slice(0, 7).to_s, word_at(h)], "n after a rebuild goes on with the last pattern from the cursor")

    t.finish
  end
end

UseCasesReadingSearchTest.main if __FILE__ == $0
