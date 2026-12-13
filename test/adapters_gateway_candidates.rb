require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The candidates the language gateway makes of a completion answer: the
# text of an item is its text edit's only when the edit's range starts at
# the word start, and an answer marked incomplete is asked again when the
# word grows.
module AdaptersGatewayCandidatesTest
  J = Carat::Json
  D = Carat::Domain

  # The editor over the production completion source in the trusted
  # /project, a.rb empty, its server ready and completing.
  class Bench
    attr_reader :terminal #: Carat::Doubles::FakeTerminal
    attr_reader :processes #: Carat::Doubles::FakeProcesses
    attr_reader :messages #: Carat::Doubles::MemoryQueue
    attr_reader :assembly #: Carat::Adapters::EditorAssembly

    #: (terminal: Carat::Doubles::FakeTerminal, processes: Carat::Doubles::FakeProcesses, messages: Carat::Doubles::MemoryQueue, assembly: Carat::Adapters::EditorAssembly) -> void
    def initialize(terminal:, processes:, messages:, assembly:)
      @terminal = terminal
      @processes = processes
      @messages = messages
      @assembly = assembly
    end

    # Types keys in Vim notation, one read per key.
    #: (String) -> void
    def type(notation)
      codes = D::KeyNotation.parse(notation, "").codes
      i = 0
      while i < codes.length
        @terminal.push(Carat::Adapters::KeyDecoder.encode(codes[i]))
        wait
        wait while @assembly.controller.decoder.pending?
        i += 1
      end
    end

    # One idle read.
    #: () -> void
    def wait
      @assembly.controller.pump(@assembly.state)
      @assembly.render(12, 80)
    end

    # How many completion requests were sent.
    #: () -> Integer
    def asked
      @processes.methods_sent.count("textDocument/completion")
    end

    # The id of the last completion request sent, 0 for none.
    #: () -> Integer
    def last_id
      bodies = @processes.bodies
      i = bodies.length - 1
      while i >= 0
        value = J.parse(bodies[i].to_s)
        return J.field(value, "id").to_i if J.field(value, "method") == "textDocument/completion"
        i -= 1
      end
      0
    end

    # Idle reads until count completion requests were sent, at most 30.
    #: (Integer) -> void
    def until_asked(count)
      n = 0
      while n < 30 && asked < count
        wait
        n += 1
      end
    end

    # The text of each candidate the popup holds, by label.
    #: () -> Hash[String, String]
    def texts
      out = { "" => "" }
      out.clear
      list = @assembly.completion_menu.candidates
      i = 0
      while i < list.count
        out[list.at(i).label] = list.at(i).text
        i += 1
      end
      out
    end

    # The labels the popup shows in order.
    #: () -> Array[String]
    def shown
      menu = @assembly.completion_menu
      out = [""]
      out.clear
      return out unless menu.showing?
      i = 0
      while i < menu.matches.length
        out << menu.candidates.at(menu.matches[i]).label
        i += 1
      end
      out
    end
  end

  #: () -> Bench
  def self.bench
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/project")
    files.put("a.rb", "\n")
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 12, cols: 80)
    processes = Carat::Doubles::FakeProcesses.new
    processes.install("ruby-lsp")
    messages = Carat::Doubles::MemoryQueue.new
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\noption.icons ascii\n"))
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: config, processes: processes, messages: messages, completions: Carat::Adapters::ServerCompletions.new, tasks: Carat::Doubles::ManualAsync.new, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [])
    b = Bench.new(terminal: terminal, processes: processes, messages: messages, assembly: assembly)
    assembly.screen_presenter.enter
    assembly.open("a.rb")
    b.wait
    init = { "capabilities" => { "completionProvider" => {}, "textDocumentSync" => { "change" => 2 } }, "serverInfo" => { "name" => "ruby-lsp" } }
    messages.body(1, J.generate({ "jsonrpc" => "2.0", "id" => 1, "result" => init }))
    b.wait
    b
  end

  # Answers the last completion request with the items.
  #: (Bench, bool, Array[untyped]) -> void # a table value is mixed
  def self.reply(b, incomplete, items)
    b.messages.body(1, J.generate({ "jsonrpc" => "2.0", "id" => b.last_id, "result" => { "isIncomplete" => incomplete, "items" => items } }))
    b.wait
  end

  # A text edit of the line and character given.
  #: (Integer, Integer, String) -> Hash[String, untyped] # the rows read are mixed
  def self.edit(line, character, text)
    { "newText" => text, "range" => { "start" => { "line" => line, "character" => character }, "end" => { "line" => line, "character" => character + 2 } } }
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_gateway_candidates")

    # A text edit counts only from the word start: line 0, character 0
    # for the word "fi" typed on the first line.
    b = bench
    b.type("ifi")
    b.until_asked(1)
    insert_edit = { "newText" => "ins(", "insert" => { "start" => { "line" => 0, "character" => 0 }, "end" => { "line" => 0, "character" => 2 } }, "replace" => { "start" => { "line" => 0, "character" => 0 }, "end" => { "line" => 0, "character" => 5 } } }
    reply(b, false, [
      { "label" => "file_name", "textEdit" => edit(0, 0, "file_name(") },
      { "label" => "filter", "insertText" => "filter!", "textEdit" => edit(0, 1, "elsewhere") },
      { "label" => "final", "textEdit" => edit(3, 0, "other_line") },
      { "label" => "fire", "textEdit" => { "newText" => "no_range" } },
      { "label" => "fit", "insertText" => "fit_in", "textEdit" => { "newText" => "no_range" } },
      { "label" => "fix", "textEdit" => insert_edit },
      { "label" => "fig", "insertText" => "fig_text" },
      { "label" => "fib", "textEdit" => edit(0, 0, "fib_at_start"), "insertText" => "fib_insert" }
    ])
    texts = b.texts
    t.assert_equal("file_name(", texts["file_name"].to_s, "an edit that starts at the word start gives the text")
    t.assert_equal("filter!", texts["filter"].to_s, "an edit that starts inside the word gives its insert text")
    t.assert_equal("final", texts["final"].to_s, "an edit on another line gives the label")
    t.assert_equal("fire", texts["fire"].to_s, "an edit with no range gives the label")
    t.assert_equal("fit_in", texts["fit"].to_s, "an edit with no range gives the insert text")
    t.assert_equal("ins(", texts["fix"].to_s, "an insert and replace edit counts by its insert range")
    t.assert_equal("fig_text", texts["fig"].to_s, "an item with no edit gives its insert text")
    t.assert_equal("fib_at_start", texts["fib"].to_s, "an edit at the word start wins over the insert text")

    # An answer marked incomplete is asked again when the word grows.
    b = bench
    b.type("ifi")
    b.until_asked(1)
    reply(b, true, [{ "label" => "file_name", "kind" => 6 }, { "label" => "filter", "kind" => 3 }])
    t.assert_equal([1, ["filter", "file_name"]], [b.asked, b.shown], "an incomplete answer fills the popup")
    b.type("l")
    b.until_asked(2)
    t.assert_equal(2, b.asked, "an incomplete answer is asked again when the word grows")
    reply(b, true, [{ "label" => "filter", "kind" => 3 }, { "label" => "filler", "kind" => 3 }])
    t.assert_equal(["filter", "filler"], b.shown, "the new answer replaces the candidates")
    b.type("<BS>")
    8.times { b.wait }
    t.assert_equal(2, b.asked, "a word that shrinks is not asked again")
    b.type("l")
    8.times { b.wait }
    t.assert_equal(2, b.asked, "a word no longer than the answered one is not asked again")
    b.type("t")
    b.until_asked(3)
    t.assert_equal(3, b.asked, "a word that grows past the answered one is asked again")

    # A complete answer is kept for the longer word.
    b = bench
    b.type("ifi")
    b.until_asked(1)
    reply(b, false, [{ "label" => "file_name", "kind" => 6 }, { "label" => "filter", "kind" => 3 }])
    b.type("l")
    8.times { b.wait }
    t.assert_equal(1, b.asked, "a complete answer serves the longer word")

    t.finish
  end
end

AdaptersGatewayCandidatesTest.main if __FILE__ == $0
