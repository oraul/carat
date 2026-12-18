require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The helpers of the lint test that answer several values answer a record
# with typed readers, never an array to destructure or to read back through
# Carat::Json.element (docs/spinel-notes.md): the declaration a file is
# expected to hold, and the name and type of a reader or a keyword.
module LintRecordsTest
  # The declaration expected of a file as "namespaces base", "none" for a
  # file that holds no one-class declaration. A typed helper: a table value
  # is untyped, and an untyped argument widens the library method it
  # reaches for every test (docs/spinel-notes.md).
  #: (untyped) -> String # a table value is mixed
  def self.declared(path)
    declaration = LintTest.expected_declaration(path.to_s)
    return "none" unless declaration.declared?
    declaration.namespaces.join("::") + " " + declaration.base
  end

  # The typed readers of a text as "name:type" joined with commas.
  #: (untyped) -> String # a table value is mixed
  def self.readers(text)
    out = []
    LintTest.typed_readers(text.to_s).each { |reader| out << "#{reader.name}:#{reader.type}" }
    out.join(",")
  end

  # The typed keywords of the initialize signature of a text, as readers
  # shows its readers.
  #: (untyped) -> String # a table value is mixed
  def self.keywords(text)
    out = []
    LintTest.signature_keywords(text.to_s).each { |keyword| out << "#{keyword.name}:#{keyword.type}" }
    out.join(",")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_records")

    # Rows are [label, path, the declaration expected of the file].
    t.table([
      ["a use case is in the use case namespace", "carat/use_cases/actions/window_handler.rb", "Carat::UseCases WindowHandler"],
      ["a plugin file adds the plugin's namespace", "carat/plugins/explorer/file_icons.rb", "Carat::Plugins::Explorer FileIcons"],
      ["a file of the plugins directory is in Plugins", "carat/plugins/registry.rb", "Carat::Plugins Registry"],
      ["a domain file is in the domain namespace", "carat/domain/ex_name.rb", "Carat::Domain ExName"],
      ["a file named an exception declares none", "carat/domain/json.rb", "none"],
      ["a file of no layer declares none", "carat/plugin_api.rb", "none"],
      ["a file too deep in a plugin declares none", "carat/plugins/explorer/deep/x.rb", "none"]
    ]) do |path|
      declared(path)
    end

    # Rows are [label, the text of a class, its typed readers as name:type].
    t.table([
      ["a reader of one name keeps its bare type", "attr_reader :clock #: Ports::ClockPort\nattr_reader :a, :b #: Integer\nattr_reader :depth #: Integer\nattr_reader :plain\n", "clock:ClockPort,depth:Integer"],
      ["a namespaced type keeps its last name", "  attr_reader :host #: PluginApi::Host\n", "host:Host"],
      ["a reader with no type is left out", "attr_reader :plain\n", ""],
      ["a text with no reader has none", "def x\nend\n", ""]
    ]) do |text|
      readers(text)
    end

    # Rows are [label, the text of a class, the keywords of its initialize
    # signature as name:type].
    t.table([
      ["each keyword with a type", "#: (open_float: Integer, close_float: Ports::CloseFloat) -> void\ndef initialize(open_float:, close_float:)\n", "open_float:Integer,close_float:CloseFloat"],
      ["a part with no name and type is left out", "#: (open_float: Integer, nothing) -> void\ndef initialize(open_float:, nothing)\n", "open_float:Integer"],
      ["a signature with no keyword has none", "#: () -> void\ndef initialize()\n", ""]
    ]) do |text|
      keywords(text)
    end

    t.finish
  end
end

LintRecordsTest.main if __FILE__ == $0
