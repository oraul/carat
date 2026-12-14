require_relative "../carat/domain/json"
require_relative "../carat/domain/line_delta"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The one ranged change that turns the lines a language server was sent
# into the lines now, in zero-based lines and UTF-16 characters.
module DomainLineDeltaTest
  D = Carat::Domain
  J = Carat::Json

  # A table row's lines are untyped; the delta takes typed arrays.
  #: (untyped) -> Array[String] # a table value is mixed
  def self.rows_of(value)
    out = [""]
    out.clear
    i = 0
    while i < value.length
      out << J.element(value, i).to_s
      i += 1
    end
    out
  end

  # The change as "start line,character-end line,character:text", the
  # carriage returns written R and the line feeds N.
  #: (Array[String], Array[String], String) -> String
  def self.change(sent, lines, ending)
    c = D::LineDelta.change(sent, lines, ending)
    text = J.field(c, "text").to_s.gsub("\r", "R").gsub("\n", "N")
    "#{J.reach(c, "range.start.line")},#{J.reach(c, "range.start.character")}-#{J.reach(c, "range.end.line")},#{J.reach(c, "range.end.character")}:#{text}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_line_delta")

    # Rows are [label, [the lines sent, the lines now, the line ending],
    # the change].
    t.cases([
      ["a byte of a middle line", [["aa", "bb", "cc"], ["aa", "bX", "cc"], "\n"], "1,1-1,2:X"],
      ["a line inserted", [["aa", "cc"], ["aa", "bb", "cc"], "\n"], "1,0-1,0:bbN"],
      ["a line deleted", [["aa", "bb", "cc"], ["aa", "cc"], "\n"], "1,0-2,0:"],
      ["a line appended", [["aa"], ["aa", "bb"], "\n"], "1,0-1,0:bbN"],
      ["a line inserted under CRLF", [["aa", "cc"], ["aa", "bb", "cc"], "\r\n"], "1,0-1,0:bbRN"],
      ["the shared tail of a line is left out", [["abcdef"], ["abXdef"], "\n"], "0,2-0,3:X"],
      ["the head and the tail never overlap", [["aa"], ["aaa"], "\n"], "0,2-0,2:a"],
      ["a two-byte character counts one unit", [["café x"], ["café y"], "\n"], "0,5-0,6:y"],
      ["a change inside a character takes the whole character", [["é"], ["è"], "\n"], "0,0-0,1:è"],
      ["an astral character counts two units", [["a\u{1F600}b"], ["a\u{1F600}c"], "\n"], "0,3-0,4:c"],
      ["every line changed", [["a", "b", "c"], ["x", "y", "z"], "\r\n"], "0,0-2,1:xRNyRNz"],
      ["two lines changed in their middles", [["abc", "def"], ["aXc", "dYf"], "\n"], "0,1-1,2:XcNdY"]
    ]) do |input|
      change(rows_of(input[0]), rows_of(input[1]), input[2].to_s)
    end

    t.finish
  end
end

DomainLineDeltaTest.main if __FILE__ == $0
