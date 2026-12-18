require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The token keys of a container's log tab (containers, requirement "The
# token keys search the whole token of the log"): * searches forward and #
# backward for the whole token under the cursor, the run of ASCII letters,
# digits, and . : / _ - read from its source line, as a literal whole
# token, so a request id is one token where the global * takes a word; the
# count shows, the matches are tinted, n and N go on from it, a jump off
# the last row pauses the follow, and a blank cell names no token; outside
# the log tab * keeps its meaning.
module EditorContainersLogTokenTest
  ID = "0123456789ab"
  RID = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38]"
  FRAME = "app/services/payment_gateway/client.rb:88:in"

  # The page, by source: 0 an INFO line, 1 the id after ERROR, 2 the id in
  # brackets and a frame long enough to wrap at 80 columns, 3 the id and
  # another frame, 4 the frame again, short, 5 the id with a digit more,
  # 6 the id after WARN, 7 two blanks between words, 8 a last line.
  #: () -> Array[String]
  def self.lines
    [
      "INFO booted",
      "ERROR #{RID} PaymentGateway::TimeoutError",
      "#{RID} #{FRAME} 'PaymentGateway::Client#post'",
      "#{RID} app/services/payments/capture.rb:27:in 'x'",
      "at #{FRAME}",
      "INFO 0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e389 is another id",
      "WARN #{RID} done",
      "INFO a  b",
      "INFO last"
    ]
  end

  # An editor of rows by cols over a file of two words and the containers
  # plugin with one container, its logs open in a tab and holding the page,
  # the cursor on its first row.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.opened(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "ab.cd ab\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    page = lines
    i = 0
    while i < page.length
      h.containers.push_line(ID, page[i])
      i += 1
    end
    h.wait
    h.type("gg")
    h
  end

  # The page of the log the tab shows.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::ContainerListener::LogPage
  def self.page(h)
    h.assembly.logs.page_of(h.buffer.id)
  end

  # Puts the cursor on the row of the source, offset rows below its first
  # row, at col.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> void
  def self.go(h, source, offset, col)
    h.type("gg")
    row = page(h).row_of(source) + offset
    h.type("#{row}j") if row > 0
    h.type("#{col}l") if col > 0
    nil
  end

  # Where the cursor is: its source line and its column in the row.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.at(h)
    "#{page(h).source_at(h.cursor[0])}:#{h.cursor[1]}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_token")

    # Scenario "A star searches the whole token": on the request id of source 1
    # (cell 10) * lands on the id of source 2, then of source 3 and of source 6
    # (the id and a digit of source 5 is another token), then wraps to source 1.
    h = opened(24, 80)
    go(h, 1, 0, 10)
    h.type("*")
    t.assert_equal("2:1", at(h), "* on the id lands on the id of the next line, not on a word of it")
    t.assert_equal(true, h.message_row.end_with?("[2/4]"), "the count shows the id's place among the 4 matches")
    h.type("*")
    t.assert_equal("3:1", at(h), "* again lands on the next id")
    h.type("*")
    t.assert_equal("6:6", at(h), "* skips the id with another digit after it")
    h.type("*")
    t.assert_equal([true, "1:7"], [h.message_row.include?("search hit BOTTOM"), at(h)], "* past the last match wraps to the first and says so")

    # Scenario "A hash searches back": # lands on the previous id and wraps
    # to the last one.
    h = opened(24, 80)
    go(h, 3, 0, 10)
    h.type("#")
    t.assert_equal("2:1", at(h), "# on the id of source 3 lands on the id of source 2")
    t.assert_equal(true, h.message_row.end_with?("[2/4]"), "the count shows the place for #")
    h = opened(24, 80)
    go(h, 1, 0, 10)
    h.type("#")
    t.assert_equal([true, "6:6"], [h.message_row.include?("search hit TOP"), at(h)], "# from the first id wraps to the last")

    # A count takes the count-th match.
    h = opened(24, 80)
    go(h, 1, 0, 10)
    h.type("2*")
    t.assert_equal("3:1", at(h), "2* lands on the second next id")

    # The search is the last search: n and N go on from it, its matches are
    # tinted, and the pattern is the whole token, a literal.
    h = opened(24, 80)
    go(h, 1, 0, 10)
    h.type("*")
    h.type("n")
    t.assert_equal("3:1", at(h), "n goes on to the next id")
    h.type("N")
    t.assert_equal("2:1", at(h), "N goes back to the id before")
    last = h.assembly.last_search
    t.assert_equal([true, true, true], [last.shown, last.pattern.include?("0b7e4d19"), last.pattern.include?("d29c7a0f1e38")], "the last search holds the whole id and its matches are shown")

    # Scenario "A token split by a wrap is read from its source line": a frame
    # is the path and the line in one, read from a continuation row of its
    # wrapped source line, and found in the source that holds it whole.
    h = opened(24, 80)
    t.assert_equal(true, page(h).row_of(3) - page(h).row_of(2) > 1, "the frame's source line wraps at 80 columns")
    go(h, 2, 1, 0)
    t.assert_equal(true, page(h).continued?(h.cursor[0]), "the cursor is on the continuation row of the frame's line")
    h.type("*")
    t.assert_equal("4:3", at(h), "* on the wrapped frame lands on its whole token in the short line")

    # A token with a digit more is its own token and finds only itself.
    h = opened(24, 80)
    go(h, 5, 0, 10)
    h.type("*")
    t.assert_equal([true, "5:5"], [h.message_row.include?("search hit BOTTOM"), at(h)], "an id with another digit finds no other line")

    # Scenario "A blank names no token": the cursor stays, the message says so.
    h = opened(24, 80)
    go(h, 7, 0, 6)
    h.type("*")
    t.assert_equal([true, "7:6"], [h.message_row.include?("no token"), at(h)], "* on a blank says no token and stays")
    h.type("#")
    t.assert_equal([true, "7:6"], [h.message_row.include?("no token"), at(h)], "# on a blank says no token and stays")

    # Scenario "A token search pauses the follow": a jump above the last row.
    h = opened(24, 80)
    h.type("G")
    t.assert_equal("following", h.assembly.logs.head_of(h.buffer.id).follow, "G follows")
    h.type("*")
    t.assert_equal(["paused", true], [h.assembly.logs.head_of(h.buffer.id).follow, page(h).source_at(h.cursor[0]) < 8], "* off the last row pauses the follow")

    # Scenario "Outside the log tab the star keeps its word": the word of the file.
    h = opened(24, 80)
    h.type("gT")
    h.type("*")
    t.assert_equal([0, 6], [h.cursor[0], h.cursor[1]], "* in a file searches the word")

    # The other sizes land on the same source lines.
    [[36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i)
      go(h, 1, 0, 10)
      h.type("*")
      t.assert_equal("2:1", at(h), "* lands on the next id at #{size[1]} columns")
      h.type("#")
      t.assert_equal("1:7", at(h), "# goes back at #{size[1]} columns")
    end

    t.finish
  end
end

EditorContainersLogTokenTest.main if __FILE__ == $0
