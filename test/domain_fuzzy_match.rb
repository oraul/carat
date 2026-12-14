require_relative "../carat/domain/completion_list"
require_relative "../carat/domain/fuzzy_match"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainFuzzyMatchTest
  D = Carat::Domain

  # Whether the pattern matches the word, from table values.
  #: (untyped, untyped) -> bool # a table value is mixed
  def self.matches(pattern, word)
    D::FuzzyMatch.score(pattern.to_s, word.to_s) >= 0
  end

  # The words in the order of their scores for the pattern, best first,
  # equal scores in the given order.
  #: (untyped, untyped) -> Array[String] # a table value is mixed
  def self.ranked(pattern, words)
    p = pattern.to_s
    names = []
    scores = []
    words.each do |w|
      s = D::FuzzyMatch.score(p, w.to_s)
      next if s < 0
      i = scores.length
      i -= 1 while i > 0 && scores[i - 1] < s
      scores.insert(i, s)
      names.insert(i, w.to_s)
    end
    names
  end

  #: (untyped, untyped) -> String # a table value is mixed
  def self.plain(text, limit)
    D::ControlText.plain(text.to_s, limit.to_i)
  end

  #: (String, String, String, String) -> Carat::Domain::CompletionItem
  def self.item(label, kind, detail, text)
    D::CompletionItem.from_source(label.to_s, kind.to_s, detail.to_s, text.to_s)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_fuzzy_match")

    # Rows are [label, [pattern, word], matches].
    t.cases([
      ["fn_na finds file_name", ["fn_na", "file_name"], true],
      ["fn_na finds fn_name", ["fn_na", "fn_name"], true],
      ["fn_na does not find final", ["fn_na", "final"], false],
      ["fn_na does not find name", ["fn_na", "name"], false],
      ["a prefix matches", ["fil", "file_name"], true],
      ["a subsequence from the start matches", ["fname", "file_name"], true],
      ["a part starting mid-word does not match", ["ame", "file_name"], false],
      ["a later part matches at its start", ["na", "file_name"], true],
      ["case is ignored", ["FILE", "file_name"], true],
      ["a case change starts a part", ["gn", "getName"], true],
      ["a lowercase run is no part start", ["am", "getName"], false],
      ["a leading underscore word", ["_fo", "_foo"], true],
      ["the parts keep their order", ["na_fi", "file_name"], false],
      ["a trailing underscore is ignored", ["fi_", "filter"], true],
      ["a letter missing", ["fz", "file_name"], false],
      ["an empty pattern matches nothing", ["", "file"], false],
      ["bytes beyond ASCII match exactly", ["é", "été"], true]
    ]) do |pair|
      matches(pair[0], pair[1])
    end

    # Rows are [label, [pattern, words], ranked].
    t.cases([
      ["a prefix comes first", ["fil", ["a_file_list", "file"]], ["file", "a_file_list"]],
      ["runs beat gaps", ["fn", ["f_x_n", "fn_x"]], ["fn_x", "f_x_n"]],
      ["shorter first among equals", ["ab", ["abcdef", "abc"]], ["abc", "abcdef"]],
      ["equal words keep their order", ["x", ["x_b", "x_a"]], ["x_b", "x_a"]]
    ]) do |pair|
      ranked(pair[0], pair[1])
    end

    # Rows are [label, [text, limit], cleaned].
    t.cases([
      ["CSI sequences are dropped whole", ["\e[31mred\e[0m", 80], "red"],
      ["an OSC title ended by BEL", ["a\e]0;title\ab", 80], "ab"],
      ["an OSC ended by ESC backslash", ["a\e]8;;x\e\\b", 80], "ab"],
      ["a two-character escape", ["a\ecb", 80], "ab"],
      ["C1 CSI is dropped whole", ["a\u009B1mb", 80], "ab"],
      ["C1 OSC ended by C1 ST", ["a\u009D0;t\u009Cb", 80], "ab"],
      ["an unterminated OSC drops the rest", ["ab\e]0;title", 80], "ab"],
      ["a lone ESC at the end", ["ab\e", 80], "ab"],
      ["other controls are dropped, breaks are spaces", ["a\x01b\nc\td", 80], "ab c d"],
      ["an illegal byte is U+FFFD", ["a\xFFb", 80], "a\u{FFFD}b"],
      ["cut at the limit", ["abcdef", 4], "abcd"],
      ["cut at a character boundary", ["aé", 2], "a"]
    ]) do |pair|
      plain(pair[0], pair[1])
    end

    # FuzzyMatch.positions: the bytes the score's walk matched, ascending
    # and each once, empty for no match; the palette draws its matches
    # from them.
    t.cases([
      ["the letters of a name in order", ["wsp", "window.split"], [0, 7, 8]],
      ["each part from its anchor, a byte matched twice kept once", ["fn_na", "file_name"], [0, 5, 6]],
      ["case is ignored", ["WS", "window.split"], [0, 7]],
      ["no match is empty", ["ame", "file_name"], []],
      ["an empty pattern is empty", ["", "file_name"], []]
    ]) do |pair|
      D::FuzzyMatch.positions(pair[0].to_s, pair[1].to_s)
    end

    # FuzzyMatch.typed_before: the word the text before a column ends in,
    # "" when it ends in no word byte.
    t.cases([
      ["the word before the cursor", ["foo.bar_ba", 10], "bar_ba"],
      ["only the text before the column", ["foo.bar_ba", 6], "ba"],
      ["a cursor after a dot", ["foo.", 4], ""],
      ["the start of the line", ["foo", 0], ""],
      ["a whole line", ["foo", 3], "foo"],
      ["a column past the end", ["foo", 9], "foo"],
      ["characters, not bytes, count the column", ["caf\u00E9 x\u00E9", 6], "x"],
      ["a non-ASCII word", ["caf\u00E9", 4], "caf\u00E9"]
    ]) do |pair|
      D::FuzzyMatch.typed_before(pair[0].to_s, pair[1].to_i)
    end

    long = "a" * 500
    t.assert_equal(80, item(long, "text", "", "").label.bytesize, "a label of 500 letters is cut to 80 bytes")
    t.assert_equal(200, item(long, "text", "", long).text.bytesize, "an insert text is cut to 200 bytes")
    t.assert_equal(80, item("x", "text", long, "").detail.bytesize, "a detail is cut to 80 bytes")
    t.assert_equal(4096, D::ControlText.plain("a" * 10_000, 100_000).bytesize, "plain reads at most 4096 raw bytes")
    t.assert_equal(["red_x", "text", "kind_text"], [item("\e[31mred\e[0m\e]0;title\a_x", "bogus", "", "").label, item("x", "bogus", "", "").kind, item("x", "bogus", "", "").icon_name], "an escape-laden label is cleaned and an unknown kind reads as text")
    t.assert_equal(["file_name", "variable", "String"], [item("file_name", "variable", "String", "").text, item("file_name", "variable", "String", "").kind, item("file_name", "variable", "String", "").detail], "an empty insert text is the label")

    list = D::CompletionList.new
    added = 0
    300.times { |i| added += 1 if list.add(item("w#{i}", "text", "", "")) }
    t.assert_equal([200, 200], [added, list.count], "a list keeps 200 candidates")

    t.finish
  end
end

DomainFuzzyMatchTest.main if __FILE__ == $0
