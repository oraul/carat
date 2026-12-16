require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# What the gateway sends a server whose textDocumentSync kind is
# incremental when a buffer is reloaded: the whole text when only its
# line ending changed, nothing when nothing changed.
module AdaptersGatewaySyncTest
  J = Carat::Json

  # An editor over a.rb holding text in /project, which the user file
  # trusts, its server ready and announcing sync kind 2.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.synced(text)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/project")
    files.put("a.rb", text.to_s)
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 10, cols: 60, plugins: [])
    h.processes.install("ruby-lsp")
    h.open("a.rb")
    h.wait
    init = "{\"jsonrpc\":\"2.0\",\"id\":1,\"result\":{\"capabilities\":{\"textDocumentSync\":2},\"serverInfo\":{\"name\":\"ruby-lsp\"}}}"
    h.messages.body(1, init)
    h.wait
    h
  end

  # The change the server is sent when the file on disk becomes text and
  # the buffer is reloaded: "none", "whole <text>", or "ranged".
  #: (String, String) -> String
  def self.reloaded(first, second)
    h = synced(first.to_s)
    h.files.put("a.rb", second.to_s)
    n = h.processes.bodies.length
    h.type(":e!<CR>")
    h.wait
    h.wait
    sent = h.processes.methods_sent.drop(n)
    return "none" unless sent.include?("textDocument/didChange")
    change = J.reach(J.parse(h.processes.bodies.last.to_s), "params.contentChanges.0")
    J.field(change, "range").is_a?(Hash) ? "ranged" : "whole #{J.field(change, "text").to_s.gsub("\r", "R").gsub("\n", "N")}"
  end

  # The version of the last change sent after a reload, 0 for none.
  #: (String, String) -> Integer
  def self.version_after(first, second)
    h = synced(first.to_s)
    h.files.put("a.rb", second.to_s)
    h.type(":e!<CR>")
    h.wait
    h.wait
    last = J.parse(h.processes.bodies.last.to_s)
    J.field(last, "method") == "textDocument/didChange" ? J.reach(last, "params.textDocument.version").to_i : 0
  end

  # Whether the gateway finds the lines a server was sent, joined by bars
  # in sent, equal to the buffer's, joined by bars in text, the server
  # holding them under a.rb.
  #: (String, String) -> bool
  def self.unchanged(sent, text)
    server = Carat::Domain::LanguageServer.new(language: "ruby", words: ["ruby-lsp"], name: "ruby-lsp", handle: 1)
    server.texts["a.rb"] = sent.split("|")
    Carat::Adapters::JsonRpcLanguageGateway.sent_unchanged?(server, "a.rb", text.split("|"))
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_gateway_sync")

    # The comparison of the lines sent with the buffer's, made in place.
    t.cases([
      ["the same lines are unchanged", ["x = 1|y = 2", "x = 1|y = 2"], true],
      ["no lines on both sides are unchanged", ["", ""], true],
      ["a changed line is a change", ["x = 1|y = 2", "x = 1|y = 3"], false],
      ["a longer buffer is a change", ["x = 1", "x = 1|y = 2"], false],
      ["a shorter buffer is a change", ["x = 1|y = 2", "x = 1"], false]
    ]) do |input|
      unchanged(input[0].to_s, input[1].to_s)
    end
    server = Carat::Domain::LanguageServer.new(language: "ruby", words: ["ruby-lsp"], name: "ruby-lsp", handle: 1)
    t.assert_equal(false, Carat::Adapters::JsonRpcLanguageGateway.sent_unchanged?(server, "a.rb", ["x = 1"]), "a document never sent is a change")

    # A reload under incremental sync. Rows are [label, [the text the
    # server was sent, the text of the file reloaded], what is sent].
    t.cases([
      ["a reload of the same text sends nothing", ["x = 1\ny = 2\n", "x = 1\ny = 2\n"], "none"],
      ["a reload that only changes the line ending sends the whole text", ["x = 1\ny = 2\n", "x = 1\r\ny = 2\r\n"], "whole x = 1RNy = 2RN"],
      ["a reload that changes a line sends a ranged change", ["x = 1\ny = 2\n", "x = 1\ny = 3\n"], "ranged"],
      ["a reload that changes the line ending and a line sends the whole text", ["x = 1\ny = 2\n", "x = 1\r\ny = 3\r\n"], "whole x = 1RNy = 3RN"]
    ]) do |input|
      reloaded(input[0].to_s, input[1].to_s)
    end

    t.assert_equal(2, version_after("x = 1\ny = 2\n", "x = 1\r\ny = 2\r\n"), "the change of the line ending is a new version of the document")

    t.finish
  end
end

AdaptersGatewaySyncTest.main if __FILE__ == $0
