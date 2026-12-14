require_relative "../carat/domain/manifest_check"
require_relative "../carat/plugins/dockerfile/plugin"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The Dockerfile tokenizer colors a line of each kind: the instructions in
# any case, the comments, the strings, and the variables.
module PluginsDockerfileTokensTest
  P = Carat::Plugins::Dockerfile
  G = P::Groups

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

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_dockerfile_tokens")

    identity = []
    k = 0
    while k < G::NAMES.length
      identity << k
      k += 1
    end
    TK.ids = identity

    t.table([
      ["an instruction", ["FROM ubuntu:24.04"], ["Keyword:FROM"]],
      ["an instruction in lowercase", ["run echo hi"], ["Keyword:run"]],
      ["an instruction in mixed case", ["Copy a b"], ["Keyword:Copy"]],
      ["every instruction", ["FROM a", "RUN a", "CMD a", "LABEL a", "MAINTAINER a", "EXPOSE 80", "ENV a=b", "ADD a b", "COPY a b", "ENTRYPOINT a", "VOLUME a", "USER a", "WORKDIR /a", "ARG a", "STOPSIGNAL 9", "HEALTHCHECK NONE", "SHELL [\"a\"]"],
        ["Keyword:FROM", "Keyword:RUN", "Keyword:CMD", "Keyword:LABEL", "Keyword:MAINTAINER", "Keyword:EXPOSE", "Keyword:ENV", "Keyword:ADD", "Keyword:COPY", "Keyword:ENTRYPOINT", "Keyword:VOLUME", "Keyword:USER", "Keyword:WORKDIR", "Keyword:ARG", "Keyword:STOPSIGNAL", "Keyword:HEALTHCHECK", "Keyword:SHELL String:\"a\""]],
      ["an indented instruction", ["  \tRUN a"], ["Keyword:RUN"]],
      ["ONBUILD takes an instruction", ["ONBUILD RUN make"], ["Keyword:ONBUILD Keyword:RUN"]],
      ["ONBUILD alone", ["ONBUILD"], ["Keyword:ONBUILD"]],
      ["a word that is no instruction", ["frog x", "FROMAGE", "RUNNING a", "RU n"], ["", "", "", ""]],
      ["an instruction is the first word only", ["RUN echo FROM CMD"], ["Keyword:RUN"]],
      ["AS in a FROM", ["FROM base AS build", "from base as build"], ["Keyword:FROM Keyword:AS", "Keyword:from Keyword:as"]],
      ["AS outside a FROM", ["RUN echo as", "FROM base ASTERISK"], ["Keyword:RUN", "Keyword:FROM"]],
      ["a comment", ["# a comment"], ["Comment:# a comment"]],
      ["an indented comment", ["   # a comment"], ["Comment:# a comment"]],
      ["a parser directive", ["# syntax=docker/dockerfile:1"], ["Comment:# syntax=docker/dockerfile:1"]],
      ["a hash after an instruction is no comment", ["RUN echo # x", "ENV A=b#c"], ["Keyword:RUN", "Keyword:ENV"]],
      ["a double-quoted string", ["ENV A=\"hi there\""], ["Keyword:ENV String:\"hi there\""]],
      ["a single-quoted string", ["LABEL a='x y' b=c"], ["Keyword:LABEL String:'x y'"]],
      ["an unterminated string runs to the end", ["RUN echo \"abc"], ["Keyword:RUN String:\"abc"]],
      ["an escape in a string", ["RUN echo \"a\\\"b\" c"], ["Keyword:RUN String:\"a SpecialChar:\\\" String:b\""]],
      ["a single quote holds a backslash as text", ["RUN echo 'a\\b'"], ["Keyword:RUN String:'a\\b'"]],
      ["a quote in the other kind", ["RUN echo \"it's\" 'say \"hi\"'"], ["Keyword:RUN String:\"it's\" String:'say \"hi\"'"]],
      ["an escape outside a string", ["RUN echo \\$HOME"], ["Keyword:RUN SpecialChar:\\$"]],
      ["a variable", ["ENV P=$HOME/bin"], ["Keyword:ENV Identifier:$HOME"]],
      ["a braced variable", ["ENV P=${HOME}x"], ["Keyword:ENV Identifier:${HOME}"]],
      ["a variable with a default", ["ENV P=${A:-b} c"], ["Keyword:ENV Identifier:${A:-b}"]],
      ["an unclosed brace runs to the end", ["RUN echo ${A"], ["Keyword:RUN Identifier:${A"]],
      ["a variable in a string", ["RUN echo \"$A and ${B}!\""], ["Keyword:RUN String:\" Identifier:$A String: and  Identifier:${B} String:!\""]],
      ["a variable in single quotes is text", ["RUN echo '$A'"], ["Keyword:RUN String:'$A'"]],
      ["a dollar with no name", ["RUN echo $ $1 $-"], ["Keyword:RUN"]],
      ["a name with digits and underscores", ["ARG V_2=1", "RUN echo $V_2x"], ["Keyword:ARG", "Keyword:RUN Identifier:$V_2x"]],
      ["utf-8 columns", ["ENV A=\"hé$B\" # é"], ["Keyword:ENV String:\"hé Identifier:$B String:\""]],
      ["an empty line", [""], [""]],
      ["a blank line", ["   \t"], [""]]
    ]) { |lines| show(lines) }

    # The triples are start, length, and id, in code point columns.
    tokens = Array.new(0, 0)
    state = TK.call("FROM x", 0, tokens)
    t.assert_equal([0, 4, G::KEYWORD], tokens, "a token is its start, length, and group id")
    t.assert_equal(0, state, "a plain line ends in state 0")

    # A group the host does not know leaves its tokens out.
    bare = P::Tokenizer.new
    gaps = Array.new(0, 0)
    bare.call("FROM x # y", 0, gaps)
    t.assert_equal([], gaps, "no ids resolved, no tokens")

    # Equal text gives equal states.
    t.assert_equal(TK.call("RUN a", 0, Array.new(0, 0)), TK.call("RUN a", 0, Array.new(0, 0)), "equal text gives equal states")

    # The plugin declares the filetype and resolves its groups.
    plugin = P::Plugin.new
    m = plugin.manifest
    t.assert_equal(["dockerfile", ["dockerfile"], Carat::PluginApi::VERSION], [m.name, m.filetypes, m.api_version], "the manifest declares the dockerfile filetype")
    t.assert_equal([], Carat::Domain::ManifestCheck.check(m), "and breaks no rule")
    t.assert_equal(TK.ids.length, G::NAMES.length, "one id per group")

    t.finish
  end
end

PluginsDockerfileTokensTest.main if __FILE__ == $0
