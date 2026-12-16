require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A backspace in the grep picker widens the query to one the picker searched
# a key before. The search keeps the states a narrowing replaced (the terms,
# the matches, how far it scanned), a few of them, so a backspace to one of
# those queries takes its matches back and checks no line again. Over a
# corpus within the line budget, every line of which a search checks, what is
# shown, the rows in their order and the counts, is what a search from
# nothing shows, for typing, for backspace, and for a query typed again. Past
# the line budget a narrowing went on past the first lines a search from
# nothing checks, and a backspace takes back only the matches of those.
module EditorGrepMemoTest
  # Six files of lines for the queries below, each line within the budget.
  #: (Carat::Plugins::Finder::Grep) -> void
  def self.fill(grep)
    grep.add_file("a/one.rb", ["alpha beta", "alphabet soup", "gamma alpha", "Alpha Alpha", "delta", "alpine al", "internationalization of alpha", "al"])
    grep.add_file("lib/two.rb", ["alpha", "beta alpha gamma", "alphabet", "internationalization", "x = alpha + beta", "gamma"])
    grep.add_file("z/three_longer.rb", ["the alpha of a name", "alpha alpha alpha", "gamma gamma", "a", "internationalization here"])
    grep.add_file("m.rb", ["alpha beta gamma", "alphabetical", "ALPHA", "an alpine glacier"])
    grep.add_file("lib/deep/four.rb", ["internationalization alpha", "alp", "beta"])
    grep.add_file("five.txt", ["a plain line", "alpha. beta, gamma; delta", "alphabet alpha"])
  end

  # Forty files of 1500 lines, 60,000 in all, past the line budget, the lines
  # alternating ab and ax, and a last file holding one line abc.
  #: (Carat::Plugins::Finder::Grep) -> void
  def self.fill_far(grep)
    lines = []
    n = 0
    while n < 1500
      lines << (n % 2 == 0 ? "ab" : "ax")
      n += 1
    end
    f = 0
    while f < 40
      grep.add_file("f#{f}.txt", lines)
      f += 1
    end
    grep.add_file("z.txt", ["abc"])
  end

  # What a grep over the far files that never searched anything else shows
  # for the query.
  #: (String) -> Array[String]
  def self.fresh_far(query)
    grep = Carat::Plugins::Finder::Grep.new
    fill_far(grep)
    grep.search(query)
    shown(grep)
  end

  # The counts and every row of the grep as shown.
  #: (Carat::Plugins::Finder::Grep) -> Array[String]
  def self.shown(grep)
    out = [grep.counts]
    row = 0
    while row < grep.count
      out << grep.row_text(row, "  ", 100)
      row += 1
    end
    out
  end

  # What a grep that never searched anything else shows for the query.
  #: (String) -> Array[String]
  def self.fresh(query)
    grep = Carat::Plugins::Finder::Grep.new
    fill(grep)
    grep.search(query)
    shown(grep)
  end

  # Searches the query and says whether what is shown is what fresh shows.
  #: (Carat::Plugins::Finder::Grep, String) -> bool
  def self.same(grep, query)
    grep.search(query)
    shown(grep) == fresh(query)
  end

  # The queries that are the first n characters of the word, longest first
  # when back is true, shortest first otherwise.
  #: (String, Integer, bool) -> Array[String]
  def self.prefixes(word, n, back)
    out = []
    k = 1
    while k <= n
      out << word[0, k].to_s
      k += 1
    end
    out.reverse! if back
    out
  end

  # The queries but the first: the backspaces after the first search.
  #: (Array[String]) -> Array[String]
  def self.after_first(queries)
    queries[1, queries.length - 1].to_a
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_grep_memo")

    # Typing shows what a search from nothing shows, at every key.
    grep = Carat::Plugins::Finder::Grep.new
    fill(grep)
    typed = ["a", "al", "alp", "alph", "alpha"]
    typed.each do |query|
      t.assert_equal(true, same(grep, query), "typing #{query} shows the rows of a search from nothing")
    end

    # A backspace to a query searched a key before shows the same rows and
    # checks no line.
    after_first(["alpha", "alph", "alp", "al", "a"]).each do |query|
      before = grep.checks
      t.assert_equal(true, same(grep, query), "a backspace to #{query} shows the rows of a search from nothing")
      t.assert_equal(before, grep.checks, "a backspace to #{query} checks no line again")
    end
    grep.search("")
    t.assert_equal([0, true], [grep.count, grep.idle?], "a backspace to the empty query lists nothing")

    # Typing the same word again after the backspaces searches again and
    # shows the same rows.
    typed.each do |query|
      t.assert_equal(true, same(grep, query), "typing #{query} again shows the rows of a search from nothing")
    end

    # Two terms: a term typed after the first and backspaced.
    grep = Carat::Plugins::Finder::Grep.new
    fill(grep)
    t.assert_equal(true, same(grep, "alpha"), "one term shows the rows of a search from nothing")
    t.assert_equal(true, same(grep, "alpha b"), "a second term, started, shows the rows of a search from nothing")
    t.assert_equal(true, same(grep, "alpha be"), "a second term, typed on, shows the rows of a search from nothing")
    before = grep.checks
    t.assert_equal(true, same(grep, "alpha b"), "a backspace to the started second term shows the rows of a search from nothing")
    t.assert_equal(before, grep.checks, "a backspace to the started second term checks no line again")
    t.assert_equal(true, same(grep, "alpha"), "a backspace to the first term shows the rows of a search from nothing")
    t.assert_equal(before, grep.checks, "a backspace to the first term checks no line again")

    # A query that is not a narrowing of the last drops what was kept: a
    # backspace after it scans, and shows the rows of a search from nothing.
    grep = Carat::Plugins::Finder::Grep.new
    fill(grep)
    same(grep, "al")
    same(grep, "alp")
    t.assert_equal(true, same(grep, "gamma"), "an unrelated query shows the rows of a search from nothing")
    before = grep.checks
    t.assert_equal(true, same(grep, "gam"), "a query that widens past the unrelated one shows the rows of a search from nothing")
    t.assert_equal(true, grep.checks > before, "that query checks lines, since the kept states went with the unrelated query")
    before = grep.checks
    t.assert_equal(true, same(grep, "al"), "a query kept before the unrelated one is searched again")
    t.assert_equal(true, grep.checks > before, "and checks lines, never a state of before the unrelated query")

    # Typing on after a backspace narrows from the state taken back.
    grep = Carat::Plugins::Finder::Grep.new
    fill(grep)
    same(grep, "a")
    same(grep, "al")
    same(grep, "alp")
    t.assert_equal(true, same(grep, "al"), "a backspace to al shows the rows of a search from nothing")
    before = grep.checks
    t.assert_equal(true, same(grep, "alx"), "typing x after the backspace shows the rows of a search from nothing")
    t.assert_equal(true, grep.checks > before, "typing a character after a backspace checks lines")
    t.assert_equal(true, same(grep, "al"), "a backspace after that shows the rows of a search from nothing")

    # More keys than the kept states: the latest are taken back, the older
    # are searched again, every one with the rows of a search from nothing.
    grep = Carat::Plugins::Finder::Grep.new
    fill(grep)
    word = "internationalization"
    n = 12
    prefixes(word, n, false).each do |query|
      same(grep, query)
    end
    kept = Carat::Plugins::Finder::Grep::PAST
    taken = 0
    after_first(prefixes(word, n, true)).each do |query|
      before = grep.checks
      t.assert_equal(true, same(grep, query), "a backspace to #{query} shows the rows of a search from nothing")
      taken += 1
      if taken <= kept
        t.assert_equal(before, grep.checks, "backspace #{taken} of the latest is within the kept states and checks no line")
      end
    end

    # Past the line budget a search that narrowed went on past its first
    # lines; a backspace takes back the matches of the first 30,000, the
    # rows and counts of a search from nothing, and checks no line.
    grep = Carat::Plugins::Finder::Grep.new
    fill_far(grep)
    grep.search("a")
    grep.search("ab")
    t.assert_equal("22500+/60001", grep.counts, "typing b after a continues the scan past the first 30,000 lines")
    grep.search("abc")
    t.assert_equal("1/60001", grep.counts, "typing c scans on to the last line")
    before = grep.checks
    grep.search("ab")
    t.assert_equal(fresh_far("ab"), shown(grep), "a backspace past the line budget shows the rows and counts of a search from nothing")
    t.assert_equal("15000+/60001", grep.counts, "the matches of the first 30,000 lines, the counts marked")
    t.assert_equal(before, grep.checks, "and checks no line")
    grep.search("a")
    t.assert_equal(fresh_far("a"), shown(grep), "the next backspace shows the rows and counts of a search from nothing")

    t.finish
  end
end

EditorGrepMemoTest.main if __FILE__ == $0
