require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The root check of the language server client over the doubles: a file
# whose links leave the working directory is not kept on the server, one
# whose links cannot be resolved is taken as outside, and one nothing is
# at yet is judged by its name. FakeProcesses records what the editor
# sends; every exchange happens at an idle tick (wait).
module AdaptersLanguageLinksTest
  INIT = "{\"jsonrpc\":\"2.0\",\"id\":1,\"result\":{\"capabilities\":{\"textDocumentSync\":1},\"serverInfo\":{\"name\":\"ruby-lsp\"}}}"

  # An editor over a.rb in /project, a trusted root, whose server
  # announcing sync kind 1 is ready, with d.rb in the project and c.rb
  # outside it.
  #: () -> Carat::Doubles::EditorHarness
  def self.ready
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/project")
    files.put("a.rb", "x = 1\n")
    files.put("d.rb", "z = 3\n")
    files.put("/elsewhere/c.rb", "y = 2\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 10, cols: 60, plugins: [])
    h.processes.install("ruby-lsp")
    h.open("a.rb")
    h.wait
    h.messages.body(1, INIT)
    h.wait
    h
  end

  # The methods sent since a count of bodies.
  #: (Carat::Doubles::EditorHarness, Integer) -> Array[String]
  def self.sent_since(h, from)
    h.processes.methods_sent.drop(from.to_i)
  end

  # What a file is sent when it is opened: the methods joined, or "none".
  #: (Carat::Doubles::EditorHarness, String) -> String
  def self.opened_sent(h, path)
    n = h.processes.bodies.length
    h.type(":e #{path}<CR>")
    h.wait
    sent = sent_since(h, n)
    sent.empty? ? "none" : sent.join(",")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_language_links")

    # Scenario "A file that becomes a link out of the project is no more
    # sent": d.rb is opened on the server, then replaced by a link to a
    # file outside the project; the next change closes it and neither it
    # nor the write after it is sent.
    h = ready
    t.assert_equal("textDocument/didOpen", opened_sent(h, "d.rb"), "a file under the working directory is opened on the server")
    h.files.link_to("d.rb", "/elsewhere/c.rb")
    n = h.processes.bodies.length
    h.type("x")
    h.wait
    t.assert_equal(["textDocument/didClose"], sent_since(h, n), "A file that becomes a link out of the project is no more sent: its change is closed, not sent")
    h.type(":w<CR>")
    h.wait
    t.assert_equal(["textDocument/didClose"], sent_since(h, n), "a write of a file that became a link out of the project is not sent")

    # Scenario "A link whose target cannot be resolved is never opened on
    # the server": the path exists, its links lead nowhere, so it is
    # taken as outside.
    h = ready
    h.files.put("gone.rb", "w = 4\n")
    h.files.link_to("gone.rb", "/elsewhere/missing.rb")
    t.assert_equal("none", opened_sent(h, "gone.rb"), "A link whose target cannot be resolved is never opened on the server")

    # A path nothing is at yet is judged by its name alone.
    h = ready
    t.assert_equal("textDocument/didOpen", opened_sent(h, "fresh.rb"), "a path nothing is at yet is judged by its name and opened")

    t.finish
  end
end

AdaptersLanguageLinksTest.main if __FILE__ == $0
