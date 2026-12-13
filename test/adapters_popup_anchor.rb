require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The anchor of a cursor popup (docs/design.md section 9): a hover float's
# box stands two cells left of the cursor column, so its first text column
# is the cursor column, and its right border is kept to cols - 2, the box
# moved left when it would reach the last column. Checked on the placed
# float of a hover at 80 by 24, 120 by 36, and 160 by 48, on the cells it
# draws, and on a cursor box placed alone; rows and columns 0-based.
module AdaptersPopupAnchorTest
  J = Carat::Json
  D = Carat::Domain
  SPACE = 32
  ROW = 68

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

  # The editor over a.rb at the size, the cursor moved right by right
  # columns, a hover answered with the markdown at it.
  #: (Integer, Integer, Integer, String) -> Shot
  def self.hover(rows, cols, right, value)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/project")
    files.put("a.rb", "#{"x" * 40}\nsecond\n")
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: rows, cols: cols)
    processes = Carat::Doubles::FakeProcesses.new
    processes.install("ruby-lsp")
    messages = Carat::Doubles::MemoryQueue.new
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\noption.icons ascii\n"))
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: config, processes: processes, messages: messages, completions: Carat::Adapters::ServerCompletions.new, tasks: Carat::Doubles::ManualAsync.new, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [])
    assembly.screen_presenter.enter
    assembly.open("a.rb")
    assembly.render(rows, cols)
    pump(assembly, rows, cols)
    init = { "capabilities" => { "hoverProvider" => true }, "serverInfo" => { "name" => "ruby-lsp" } }
    messages.body(1, J.generate({ "jsonrpc" => "2.0", "id" => 1, "result" => init }))
    pump(assembly, rows, cols)
    i = 0
    while i < right
      terminal.push(Carat::Adapters::KeyDecoder.encode(108))
      pump(assembly, rows, cols)
      i += 1
    end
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

  # The screen column of the cursor of the layout window.
  #: (Carat::Domain::EditorState) -> Integer
  def self.cursor_col(state)
    window = state.tab.layout_window
    window.col + window.gutter_width(state.options) + window.cursor.col - window.left
  end

  # A cursor box of 10 text columns placed alone at the cursor cell
  # (row 5, col 70) of a 24 by 80 screen, with a border or without.
  #: (bool) -> Carat::Domain::FloatWindow
  def self.placed(border)
    spec = D::FloatSpec.new(anchor: "cursor", row: 1, col: -2, height: 2, width: 10, border: border, title: "", z: 50)
    window = D::Window.new(buffer: D::Buffer.new(lines: ["one", "two"], path: nil, line_ending: "\n"))
    box = D::FloatWindow.new(window: window, spec: spec)
    box.place(5, 70, 24, 80, border)
    box
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_popup_anchor")

    # Scenario "A hover's first text column is the cursor column": the
    # box is two cells left of the cursor, at every size.
    sizes = [[24, 80], [36, 120], [48, 160]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      pair = hover(rows, cols, 3, "Says hello.")
      state = pair.assembly.state
      frame = pair.frame
      float = state.tab.floats.at(state.tab.floats.count - 1)
      cursor = cursor_col(state)
      t.assert_equal(cursor, float.window.col, "the first text column of a hover is the cursor column at #{cols}")
      t.assert_equal(cursor - 2, float.box_left, "the box of a hover stands two cells left of the cursor at #{cols}")
      t.assert_equal(true, frame.code_at(float.window.row, cursor) == "S".ord, "the first letter is drawn on the cursor column at #{cols}")
    end

    # Scenario "A hover's right border keeps one cell from the edge": a
    # row of 68 cells from column 20 would end in the last column at 80.
    wide = "a" * ROW
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      pair = hover(rows, cols, 20, wide)
      state = pair.assembly.state
      frame = pair.frame
      float = state.tab.floats.at(state.tab.floats.count - 1)
      want = cols == 80 ? 78 : cursor_col(state) - 2 + ROW + 3
      t.assert_equal(want, float.box_right - 1, "the right border of a hover is at #{want} at #{cols}")
      t.assert_equal(true, float.box_right - 1 <= cols - 2, "no hover reaches the last column at #{cols}")
      t.assert_equal(true, frame.code_at(float.box_top, cols - 1) == SPACE, "the last column holds no border at #{cols}")
      t.assert_equal(false, frame.code_at(float.box_top, float.box_right - 1) == SPACE, "the right border is drawn at #{cols}")
    end

    # Scenario "A cursor popup's first text column is the cursor's": the
    # box with a border placed alone is moved left to cols - 2.
    box = placed(true)
    t.assert_equal([65, 79], [box.box_left, box.box_right], "a cursor box with a border ends before the last column")
    box = placed(false)
    t.assert_equal(80, box.box_right, "a cursor box with no border follows its cell to the edge, as before")

    t.finish
  end
end

AdaptersPopupAnchorTest.main if __FILE__ == $0
