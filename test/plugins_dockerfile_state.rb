require_relative "../carat/plugins/dockerfile/tokenizer"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The Dockerfile tokenizer carries what is open at the end of a line in
# its state: a continuation by a backslash and a here-document with the
# word that ends it. Lines are tokenized in order, each from the state the
# line above ended in.
module PluginsDockerfileStateTest
  P = Carat::Plugins::Dockerfile
  G = P::Groups
  L = P::LineState

  # A tokenizer whose ids are the group indexes, so a token names its group.
  TK = P::Tokenizer.new

  # The tokens of each line, tokenized in order from state 0, as
  # "Group:text" words, a line with no token as "". A table row's lines
  # are untyped, so each is converted before it reaches the tokenizer.
  #: (untyped) -> Array[String] # a table value is mixed
  def self.show(lines)
    out = []
    state = 0
    lines.each do |line|
      tokens = Array.new(0, 0)
      state = TK.call(line.to_s, state, tokens)
      words = []
      i = 0
      while i + 2 < tokens.length
        words << "#{G::NAMES[tokens[i + 2]]}:#{line[tokens[i], tokens[i + 1]]}"
        i += 3
      end
      out << words.join(" ")
    end
    out
  end

  # The state after the lines, from state 0.
  #: (untyped) -> Integer # a table value is mixed
  def self.state_of(lines)
    state = 0
    lines.each { |line| state = TK.call(line.to_s, state, Array.new(0, 0)) }
    state
  end

  # The state after the lines, described.
  #: (untyped) -> String # a table value is mixed
  def self.state_after(lines)
    state = state_of(lines)
    "continued=#{L.continued(state)} capable=#{L.capable(state)} body=#{L.body(state)} dash=#{L.dash(state)} length=#{L.length(state)}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_dockerfile_state")

    identity = []
    k = 0
    while k < G::NAMES.length
      identity << k
      k += 1
    end
    TK.ids = identity

    t.table([
      ["a continued instruction", ["RUN apt-get update && \\", "  apt-get install -y x", "RUN y"], ["Keyword:RUN SpecialChar:\\", "", "Keyword:RUN"]],
      ["an instruction word on a continued line is text", ["ENV A=1 \\", "FROM x", "CMD y"], ["Keyword:ENV SpecialChar:\\", "", "Keyword:CMD"]],
      ["blanks after the backslash still continue", ["RUN a \\  ", "b", "CMD c"], ["Keyword:RUN SpecialChar:\\", "", "Keyword:CMD"]],
      ["a backslash inside a word is an escape", ["RUN a\\b", "CMD x"], ["Keyword:RUN SpecialChar:\\b", "Keyword:CMD"]],
      ["a comment inside a continuation", ["RUN a \\", "# note", "  b", "CMD c"], ["Keyword:RUN SpecialChar:\\", "Comment:# note", "", "Keyword:CMD"]],
      ["a blank line inside a continuation", ["RUN a \\", "", "b", "CMD c"], ["Keyword:RUN SpecialChar:\\", "", "", "Keyword:CMD"]],
      ["a continuation inside a double-quoted string", ["RUN echo \"a \\", "b\"", "CMD d"], ["Keyword:RUN String:\"a  SpecialChar:\\", "String:\"", "Keyword:CMD"]],
      ["a continuation inside a single-quoted string", ["LABEL a='x \\", "y'"], ["Keyword:LABEL String:'x  SpecialChar:\\", "String:'"]],
      ["a variable on a continued line", ["ENV A=1 \\", "  B=$A"], ["Keyword:ENV SpecialChar:\\", "Identifier:$A"]],
      ["three continued lines", ["RUN a \\", "b \\", "c", "CMD d"], ["Keyword:RUN SpecialChar:\\", "SpecialChar:\\", "", "Keyword:CMD"]],
      ["a here-document", ["RUN <<EOF", "echo $HOME 'x' # c", "FROM x", "EOF", "CMD y"], ["Keyword:RUN Delimiter:<<EOF", "String:echo $HOME 'x' # c", "String:FROM x", "Delimiter:EOF", "Keyword:CMD"]],
      ["a quoted word", ["RUN <<\"EOT\" cat", "x", "EOT", "RUN <<'EOT'", "y", "EOT"], ["Keyword:RUN Delimiter:<<\"EOT\"", "String:x", "Delimiter:EOT", "Keyword:RUN Delimiter:<<'EOT'", "String:y", "Delimiter:EOT"]],
      ["a dash strips the tabs of the end", ["COPY <<-EOT /app/a", "\tx", "\t\tEOT", "FROM y"], ["Keyword:COPY Delimiter:<<-EOT", "String:\tx", "Delimiter:EOT", "Keyword:FROM"]],
      ["no dash, no tabs before the end", ["RUN <<EOF", "\tEOF", " EOF", "EOF"], ["Keyword:RUN Delimiter:<<EOF", "String:\tEOF", "String: EOF", "Delimiter:EOF"]],
      ["a shell here-document in a command", ["RUN cat <<EOF > /etc/a", "x", "EOF"], ["Keyword:RUN Delimiter:<<EOF", "String:x", "Delimiter:EOF"]],
      ["ADD takes one too", ["ADD <<EOF /a", "x", "EOF"], ["Keyword:ADD Delimiter:<<EOF", "String:x", "Delimiter:EOF"]],
      ["ONBUILD RUN takes one", ["ONBUILD RUN <<EOF", "x", "EOF"], ["Keyword:ONBUILD Keyword:RUN Delimiter:<<EOF", "String:x", "Delimiter:EOF"]],
      ["other instructions take none", ["ENV A=<<EOF", "x", "CMD cat <<EOF", "y"], ["Keyword:ENV", "", "Keyword:CMD", ""]],
      ["a here-string is no here-document", ["RUN cat <<<hi", "CMD x"], ["Keyword:RUN", "Keyword:CMD"]],
      ["a shift is no here-document", ["RUN echo $((1 << 3))", "CMD x"], ["Keyword:RUN", "Keyword:CMD"]],
      ["a shift with no space is no here-document", ["RUN echo $((1<<3))", "CMD x"], ["Keyword:RUN", "Keyword:CMD"]],
      ["no word, no here-document", ["RUN cat <<", "CMD x"], ["Keyword:RUN", "Keyword:CMD"]],
      ["an opener in a string is text", ["RUN echo \"<<EOF\"", "CMD x"], ["Keyword:RUN String:\"<<EOF\"", "Keyword:CMD"]],
      ["an opener on a continued line", ["RUN a \\", "  && cat <<EOF", "x", "EOF", "CMD y"], ["Keyword:RUN SpecialChar:\\", "Delimiter:<<EOF", "String:x", "Delimiter:EOF", "Keyword:CMD"]],
      ["a line must be the word alone", ["RUN <<EOF", "EOF x", "EOFF", "EO", "EOF", "CMD y"], ["Keyword:RUN Delimiter:<<EOF", "String:EOF x", "String:EOFF", "String:EO", "Delimiter:EOF", "Keyword:CMD"]],
      ["a blank line and a comment in the body", ["RUN <<EOF", "", "# not a comment", "EOF"], ["Keyword:RUN Delimiter:<<EOF", "", "String:# not a comment", "Delimiter:EOF"]],
      ["a word of the same length and not the same bytes", ["RUN <<EOF", "EOT", "EOF"], ["Keyword:RUN Delimiter:<<EOF", "String:EOT", "Delimiter:EOF"]],
      ["two here-documents in turn", ["RUN <<A", "a", "A", "RUN <<B", "b", "B"], ["Keyword:RUN Delimiter:<<A", "String:a", "Delimiter:A", "Keyword:RUN Delimiter:<<B", "String:b", "Delimiter:B"]]
    ]) { |lines| show(lines) }

    t.table([
      ["a plain line", ["FROM a"], "continued=0 capable=0 body=0 dash=0 length=0"],
      ["a continued line", ["ENV a \\"], "continued=1 capable=0 body=0 dash=0 length=0"],
      ["a continued RUN may hold a here-document", ["RUN a \\"], "continued=1 capable=1 body=0 dash=0 length=0"],
      ["a continued ONBUILD COPY too", ["ONBUILD COPY a \\"], "continued=1 capable=1 body=0 dash=0 length=0"],
      ["the end of a continuation", ["RUN a \\", "b"], "continued=0 capable=0 body=0 dash=0 length=0"],
      ["a comment keeps the continuation", ["RUN a \\", "# c"], "continued=1 capable=1 body=0 dash=0 length=0"],
      ["a blank line keeps the continuation", ["RUN a \\", ""], "continued=1 capable=1 body=0 dash=0 length=0"],
      ["an open here-document", ["RUN <<EOF"], "continued=0 capable=0 body=1 dash=0 length=3"],
      ["an open here-document with a dash", ["COPY <<-ENDING a"], "continued=0 capable=0 body=1 dash=1 length=6"],
      ["a line in the body", ["RUN <<EOF", "a \\"], "continued=0 capable=0 body=1 dash=0 length=3"],
      ["a closed here-document", ["RUN <<EOF", "a", "EOF"], "continued=0 capable=0 body=0 dash=0 length=0"],
      ["a word too long is no here-document", ["RUN <<" + ("A" * 256)], "continued=0 capable=0 body=0 dash=0 length=0"],
      ["the longest word", ["RUN <<" + ("A" * 255)], "continued=0 capable=0 body=1 dash=0 length=255"]
    ]) { |lines| state_after(lines) }

    # Equal text gives equal states, so the editor can tell a state settled;
    # the instruction that opened it does not matter, the word does.
    a = state_of(["RUN <<EOF"])
    t.assert_equal(a, state_of(["COPY <<EOF /a"]), "equal words give equal states")
    t.assert_equal(a, state_of(["RUN x \\", "  <<EOF"]), "whatever line opened it")
    t.assert_true(state_of(["RUN <<EOT"]) != a, "another word of the same length gives another state")
    t.assert_true(state_of(["RUN <<EOFS"]) != a, "a longer word gives another state")
    t.assert_true(state_of(["RUN <<-EOF"]) != a, "the dash gives another state")
    t.assert_true(state_of(["RUN <<" + ("Z" * 255)]) < (1 << 48), "states stay within 48 bits")

    # A state the line above would not have left, a body of no word, ends
    # at an empty line and is otherwise text, and nothing raises.
    bare = Array.new(0, 0)
    t.assert_true(TK.call("x", L::BODY, bare) >= 0, "a body with no word is a state")

    t.finish
  end
end

PluginsDockerfileStateTest.main if __FILE__ == $0
