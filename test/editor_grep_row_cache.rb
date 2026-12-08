require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The grep rows are built once. A key builds a screen of rows, and the rows
# of two keys are mostly the same lines, so a row of a line is kept while
# the columns it was laid out in stay the same: the same string answers the
# next key, the highlighted row is the mark and the same text without
# touching the kept one, and a row is laid out again when the list's width
# or the widest path or number changes, so no kept row shows old columns.
#
# Scenario: A row is built once for its columns.
# Scenario: The highlighted row leaves the kept row as it was.
# Scenario: A row is laid out again when the width changes.
# Scenario: A row is laid out again when the widest number changes.
module EditorGrepRowCacheTest
  PLAIN = "  "
  MARK = "▎ "

  # A host that reads the files it holds.
  class FilesHost < Carat::PluginApi::Host
    # @rbs @files: Hash[String, Array[String]]

    #: () -> void
    def initialize
      @files = {}
    end

    #: (String, Array[String]) -> void
    def put(path, lines)
      @files["/p/" + path] = lines
    end

    # Returns a Response with the lines of the file.
    # @rbs path: String
    # @rbs rows: Integer
    def read_file(path, rows)
      Carat::PluginApi::Response.listing(@files[path] || [])
    end
  end

  # A grep over lib/a.rb, whose line 1 holds "beta one" and line 10 "beta
  # ten", and lib/b.rb, whose one line is long.
  def self.index
    host = FilesHost.new
    host.put("lib/a.rb", ["beta one", "x", "x", "x", "x", "x", "x", "x", "x", "beta ten"])
    host.put("lib/b.rb", ["long " + "word " * 25])
    grep = Carat::Plugins::Finder::Grep.new
    grep.start("/p", ["lib/a.rb", "lib/b.rb"])
    grep.load_slice(host)
    grep
  end

  # The row of the grep's hits whose text holds the word, -1 for none.
  def self.row_of(grep, word)
    row = 0
    while row < grep.count
      return row if grep.row_text(row, PLAIN, 80).include?(word)
      row += 1
    end
    -1
  end

  def self.main
    t = Carat::Testing.new("editor_grep_row_cache")

    # Scenario: A row is built once for its columns.
    grep = index
    grep.search("beta")
    row = row_of(grep, "one")
    first = grep.row_text(row, PLAIN, 80)
    t.assert_equal("  lib/a.rb   1  beta one", first, "the row lays out the path, the number right-aligned to two digits, and the code")
    t.assert_true(grep.row_text(row, PLAIN, 80).equal?(first), "the next key gets the same row, not a copy")

    # Scenario: The highlighted row leaves the kept row as it was.
    chosen = grep.row_text(row, MARK, 80)
    t.assert_equal("▎ lib/a.rb   1  beta one", chosen, "the highlighted row is the mark and the same text")
    t.assert_true(grep.row_text(row, PLAIN, 80).equal?(first), "the kept row stays the one without the mark")
    t.assert_equal("  lib/a.rb   1  beta one", first, "the kept row text is unchanged")

    # Scenario: A row is laid out again when the width changes.
    grep.search("long")
    row = row_of(grep, "long")
    narrow = grep.row_text(row, PLAIN, 40)
    wide = grep.row_text(row, PLAIN, 160)
    t.assert_equal([true, false], [narrow.end_with?("…"), wide.end_with?("…")], "a line cut at 40 shows whole at 160")
    t.assert_equal([40, true], [narrow.length, grep.row_text(row, PLAIN, 40).end_with?("…")], "a width that comes back cuts the line again")

    # Scenario: A row is laid out again when the widest number changes.
    grep.search("one")
    row = row_of(grep, "one")
    one_digit = grep.row_text(row, PLAIN, 80)
    t.assert_equal("  lib/a.rb  1  beta one", one_digit, "the only match is line 1, so the number takes one cell")
    grep.search("beta")
    row = row_of(grep, "one")
    t.assert_equal("  lib/a.rb   1  beta one", grep.row_text(row, PLAIN, 80), "a match at line 10 widens the number column of the row of line 1")
    t.finish
  end
end

EditorGrepRowCacheTest.main if __FILE__ == $0
