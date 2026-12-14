require_relative "../carat/domain/substitute_args"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainExGrammarTest
  G = Carat::Domain::ExGrammar

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_ex_grammar")

    # Rows are [label, command line, [range, name, bang, args]].
    t.table([
      ["bang and argument", "w! out.txt", ["", "w", true, "out.txt"]],
      ["leading colon and spaces", " :q ", ["", "q", false, ""]],
      ["long form", "write", ["", "write", false, ""]],
      ["wq with bang", "wq!", ["", "wq", true, ""]],
      ["edit with path", "e b.txt", ["", "e", false, "b.txt"]],
      ["argument with spaces trimmed", "e   dir/file name.txt  ", ["", "e", false, "dir/file name.txt"]],
      ["unknown word", "foo bar", ["", "foo", false, "bar"]],
      ["number only", "12", ["12", "", false, ""]],
      ["empty", "", ["", "", false, ""]],
      ["double colon", "::w", ["", "w", false, ""]],
      ["percent range", "%s/a/b/g", ["%", "s", false, "/a/b/g"]],
      ["two numbers", "1,3s/a/b/", ["1,3", "s", false, "/a/b/"]],
      ["visual marks", "'<,'>s/x/y/", ["'<,'>", "s", false, "/x/y/"]],
      ["dot and dollar with blanks", ":. , $ s/x/y/", [". , $", "s", false, "/x/y/"]],
      ["arithmetic is read as range", ".+1;$-2s", [".+1;$-2", "s", false, ""]],
      ["a mark at the end", "'", ["", "", false, "'"]],
      ["a pattern is read as range", "/foo/d", ["/foo/", "d", false, ""]],
      ["a pattern holding a comma and an escaped slash", "/a\\/b,c/,$d", ["/a\\/b,c/,$", "d", false, ""]],
      ["a backward pattern", "?x?s/a/b/", ["?x?", "s", false, "/a/b/"]],
      ["a pattern with no closing delimiter is the whole range", "/foo", ["/foo", "", false, ""]],
      ["ampersand is a name", "&&", ["", "&", false, "&"]],
      ["ampersand with a range", "%&g", ["%", "&", false, "g"]],
      ["a shift is a one-character name", "3>> 2", ["3", ">", false, "> 2"]],
      ["a left shift with a range", "1,2<", ["1,2", "<", false, ""]],
      ["a bang after a shift", ">!", ["", ">", true, ""]],
      ["s with a delimiter", "s#a#b#", ["", "s", false, "#a#b#"]],
      ["letters after s are the name", "sxaxbx", ["", "sxaxbx", false, ""]]
    ]) do |text|
      c = G.parse(text)
      [c.range, c.name, c.bang, c.args]
    end

    # Rows are [label, command line, literal argument]: :normal reads it
    # with its trailing blanks.
    t.table([
      ["the literal argument keeps its trailing blanks", "normal A ", "A "],
      ["the literal argument skips only its leading blanks", "normal!   I  ", "I  "],
      ["the literal argument of a name alone is empty", "normal  ", ""]
    ]) do |text|
      G.parse(text).literal
    end

    # SubstituteArgs.parse reads text with blanks before it, which
    # ExGrammar's trimmed argument never has, as it reads the trimmed
    # text. Rows are [label, [argument, pattern allowed], [fresh, pattern,
    # flags, error]].
    t.cases([
      ["no blanks", ["/a/b/g", true], [true, "a", "g", ""]],
      ["blanks before the delimiter", ["  /a/b/g", true], [true, "a", "g", ""]],
      ["a tab before the delimiter", ["\t/a/b/", true], [true, "a", "", ""]],
      ["blanks before the repeat flags", ["  &g", false], [false, "", "&g", ""]],
      ["blanks only", ["   ", true], [false, "", "", ""]],
      ["blanks before a count", ["  3", true], [false, "", "", ""]]
    ]) do |input|
      a = Carat::Domain::SubstituteArgs.parse(input[0].to_s, input[1] == true)
      [a.fresh, a.pattern, a.flags, a.error]
    end

    t.finish
  end
end

DomainExGrammarTest.main if __FILE__ == $0
