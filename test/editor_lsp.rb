require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# :LspStart, :LspRestart, and the lsp slot on the drawn status bar.
module EditorLspTest
  INIT = "{\"jsonrpc\":\"2.0\",\"id\":1,\"result\":{\"capabilities\":{}}}"

  # An editor over a file in /project, which the user file trusts,
  # ruby-lsp installed when installed is true.
  #: (String, bool) -> Carat::Doubles::EditorHarness
  def self.editor(path, installed)
    open_in(path, installed, "language.trusted_roots /project\n")
  end

  # An editor over a file in /project, which nothing trusts.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.untrusted(path)
    open_in(path, true, "")
  end

  # An editor over a file, the user file holding user.
  #: (String, bool, String) -> Carat::Doubles::EditorHarness
  def self.open_in(path, installed, user)
    open_body(path, installed, user, "x = 1\n")
  end

  # open_in over an a.rb holding body.
  #: (String, bool, String, String) -> Carat::Doubles::EditorHarness
  def self.open_body(path, installed, user, body)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.rb", body)
    files.put("b.txt", "text\n")
    config = Carat::Doubles::FixedConfig.with_user(user.to_s)
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 10, cols: 60, plugins: [])
    h.processes.install("ruby-lsp") if installed
    h.open(path.to_s)
    h.wait
    h
  end

  # An editor whose server answered initialize and then published an
  # error on row 0, with the ascii icons, its message two lines with an escape sequence, and a
  # hint on the same row.
  #: () -> Carat::Doubles::EditorHarness
  def self.published
    h = open_in("a.rb", true, "language.trusted_roots /project\noption.icons ascii\n")
    h.messages.body(1, INIT)
    h.wait
    uri = Carat::Json.reach(Carat::Json.parse(h.processes.bodies[2]), "params.textDocument.uri")
    start = { "start" => { "line" => 0, "character" => 0 } }
    list = [{ "range" => start, "severity" => 4, "message" => "a hint" }, { "range" => start, "severity" => 1, "message" => "expected end\nfound EOF\e[31m" }]
    h.messages.body(1, Carat::Json.generate({ "jsonrpc" => "2.0", "method" => "textDocument/publishDiagnostics", "params" => { "uri" => uri, "diagnostics" => list } }))
    h.wait
    h.type("0")
    h
  end

  # An editor over five lines whose server published, below the cursor's
  # line 1, an error at column 4 of line 2, a warning at column 0 of line
  # 3, an information on line 4, and a hint on line 5.
  #: () -> Carat::Doubles::EditorHarness
  def self.severities
    h = open_body("a.rb", true, "language.trusted_roots /project\noption.icons ascii\n", "x = 1\ny = 2\nz = 3\nw = 4\nv = 5\n")
    h.messages.body(1, INIT)
    h.wait
    uri = Carat::Json.reach(Carat::Json.parse(h.processes.bodies[2]), "params.textDocument.uri")
    list = [
      { "range" => { "start" => { "line" => 1, "character" => 4 } }, "severity" => 1, "message" => "an error" },
      { "range" => { "start" => { "line" => 2, "character" => 0 } }, "severity" => 2, "message" => "a warning" },
      { "range" => { "start" => { "line" => 3, "character" => 0 } }, "severity" => 3, "message" => "an information" },
      { "range" => { "start" => { "line" => 4, "character" => 0 } }, "severity" => 4, "message" => "a hint" }
    ]
    h.messages.body(1, Carat::Json.generate({ "jsonrpc" => "2.0", "method" => "textDocument/publishDiagnostics", "params" => { "uri" => uri, "diagnostics" => list } }))
    h.wait
    h.type("0")
    h.redraw
    h
  end

  # The name of the group a drawn cell is in, without its layer.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> String
  def self.group_name(h, row, col)
    Carat::Domain::Highlight.name_of(Carat::Domain::Highlight.base(h.frame.hl_at(row, col)))
  end

  # What a case shows: the message and the status row's lsp part.
  #: (untyped) -> String # a table value is mixed
  def self.run(name)
    case name.to_s
    when "starting"
      h = editor("a.rb", true)
    when "ready"
      h = editor("a.rb", true)
      h.messages.body(1, INIT)
      h.wait
    when "crashed"
      h = editor("a.rb", true)
      h.messages.push(Carat::Domain::ServiceMessage.new(handle: 1, kind: "exit", text: ""))
      h.wait
    when "restart after a crash"
      h = editor("a.rb", true)
      h.messages.push(Carat::Domain::ServiceMessage.new(handle: 1, kind: "exit", text: ""))
      h.wait
      h.type(":LspRestart<CR>")
      h.wait
      return "#{h.processes.spawned.length} #{h.message}|#{h.assembly.status_slots.lsp_label}"
    when "restart a running server"
      h = editor("a.rb", true)
      h.messages.body(1, INIT)
      h.wait
      h.type(":LspRestart<CR>")
      h.wait
      return "#{h.processes.methods_sent.join(",")}|#{h.assembly.status_slots.lsp_label}"
    when "restart stops only the old server"
      h = editor("a.rb", true)
      h.messages.body(1, INIT)
      h.wait
      h.type(":LspRestart<CR>")
      h.wait
      return "#{h.processes.stopped.join(",")}|#{h.processes.spawned.length}"
    when "untrusted"
      h = untrusted("a.rb")
      h.wait
      h.redraw
      return "#{h.processes.spawned.length}|#{h.status_row.strip}"
    when "start untrusted"
      h = untrusted("a.rb")
      h.type(":LspStart<CR>")
      h.wait
      return "#{h.processes.spawned.join(",")} #{h.message}|#{h.assembly.status_slots.lsp_label}"
    when "start a running server"
      h = editor("a.rb", true)
      h.type(":LspStart<CR>")
      h.wait
      return "#{h.processes.spawned.join(",")} #{h.message}|#{h.assembly.status_slots.lsp_label}"
    when "start after a crash"
      h = editor("a.rb", true)
      h.messages.push(Carat::Domain::ServiceMessage.new(handle: 1, kind: "exit", text: ""))
      h.wait
      h.type(":LspStart<CR>")
      h.wait
      return "#{h.processes.spawned.length} #{h.message}|#{h.assembly.status_slots.lsp_label}"
    when "diagnostics"
      h = published
      h.redraw
      return "#{h.message_row.strip}|#{h.row(0).rstrip}|#{h.status_row.strip}"
    when "message group"
      h = published
      h.redraw
      return "#{group_name(h, 0, 0)}|#{group_name(h, 0, 6)}|#{group_name(h, 0, 12)}|#{group_name(h, 0, 13)}|#{group_name(h, 0, 38)}"
    when "message cut"
      h = published
      h.resize(10, 24)
      h.redraw
      return "#{h.row(0).rstrip}|#{group_name(h, 0, 21)}"
    when "message without room"
      h = published
      h.resize(10, 13)
      h.redraw
      return h.row(0).rstrip
    when "other lines"
      h = severities
      return "#{h.message_row.strip}|#{h.row(0).rstrip}|#{h.row(1).rstrip}|#{h.row(2).rstrip}|#{h.row(3).rstrip}|#{h.row(4).rstrip}"
    when "other lines underline"
      h = severities
      shown = []
      r = 1
      while r <= 4
        shown << "#{h.row(r)[0, 1]}#{group_name(h, r, 6)}/#{group_name(h, r, 10)}/#{group_name(h, r, 11)}"
        r += 1
      end
      return shown.join("|")
    when "diagnostics after an edit"
      h = published
      h.type("O<Esc>")
      h.redraw
      above = "#{h.message_row.strip}|#{h.row(0).rstrip}|#{h.row(1).rstrip}"
      h.type("j")
      h.redraw
      return "#{above}|#{h.message_row.strip}|#{h.row(1).rstrip}"
    when "diagnostics in another buffer"
      h = published
      h.type(":e b.txt<CR>")
      h.wait
      h.redraw
      return "#{h.message_row.strip}|#{h.status_row.strip}"
    when "diagnostics after a crash and a start"
      h = published
      h.messages.push(Carat::Domain::ServiceMessage.new(handle: 1, kind: "exit", text: ""))
      h.wait
      h.redraw
      before = h.row(0)[0, 7]
      h.type(":LspStart<CR>")
      h.wait
      h.redraw
      return "#{before}|#{h.row(0)[0, 7]}|#{h.status_row.strip}"
    when "start a text buffer"
      h = untrusted("b.txt")
      h.type(":LspStart<CR>")
    when "start arguments"
      h = untrusted("a.rb")
      h.type(":LspStart x<CR>")
    when "a text buffer"
      h = editor("b.txt", true)
      h.type(":LspRestart<CR>")
    when "a missing command"
      h = editor("a.rb", false)
      h.type(":LspRestart<CR>")
    when "arguments"
      h = editor("a.rb", true)
      h.type(":LspRestart x<CR>")
    else
      return "unknown case"
    end
    h.redraw
    "#{h.message}|#{h.status_row.strip}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_lsp")

    t.table([
      ["the bar shows the starting server as its name and a dim ellipsis", "starting", "\"a.rb\" 1L, 6B|NORMAL    a.rb                   ruby-lsp …       1:1"],
      ["the bar shows the ready server as its name alone", "ready", "\"a.rb\" 1L, 6B|NORMAL    a.rb                     ruby-lsp       1:1"],
      ["the bar names the restart after a crash", "crashed", "\"a.rb\" 1L, 6B|NORMAL    a.rb                                    1:1"],
      [":LspRestart starts the server again", "restart after a crash", "2 |ruby-lsp starting"],
      [":LspRestart stops a running server first", "restart a running server", "initialize,initialized,textDocument/didOpen,shutdown,exit,initialize|ruby-lsp starting"],
      [":LspRestart stops only the old server", "restart stops only the old server", "1|2"],
      [":LspRestart on a buffer without a server", "a text buffer", "No language server for this buffer|NORMAL    b.txt                                   1:1"],
      [":LspRestart with a command that cannot start", "a missing command", "Cannot start ruby-lsp|NORMAL    a.rb                         ruby       1:1"],
      [":LspRestart refuses arguments", "arguments", "E488: Trailing characters: x|NORMAL    a.rb                   ruby-lsp …       1:1"],
      ["an untrusted directory starts nothing and names :LspStart", "untrusted", "0|NORMAL    a.rb                                    1:1"],
      [":LspStart starts the server in an untrusted directory", "start untrusted", "ruby-lsp |ruby-lsp starting"],
      [":LspStart leaves a running server alone", "start a running server", "ruby-lsp |ruby-lsp starting"],
      [":LspStart starts the server again after a crash", "start after a crash", "2 |ruby-lsp starting"],
      [":LspStart on a buffer without a server", "start a text buffer", "No language server for this buffer|NORMAL    b.txt                                   1:1"],
      # Scenario: The cursor line's message follows its code
      # Scenario: No room for the message
      # Scenario: Another line shows no message
      # Scenario: The group is a UI group (DiagnosticUnderline)
      ["a published error is drawn as a sign, the cursor line's message, and a count", "diagnostics", "|X  1  x = 1  expected end found EOF[31m|NORMAL    a.rb   X 1  ? 1          ruby-lsp       1:1"],
      ["the cursor line's message is dim, after the code, the code in its own group", "message group", "DiagnosticError|Normal|Normal|MsgDim|MsgDim"],
      ["the message is cut with an ellipsis at cols - 2", "message cut", "X  1  x = 1  expected…|MsgDim"],
      ["the message is left out when the code leaves no room for it", "message without room", "X  1  x = 1"],
      ["another line's diagnostic shows no message, the message row stays empty", "other lines", "|   1  x = 1|X  2  y = 2|!  3  z = 3|i  4  w = 4|?  5  v = 5"],
      ["another line's error and warning are underlined from their column, information and hint are not", "other lines underline", "XNormal/DiagnosticUnderline/Normal|!DiagnosticUnderline/DiagnosticUnderline/Normal|iNormal/Normal/Normal|?Normal/Normal/Normal"],
      ["the sign and the message move with an inserted line", "diagnostics after an edit", "|   1|X  2  x = 1||X  2  x = 1  expected end found EOF[31m"],
      ["another buffer shows its own counts, none", "diagnostics in another buffer", "\"b.txt\" 1L, 5B|NORMAL    b.txt                                   1:1"],
      ["a start after a crash clears the drawn diagnostics", "diagnostics after a crash and a start", "X  1  x|   1  x|NORMAL    a.rb                 ruby-lsp ...       1:1"],
      [":LspStart refuses arguments", "start arguments", "E488: Trailing characters: x|NORMAL    a.rb                                    1:1"]
    ]) { |name| run(name) }

    t.finish
  end
end

EditorLspTest.main if __FILE__ == $0
