require_relative "../carat/domain/options"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainRcParserTest
  D = Carat::Domain

  # What a line parses to: the key and words, or the error.
  #: (String) -> untyped # the rows read are mixed
  def self.read(text)
    parsed = D::RcParser.parse(text)
    parsed.ok? ? [parsed.key, parsed.words] : parsed.error
  end

  # The kept lines of text read as the project file, each as its key and
  # words, and the problems.
  #: (String, bool) -> Array[untyped] # the rows read are mixed
  def self.config_of(text, trusted)
    config = D::Config.new
    config.read(".caratrc", text, trusted)
    kept = []
    i = 0
    while i < config.count
      line = config.line_at(i)
      kept << "#{line.number} #{line.scope}|#{line.name} #{line.words.inspect}"
      i += 1
    end
    [kept, config.report]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_rc_parser")

    # One line: rows are [label, text, [key, words] or the error].
    t.table([
      ["a word", "option.theme carat-dark", ["option.theme", ["carat-dark"]]],
      ["a number", "option.tabstop 2", ["option.tabstop", ["2"]]],
      ["a flag", "option.number true", ["option.number", ["true"]]],
      ["a list", "plugin.explorer.ignore .git build tmp", ["plugin.explorer.ignore", [".git", "build", "tmp"]]],
      ["no value", "plugin.explorer.ignore", ["plugin.explorer.ignore", []]],
      ["tabs and runs of spaces", "\tkeymap.normal \t  j   cursor.down  ", ["keymap.normal", ["j", "cursor.down"]]],
      ["a quoted word", "language.ruby.formatter rubocop \"--config my file.yml\"", ["language.ruby.formatter", ["rubocop", "--config my file.yml"]]],
      ["an empty quoted word", "option.clipboard \"\"", ["option.clipboard", [""]]],
      ["an escaped quote", "keymap.normal \"\\\"\" register.select", ["keymap.normal", ["\"", "register.select"]]],
      ["an escaped backslash", "keymap.normal \"a\\\\b\" x.y", ["keymap.normal", ["a\\b", "x.y"]]],
      ["another backslash stays", "keymap.normal \"a\\nb\" x.y", ["keymap.normal", ["a\\nb", "x.y"]]],
      ["a backslash outside quotes", "keymap.normal <C-\\> x.y", ["keymap.normal", ["<C-\\>", "x.y"]]],
      ["a quote inside a word", "keymap.operator_pending i\" textobject.inner_double_quote", ["keymap.operator_pending", ["i\"", "textobject.inner_double_quote"]]],
      ["a quoted hash", "keymap.normal \"#\" x.y", ["keymap.normal", ["#", "x.y"]]],
      ["a hash inside a word", "keymap.normal a#b x.y", ["keymap.normal", ["a#b", "x.y"]]],
      ["a comment after the value", "option.tabstop 4 # four columns", ["option.tabstop", ["4"]]],
      ["a comment right after a word", "option.tabstop 4 #x", ["option.tabstop", ["4"]]],
      ["UTF-8 in a word", "plugin.hello.greeting ¡Hola!", ["plugin.hello.greeting", ["¡Hola!"]]],
      ["UTF-8 in quotes", "plugin.hello.greeting \"día bueno\"", ["plugin.hello.greeting", ["día bueno"]]],
      ["a carriage return", "option.tabstop 4\r", ["option.tabstop", ["4"]]],
      ["a blank line", "   ", ["", []]],
      ["an empty line", "", ["", []]],
      ["a comment line", "# Options", ["", []]],
      ["an indented comment", "  # Options", ["", []]],
      ["a key with digits and underscores", "plugin.git_signs2.on true", ["plugin.git_signs2.on", ["true"]]],
      ["an unterminated quote", "option.clipboard \"unnamed", "unterminated quote"],
      ["an escaped closing quote", "option.clipboard \"a\\\"", "unterminated quote"],
      ["text after a closing quote", "option.clipboard \"a\"b", "text after a closing quote"],
      ["a control character", "option.tabstop 4\e[31m", "control character"],
      ["a control character in a comment", "# \a", "control character"],
      ["a delete character", "option.tabstop \x7f", "control character"],
      ["an undotted key", "tabstop 4", "invalid key"],
      ["an uppercase key", "Option.Tabstop 4", "invalid key"],
      ["a key with an empty segment", "option..tabstop 4", "invalid key"],
      ["a key ending in a dot", "option. 4", "invalid key"],
      ["a key with a dash", "option.tab-stop 4", "invalid key"],
      ["a quoted key", "\"option.tabstop\" 4", "invalid key"],
      ["a control character in quotes", "option.clipboard \"a\tb\ec\"", "control character"],
      ["a tab in quotes stays", "option.clipboard \"a\tb\"", ["option.clipboard", ["a\tb"]]],
      ["a lone Latin-1 byte in a word", "option.theme caf\xE9", "illegal byte"],
      ["an illegal byte in the key", "option.tab\xFFstop 4", "illegal byte"],
      ["an illegal byte in quotes", "option.clipboard \"a\xFFb\"", "illegal byte"],
      ["an illegal byte in a comment", "option.tabstop 4 # caf\xE9", "illegal byte"],
      ["a truncated sequence", "option.theme \xE2\x82", "illegal byte"],
      ["an overlong slash", "option.theme \xC0\xAF", "illegal byte"],
      ["a surrogate", "option.theme \xED\xA0\x80", "illegal byte"],
      ["above U+10FFFF", "option.theme \xF4\x90\x80\x80", "illegal byte"],
      ["a lone continuation byte", "keymap.normal \x80 cursor.down", "illegal byte"],
      ["four-byte UTF-8 stays", "plugin.hello.greeting \u{1F600}", ["plugin.hello.greeting", ["\u{1F600}"]]],
      ["UTF-8 in a comment stays", "option.tabstop 4 # quatre espaces, \u00E9", ["option.tabstop", ["4"]]]
    ]) do |text|
      read(text.to_s)
    end

    # A file: rows are [label, text, [kept lines, problems]].
    t.table([
      ["comments, blanks, and settings", "# a comment\n\noption.tabstop 4 # four\nkeymap.normal j cursor.down\n", [["3 option|tabstop [\"4\"]", "4 keymap|normal [\"j\", \"cursor.down\"]"], []]],
      ["no final newline", "option.tabstop 4", [["1 option|tabstop [\"4\"]"], []]],
      ["carriage returns", "option.tabstop 4\r\noption.number true\r\n", [["1 option|tabstop [\"4\"]", "2 option|number [\"true\"]"], []]],
      ["a malformed line among good ones", "option.tabstop 4\noption.clipboard \"x\noption.number true\n", [["1 option|tabstop [\"4\"]", "3 option|number [\"true\"]"], [".caratrc:2: unterminated quote"]]],
      ["an unknown scope", "editor.font mono\n", [[], [".caratrc:1: unknown setting editor.font"]]],
      ["a language command", "language.ruby.lsp ruby-lsp --debug\n", [["1 language|ruby.lsp [\"ruby-lsp\", \"--debug\"]"], []]],
      ["the trusted roots", "language.trusted_roots ~/src /work\n", [["1 language|trusted_roots [\"~/src\", \"/work\"]"], []]],
      ["an unknown language setting", "language.ruby.linter rubocop\nlanguage.ruby x\n", [[], [".caratrc:1: unknown language setting linter", ".caratrc:2: unknown setting language.ruby"]]],
      ["a language setting not supported yet", "language.ruby.formatter rubocop\n", [[], [".caratrc:1: language setting formatter is not supported yet"]]],
      ["a root command in the user file", "language.ruby.lsp.root /work docker compose exec app ruby-lsp\n", [["1 language|ruby.lsp.root [\"/work\", \"docker\", \"compose\", \"exec\", \"app\", \"ruby-lsp\"]"], []]],
      ["a root command without a command", "language.ruby.lsp.root /work\nlanguage.ruby.lsp.root\n", [[], [".caratrc:1: language.ruby.lsp.root needs a root and a command", ".caratrc:2: language.ruby.lsp.root needs a root and a command"]]],
      # The config-files scenario of that name.
      ["A root that is not a root is reported", "language.ruby.lsp.root src docker\nlanguage.ruby.lsp.root /a/./b docker\nlanguage.ruby.lsp.root /a/../b docker\nlanguage.ruby.lsp.root /a/b docker\n", [["4 language|ruby.lsp.root [\"/a/b\", \"docker\"]"], [".caratrc:1: language.ruby.lsp.root src is not a root", ".caratrc:2: language.ruby.lsp.root /a/./b is not a root", ".caratrc:3: language.ruby.lsp.root /a/../b is not a root"]]],
      ["a root under the home or ending in a slash is a root", "language.ruby.lsp.root ~/src docker\nlanguage.ruby.lsp.root ~ docker\nlanguage.ruby.lsp.root /a/ docker\nlanguage.ruby.lsp.root ~src docker\n", [["1 language|ruby.lsp.root [\"~/src\", \"docker\"]", "2 language|ruby.lsp.root [\"~\", \"docker\"]", "3 language|ruby.lsp.root [\"/a/\", \"docker\"]"], [".caratrc:4: language.ruby.lsp.root ~src is not a root"]]],
      ["an illegal byte in each scope", "option.theme caf\xE9\nkeymap.normal x a\xFF.b\nplugin.hello.greeting \xC0\xAF\nlanguage.ruby.lsp ruby-lsp\xFE\noption.tabstop 4\n", [["5 option|tabstop [\"4\"]"], [".caratrc:1: illegal byte", ".caratrc:2: illegal byte", ".caratrc:3: illegal byte", ".caratrc:4: illegal byte"]]]
    ]) do |text|
      config_of(text.to_s, true)
    end
    t.assert_equal([[], [".caratrc:1: language commands are not read from a project file"]], config_of("language.ruby.lsp ./evil\n", false), "an untrusted file cannot set language commands")
    t.assert_equal([[], [".caratrc:1: language commands are not read from a project file"]], config_of("language.trusted_roots /\n", false), "an untrusted file cannot trust a directory")
    t.assert_equal([[], [".caratrc:1: language commands are not read from a project file"]], config_of("language.ruby.lsp.root / ./evil\n", false), "a root command in the project file is refused")
    t.assert_equal([["1 keymap|normal [\"x\", \"cursor.down\"]", "2 keymap|normal [\"y\", \"none\"]", "5 keymap|normal [\"z\"]"], [".caratrc:3: key sequences are not read from a project file", ".caratrc:4: keymap.leader is not read from a project file"]], config_of("keymap.normal x cursor.down\nkeymap.normal y none\nkeymap.normal q :e<Space>.git/config<CR>\nkeymap.leader ,\nkeymap.normal z\n", false), "an untrusted file binds actions and none but no key sequence or leader")
    t.assert_equal([["1 keymap|normal [\"q\", \":w<CR>\"]"], []], config_of("keymap.normal q :w<CR>\n", true), "a trusted file binds a key sequence")
    # Scenario: A write or quit binding in the project file.
    # Scenario: A command-line binding in any mode.
    # Scenario: A plugin's file action in the project file.
    # Every refused action in turn, named in its problem.
    refused = "is not bound from a project file"
    t.table([
      ["an untrusted file cannot bind file.save", "keymap.normal j file.save\n", [[], [".caratrc:1: file.save #{refused}"]]],
      ["an untrusted file cannot bind quit.all", "keymap.normal j quit.all\n", [[], [".caratrc:1: quit.all #{refused}"]]],
      ["an untrusted file cannot bind quit.write_all", "keymap.insert j quit.write_all\n", [[], [".caratrc:1: quit.write_all #{refused}"]]],
      ["an untrusted file cannot bind window.quit", "keymap.visual j window.quit\n", [[], [".caratrc:1: window.quit #{refused}"]]],
      ["an untrusted file cannot bind cmdline.execute", "keymap.cmdline <Space> cmdline.execute\n", [[], [".caratrc:1: cmdline.execute #{refused}"]]],
      ["an untrusted file cannot bind cmdline.backspace", "keymap.operator_pending j cmdline.backspace\n", [[], [".caratrc:1: cmdline.backspace #{refused}"]]],
      ["an untrusted file cannot bind cmdline.history_older", "keymap.normal k cmdline.history_older\n", [[], [".caratrc:1: cmdline.history_older #{refused}"]]],
      ["an untrusted file cannot bind cmdline.history_newer", "keymap.visual_block k cmdline.history_newer\n", [[], [".caratrc:1: cmdline.history_newer #{refused}"]]],
      ["an untrusted file cannot bind plugin.explorer.delete", "keymap.normal x plugin.explorer.delete\n", [[], [".caratrc:1: plugin.explorer.delete #{refused}"]]],
      ["an untrusted file cannot bind an action no allowlist entry names", "keymap.insert j foo.bar\n", [[], [".caratrc:1: foo.bar #{refused}"]]],
      ["an untrusted file binds a window action the allowlist names", "keymap.normal j window.split\n", [["1 keymap|normal [\"j\", \"window.split\"]"], []]]
    ]) do |text|
      config_of(text.to_s, false)
    end
    t.assert_equal([["1 keymap|normal [\"j\", \"file.save\"]", "2 keymap|cmdline [\"<Space>\", \"cmdline.execute\"]", "3 keymap|normal [\"k\", \"mode.cmdline\"]"], []], config_of("keymap.normal j file.save\nkeymap.cmdline <Space> cmdline.execute\nkeymap.normal k mode.cmdline\n", true), "a trusted file binds a write and the command line")
    t.assert_equal([["1 keymap|normal [\"<F4>\", \"mode.cmdline\"]", "2 keymap|normal [\"ZZ\", \"none\"]"], []], config_of("keymap.normal <F4> mode.cmdline\nkeymap.normal ZZ none\n", false), "an untrusted file opens the command line and unbinds a quit")
    t.assert_equal([["1 option|tabstop [\"3\"]"], []], config_of("option.tabstop 3\n", false), "an untrusted file sets anything else")

    # Several files: load order, the last line, notes, and the order of
    # problems.
    config = D::Config.new
    config.read_defaults("config/default.caratrc", "option.tabstop 2\nlanguage.ruby.lsp ruby-lsp\n")
    config.read("~/.config/carat/caratrc", "option.tabstop 4\nbad line\n", true)
    config.refuse("extra", "cannot be read")
    config.read(".caratrc", "option.number false\nlanguage.ruby.lsp ./evil\noption.tabstop 3\n", false)
    t.assert_equal(["3", "ruby-lsp", true, false], [config.last("option.tabstop").words[0], config.last("language.ruby.lsp").words[0], config.shipped?(config.line_at(0)), config.shipped?(config.line_at(2))], "the last line of a key wins and the defaults are the shipped lines")
    t.assert_equal(true, config.last("option.wrap").nil?, "a key no line sets has no last line")
    config.note(config.last("option.number"), "a later note")
    config.note(config.line_at(0), "an early note")
    t.assert_equal([
      "config/default.caratrc:1: an early note",
      "~/.config/carat/caratrc:2: invalid key",
      "extra: cannot be read",
      ".caratrc:1: a later note",
      ".caratrc:2: language commands are not read from a project file"
    ], config.report, "problems are reported in file and line order, whoever noted them")

    # Runs noted out of order, two notes on one line each: the line order,
    # and on one line the order noted.
    runs = D::Config.new
    runs.read(".caratrc", "option.a 1\noption.b 1\noption.c 1\noption.d 1\n", true)
    ["4 d1", "2 b1", "3 c1", "1 a1", "3 c2", "4 d2", "2 b2", "1 a2"].each do |note|
      runs.note(runs.line_at(note[0, 1].to_i - 1), note[2, 2].to_s)
    end
    t.assert_equal([".caratrc:1: a1", ".caratrc:1: a2", ".caratrc:2: b1", ".caratrc:2: b2", ".caratrc:3: c1", ".caratrc:3: c2", ".caratrc:4: d1", ".caratrc:4: d2"], runs.report, "five runs of notes merge into line order, each line's notes as noted")

    # An odd number of runs, each one note of a line read after the next:
    # the last run is carried over by the first round and merged by the
    # second.
    odd = D::Config.new
    odd.read(".caratrc", "option.a 1\noption.b 1\noption.c 1\n", true)
    ["3 c1", "2 b1", "1 a1"].each do |note|
      odd.note(odd.line_at(note[0, 1].to_i - 1), note[2, 2].to_s)
    end
    t.assert_equal([".caratrc:1: a1", ".caratrc:2: b1", ".caratrc:3: c1"], odd.report, "three runs of notes, the last one carried over, merge into line order")

    # A hostile file of many bad lines, two readers interleaving their
    # problems: every one is reported in line order.
    text = +""
    expected = []
    n = 1
    while n <= 20_000
      if n.odd?
        text << "option.tabstop wide\n"
        expected << ".caratrc:#{n}: option.tabstop takes a number"
      else
        text << "editor.font mono\n"
        expected << ".caratrc:#{n}: unknown setting editor.font"
      end
      n += 1
    end
    many = D::Config.new
    many.read(".caratrc", text, false)
    D::Options.from_config(many)
    t.assert_equal([20_000, true], [many.report.length, many.report == expected], "20,000 interleaved problems are all reported in line order")

    # Values: rows are [label, [words, kind], [valid, text]].
    t.cases([
      ["true", [["true"], "bool"], [true, "true"]],
      ["false", [["false"], "bool"], [true, "false"]],
      ["yes is not a flag", [["yes"], "bool"], [false, "yes"]],
      ["a number", [["42"], "integer"], [true, "42"]],
      ["nine digits", [["999999999"], "integer"], [true, "999999999"]],
      ["ten digits", [["9999999999"], "integer"], [false, "9999999999"]],
      ["a negative number", [["-2"], "integer"], [false, "-2"]],
      ["a word is not a number", [["wide"], "integer"], [false, "wide"]],
      ["a word", [["x"], "string"], [true, "x"]],
      ["an empty word", [[""], "string"], [true, ""]],
      ["two words are not one", [["a", "b"], "string"], [false, "a"]],
      ["no word is not one", [[], "string"], [false, ""]],
      ["a list", [["a", "b c"], "list"], [true, "a\nb c"]],
      ["an empty list", [[], "list"], [true, ""]],
      ["an unknown kind", [["x"], "float"], [false, "x"]]
    ]) do |input|
      words = []
      input[0].each { |word| words << word.to_s }
      kind = input[1].to_s
      [D::RcValue.valid?(words, kind), D::RcValue.text(words, kind)]
    end
    t.assert_equal(["takes true or false", "takes a number", "takes one word", "takes a list of words"], [D::RcValue.expectation("bool"), D::RcValue.expectation("integer"), D::RcValue.expectation("string"), D::RcValue.expectation("list")], "each kind says what it takes")

    t.finish
  end
end

DomainRcParserTest.main if __FILE__ == $0
