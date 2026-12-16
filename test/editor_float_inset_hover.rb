require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A hover's fenced code stands on the prose column (docs/design.md section
# 9, the float inset): no indent, its text flush with the prose and marked
# by its fill, the raw block group, from the column of the prose. Checked
# on the drawn cells of the hover float at 80 by 24, 120 by 36, and 160 by
# 48.
module EditorFloatInsetHoverTest
  J = Carat::Json
  D = Carat::Domain
  SPACE = 32

  # The editor and the frame drawn after a hover answered.
  class Shot
    attr_reader :assembly #: Carat::Adapters::EditorAssembly
    attr_reader :frame #: Carat::Domain::Frame

    #: (assembly: Carat::Adapters::EditorAssembly, frame: Carat::Domain::Frame) -> void
    def initialize(assembly:, frame:)
      @assembly = assembly
      @frame = frame
    end
  end

  # The editor over a.rb at the size, a hover answered with the markdown.
  #: (Integer, Integer, String) -> Shot
  def self.hover(rows, cols, value)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/project")
    files.put("a.rb", "def greet\n  puts 1\nend\n")
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: rows, cols: cols)
    processes = Carat::Doubles::FakeProcesses.new
    processes.install("ruby-lsp")
    messages = Carat::Doubles::MemoryQueue.new
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\noption.icons ascii\n"))
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: config, processes: processes, messages: messages, completions: Carat::Adapters::ServerCompletions.new, tasks: Carat::Doubles::ManualAsync.new, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [])
    assembly.screen_presenter.enter
    assembly.open("a.rb")
    frame = assembly.render(rows, cols)
    pump(assembly, rows, cols)
    init = { "capabilities" => { "hoverProvider" => true }, "serverInfo" => { "name" => "ruby-lsp" } }
    messages.body(1, J.generate({ "jsonrpc" => "2.0", "id" => 1, "result" => init }))
    pump(assembly, rows, cols)
    terminal.push(Carat::Adapters::KeyDecoder.encode(75))
    pump(assembly, rows, cols)
    pump(assembly, rows, cols)
    asked = last_hover(processes)
    contents = { "kind" => "markdown", "value" => value }
    messages.body(1, J.generate({ "jsonrpc" => "2.0", "id" => J.field(asked, "id"), "result" => { "contents" => contents } }))
    frame = pump(assembly, rows, cols)
    Shot.new(assembly: assembly, frame: frame)
  end

  #: (Carat::Adapters::EditorAssembly, Integer, Integer) -> Carat::Domain::Frame
  def self.pump(assembly, rows, cols)
    assembly.controller.pump(assembly.state)
    assembly.render(rows, cols)
  end

  # The last hover request sent.
  #: (Carat::Doubles::FakeProcesses) -> untyped # the rows read are mixed
  def self.last_hover(processes)
    bodies = processes.bodies
    i = bodies.length - 1
    while i >= 0
      value = J.parse(bodies[i].to_s)
      return value if J.field(value, "method") == "textDocument/hover"
      i -= 1
    end
    nil
  end

  # The row of the float's buffer whose text starts with the word, -1
  # when none does.
  #: (Carat::Domain::FloatWindow, String) -> Integer
  def self.row_of(float, word)
    buffer = float.window.buffer
    n = 0
    while n < buffer.line_count
      return n if buffer.line(n).strip.start_with?(word)
      n += 1
    end
    -1
  end

  # The first column from col on that holds something but a space.
  #: (Carat::Domain::Frame, Integer, Integer) -> Integer
  def self.text_col(frame, row, from)
    c = from
    while c < frame.cols
      return c if frame.code_at(row, c) != SPACE
      c += 1
    end
    -1
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_float_inset_hover")

    # Scenario "A hover's code block stands on the prose column": the
    # signature's first character is on the column of the prose, its fill
    # the raw block group from there.
    markup = "Says hello.\n\n```text\nputs 1\n```"
    sizes = [[24, 80], [36, 120], [48, 160]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      pair = hover(rows, cols, markup)
      assembly = pair.assembly
      frame = pair.frame
      float = assembly.state.tab.floats.at(assembly.state.tab.floats.count - 1)
      prose = row_of(float, "Says")
      code = row_of(float, "puts")
      left = float.window.col
      top = float.window.row
      t.assert_equal(left, text_col(frame, top + prose, left), "the prose starts at the text column at #{cols}")
      t.assert_equal(left, text_col(frame, top + code, left), "the code starts at the prose column at #{cols}")
      t.assert_equal("puts 1", float.window.buffer.line(code), "the code row holds no indent at #{cols}")
      fill = D::Highlight.name_of(D::Highlight.base(frame.hl_at(top + code, left)))
      t.assert_equal("@markup.raw.block", fill, "the code is marked by its fill at the prose column at #{cols}")
      plain = D::Highlight.name_of(D::Highlight.base(frame.hl_at(top + prose, left)))
      t.assert_equal(false, plain == "@markup.raw.block", "the prose is not marked as code at #{cols}")
    end

    # A wrapped code row hangs under nothing.
    pair = hover(24, 80, "```text\n" + ("x" * 100) + "\n```")
    float = pair.assembly.state.tab.floats.at(pair.assembly.state.tab.floats.count - 1)
    t.assert_equal(true, float.window.buffer.line(0).start_with?("x"), "a wrapped code row starts flush too")

    t.finish
  end
end

EditorFloatInsetHoverTest.main if __FILE__ == $0
