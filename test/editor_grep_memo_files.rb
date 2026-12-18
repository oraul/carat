require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The grep keeps the results a narrowing replaced so a backspace takes them
# back (test/editor_grep_memo.rb). They are the results of the files as they
# were, so a file added, or a new listing, drops them: a backspace after
# either searches the files as they are. A file the store skips (a binary
# one) changes no result and drops nothing. A changed or dropped file is a
# new listing, which the picker builds as a new Grep.
module EditorGrepMemoFilesTest
  # Two files holding alpha and alpine lines.
  #: (Carat::Plugins::Finder::Grep) -> void
  def self.fill(grep)
    grep.add_file("a.rb", ["alpha one", "alpine two", "al three", "alphabet"])
    grep.add_file("b.rb", ["alpha", "an alp"])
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

  # A grep typed al, alp, and alph over the files of fill.
  #: () -> Carat::Plugins::Finder::Grep
  def self.typed
    grep = Carat::Plugins::Finder::Grep.new
    fill(grep)
    grep.search("al")
    grep.search("alp")
    grep.search("alph")
    grep
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_grep_memo_files")

    # A file added after the typing: a backspace shows the file's lines too.
    grep = typed
    grep.add_file("c.rb", ["alpha new", "alp"])
    before = grep.checks
    grep.search("alp")
    wanted = Carat::Plugins::Finder::Grep.new
    fill(wanted)
    wanted.add_file("c.rb", ["alpha new", "alp"])
    wanted.search("alp")
    t.assert_equal(shown(wanted), shown(grep), "a backspace after a file was added shows the rows of a search from nothing")
    t.assert_equal(true, grep.checks > before, "and checks lines again, not the kept matches")
    t.assert_equal(true, shown(grep).any? { |row| row.include?("c.rb") }, "the added file's lines are among the rows")

    # A new listing (an empty one here, nothing left to read): nothing kept
    # from before it is served.
    grep = typed
    before = grep.checks
    grep.start("/r", Carat::Plugins::Finder::Grep.no_strings)
    grep.search("alp")
    t.assert_equal(true, grep.checks > before, "a backspace after a new listing checks lines again")
    t.assert_equal(shown(typed_once("alp")), shown(grep), "and shows the rows of a search from nothing")

    # A file the store skips changes no result: what was kept is still served.
    grep = typed
    grep.add_file("bin.dat", ["alp\0ha"])
    before = grep.checks
    grep.search("alp")
    t.assert_equal(before, grep.checks, "a binary file skipped by the store drops nothing, a backspace checks no line")
    t.assert_equal(shown(typed_once("alp")), shown(grep), "and the rows are those of a search from nothing")

    # A changed file is a new listing, a new Grep with its text: its rows
    # are the new text's.
    changed = Carat::Plugins::Finder::Grep.new
    changed.add_file("a.rb", ["alpha one", "alpine two", "al three", "alphabet gone"])
    changed.add_file("b.rb", ["alpha", "an alp"])
    changed.search("alph")
    t.assert_equal(true, shown(changed).any? { |row| row.include?("alphabet gone") }, "a Grep over the changed text shows the changed line")
    t.assert_equal(false, shown(typed_once("alph")).any? { |row| row.include?("alphabet gone") }, "and the Grep over the old text does not")

    # A file dropped from the listing is a new listing too.
    dropped = Carat::Plugins::Finder::Grep.new
    dropped.add_file("a.rb", ["alpha one", "alpine two", "al three", "alphabet"])
    dropped.search("alph")
    t.assert_equal(false, shown(dropped).any? { |row| row.include?("b.rb") }, "a Grep over the listing without b.rb shows none of its lines")

    t.finish
  end

  # What a grep that only ever searched the query shows over the files of
  # fill.
  #: (String) -> Carat::Plugins::Finder::Grep
  def self.typed_once(query)
    grep = Carat::Plugins::Finder::Grep.new
    fill(grep)
    grep.search(query)
    grep
  end
end

EditorGrepMemoFilesTest.main if __FILE__ == $0
