require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A container's logs in a read-only buffer: L on a panel row asks the host
# to follow the container's logs, a job of the port whose lines the host
# puts in a buffer of the plugin in the right slot as they come, the loop
# turning between lines, so keys are handled and frames drawn while the job
# runs. Each line is untrusted text, an escape, U+202E, and a bad byte
# never reaching the buffer or the screen, and the buffer refuses every
# edit. The buffer keeps at most 10000 lines. The host request takes an id
# alone, answers the task's id and the buffer's id, and a request the port
# refuses opens no buffer.
module EditorContainersLogsTest
  ID = "0123456789ab"
  OTHER = "ba9876543210"
  TITLE = "logs 0123456789ab"
  LOCKED = "E21: Cannot make changes, 'modifiable' is off"

  # A test plugin that follows logs from key bindings and records each
  # response it gets.
  class Prober < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?
    # @rbs @responses: Array[String]

    attr_reader :responses #: Array[String]

    #: () -> void
    def initialize
      @host = nil
      @responses = []
    end

    # Returns the manifest.
    # @rbs skip
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "prober", version: "1.0.0", api_version: "2.25",
        actions: { "plugin.prober.follow" => "Follow the logs of a container", "plugin.prober.option" => "Follow the logs of an option" },
        commands: {}, bindings: ["keymap.normal <leader>zf plugin.prober.follow", "keymap.normal <leader>zo plugin.prober.option"],
        events: [], options: [], option_types: {}, filetypes: []
      )
    end

    #: (Carat::PluginApi::Host) -> void
    def activate(host)
      @host = host
    end

    #: (String, Carat::PluginApi::Context) -> void
    def on_action(name, context)
      host = @host
      return if host.nil?
      response = host.follow_container_logs(name == "plugin.prober.follow" ? ID : "--all")
      @responses << (response.ok ? "ok #{response.task} #{response.buffer}" : "failed #{response.message}")
    end
  end

  # An editor over a.txt with the containers plugin and a prober, a double
  # holding two containers whose logs stay open, and the panel open.
  #: (Prober) -> Carat::Doubles::EditorHarness
  def self.editor(prober)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Carat::Plugins::Containers::Plugin.new, prober])
    h.open("a.txt")
    h.containers.add(ID, "web", "nginx:1", "running")
    h.containers.add(OTHER, "db", "postgres:16", "exited")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h
  end

  # The lines of the logs buffer, [] when it is not open.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.logs_lines(h)
    s = h.assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      return b.lines if b.title == TITLE
      i += 1
    end
    [""].drop(1)
  end

  # The id of the logs buffer, 0 when it is not open.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.logs_id(h)
    s = h.assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      return b.id if b.title == TITLE
      i += 1
    end
    0
  end

  # Every screen row, joined.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.drawn(h)
    out = +""
    r = 0
    while r < 24
      out << h.row(r)
      r += 1
    end
    out
  end

  # Whether a screen row shows the text.
  #: (Carat::Doubles::EditorHarness, String) -> bool
  def self.drawn?(h, text)
    r = 0
    while r < 24
      return true if h.row(r).include?(text)
      r += 1
    end
    false
  end

  def self.main
    t = Carat::Testing.new("editor_containers_logs")

    # Scenario "Logs arrive line by line": the key asks the port for the
    # container's logs and opens the buffer at once; each line is in it as
    # it comes, keys are handled and frames drawn between them, and no end
    # line is there while the job runs.
    prober = Prober.new
    h = editor(prober)
    h.type("L")
    h.wait
    t.assert_equal(["list", "logs #{ID}"], h.containers.calls, "L on a row asks the port for that container's logs")
    t.assert_equal([""], logs_lines(h), "the logs buffer is open and empty while the job has written nothing")
    h.containers.push_line(ID, "first")
    h.wait
    t.assert_equal(["first"], logs_lines(h), "the first line is in the buffer when it comes")
    t.assert_equal(true, drawn?(h, "first"), "a frame draws the line")
    h.containers.push_line(ID, "second")
    h.wait
    h.type("G")
    t.assert_equal([["first", "second"], [1, 0]], [logs_lines(h), h.cursor], "the second line follows the first and a key is handled between lines")
    t.assert_equal(true, drawn?(h, "second"), "a frame draws the second line")

    # Scenario "A long job keeps its last lines": 10000 more lines, the
    # oldest 1000 dropped once the buffer holds more than 10000.
    i = 1
    while i <= 10000
      h.containers.push_line(ID, "n#{i}")
      i += 1
    end
    h.wait
    lines = logs_lines(h)
    t.assert_equal([9002, "n999", "n10000"], [lines.length, lines[0], lines[lines.length - 1]], "the buffer holds at most 10000 lines, the oldest dropped, the newest last")

    # Scenario "Each log line is shown as untrusted text": the buffer holds
    # each line with its sequences and controls dropped, U+202E a space, and
    # a bad byte U+FFFD, the screen holds no escape, no U+202E, no bad byte,
    # and an edit of the buffer is refused with the read-only message.
    h = editor(Prober.new)
    h.type("L")
    h.wait
    h.containers.push_line(ID, "plain")
    h.containers.push_line(ID, "red \e[31mtext\e[0m end")
    h.containers.push_line(ID, "rev\u202Eersed")
    h.containers.push_line(ID, "bad\xFFbyte")
    h.containers.push_line(ID, "tab\there")
    h.containers.push_line(ID, "osc \e]0;evil\a ok")
    h.containers.push_line(ID, "bell\a\b\x7F")
    h.wait
    t.assert_equal(["plain", "red text end", "rev ersed", "bad\u{FFFD}byte", "tab here", "osc  ok", "bell"], logs_lines(h), "each line holds no escape sequence, control, U+202E, or bad byte")
    shown = drawn(h)
    t.assert_equal([false, false, false, false], [shown.include?("\e"), shown.include?("\u202E"), shown.include?("\xFF"), shown.include?("evil")], "no escape, U+202E, bad byte, or sequence text is drawn")
    before = logs_lines(h).dup
    refused = []
    ["i", "dd", "A", "o", "x", "p"].each do |keys|
      h.type(keys)
      refused << "#{h.message}|#{h.mode}"
    end
    t.assert_equal([LOCKED + "|normal"] * 6, refused, "an insert, a delete, an append, an open, and a put are refused with the read-only message")
    t.assert_equal(before, logs_lines(h), "the lines are as they were after the refused edits")
    h.containers.push_line(ID, "after")
    h.wait
    t.assert_equal("after", logs_lines(h).last, "the buffer still gains lines after a refused edit")

    # Scenario "A follow answers the task and the buffer": the plugin's
    # request gives a task id and the id of the buffer the lines are in.
    prober = Prober.new
    h = editor(prober)
    h.type(" zf")
    h.wait
    h.containers.push_line(ID, "shared")
    h.wait
    answered = prober.responses[0].to_s.split(" ")
    t.assert_equal(["ok", true, true, true], [answered[0], answered[1].to_s.to_i > 0, answered[2].to_s.to_i == logs_id(h), logs_id(h) > 0], "the response carries a task id and the id of the buffer holding the lines")
    t.assert_equal(["shared"], logs_lines(h), "the buffer holds the line the job wrote")

    # Scenario "A refused follow opens no buffer": an id that is an option
    # and a refusing port each fail at once with a reason.
    prober = Prober.new
    h = editor(prober)
    h.type(" zo")
    t.assert_equal(["failed not a container id"], prober.responses, "an option for an id is refused with the port's reason")
    h.containers.refuse_with("no container tool was found")
    h.type(" zf")
    t.assert_equal(["failed not a container id", "failed no container tool was found"], prober.responses, "a port that refuses fails the request with its reason")
    t.assert_equal([0, ["list"]], [logs_id(h), h.containers.calls], "no buffer is opened and no logs task is submitted")
    h.type("L")
    t.assert_equal("containers: no container tool was found", h.message, "the panel shows the refusal as a message")

    t.finish
  end
end

EditorContainersLogsTest.main if __FILE__ == $0
