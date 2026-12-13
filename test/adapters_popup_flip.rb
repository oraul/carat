require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A hover opens below the cursor row when its box, borders included, fits
# in the code rows under it, rows 1 to rows - 3, and above the cursor row
# when it does not and there is more room above: it flips when its height
# is more than (rows - 3) - cursor row, so its bottom border is never on
# the status bar or the command line. Checked on the placed float at 80 by
# 24, 120 by 36, and 160 by 48 with the cursor at rows where the box just
# fits and just does not, rows 0-based.
module AdaptersPopupFlipTest
  J = Carat::Json
  D = Carat::Domain
  TEXT = 8

  # The editor over a 60-line file at the size, the cursor moved down so
  # that it stands on the screen row, a hover of TEXT rows answered.
  #: (Integer, Integer, Integer) -> Carat::Adapters::EditorAssembly
  def self.hover(rows, cols, screen_row)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/project")
    lines = +""
    n = 1
    while n <= 60
      lines << "line #{n}\n"
      n += 1
    end
    files.put("a.rb", lines)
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
    window = assembly.state.tab.layout_window
    down = screen_row - window.row
    i = 0
    while i < down
      terminal.push(Carat::Adapters::KeyDecoder.encode(106))
      pump(assembly, rows, cols)
      i += 1
    end
    terminal.push(Carat::Adapters::KeyDecoder.encode(75))
    pump(assembly, rows, cols)
    pump(assembly, rows, cols)
    asked = last_hover(processes)
    items = []
    k = 1
    while k <= TEXT
      items << "- item #{k}"
      k += 1
    end
    contents = { "kind" => "markdown", "value" => items.join("\n") }
    messages.body(1, J.generate({ "jsonrpc" => "2.0", "id" => J.field(asked, "id"), "result" => { "contents" => contents } }))
    pump(assembly, rows, cols)
    assembly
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

  # The first and the last screen row of the hover's box, "none" with no
  # float.
  #: (Carat::Adapters::EditorAssembly) -> String
  def self.span(assembly)
    floats = assembly.state.tab.floats
    return "none" if floats.count == 0
    float = floats.at(floats.count - 1)
    "#{float.box_top}-#{float.box_bottom - 1}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_popup_flip")

    # Scenario "A hover flips above rather than cover the status bar".
    # The box is TEXT + 2 = 10 rows: it fits below the cursor row r when
    # 10 <= (rows - 3) - r, and flips above, its bottom border on row
    # r - 1, when it does not.
    # 24 by 80: free rows below row 11 are 10, below row 12 are 9.
    t.assert_equal("12-21", span(hover(24, 80, 11)), "at 80 by 24 a box that just fits stays below the cursor row 11")
    t.assert_equal("2-11", span(hover(24, 80, 12)), "at 80 by 24 a box one row short flips above the cursor row 12")
    t.assert_equal("6-15", span(hover(24, 80, 16)), "at 80 by 24 the hover at row 16 stands on rows 6 to 15")
    # 36 by 120: free rows below row 23 are 10, below row 24 are 9.
    t.assert_equal("24-33", span(hover(36, 120, 23)), "at 120 by 36 a box that just fits stays below the cursor row 23")
    t.assert_equal("14-23", span(hover(36, 120, 24)), "at 120 by 36 a box one row short flips above the cursor row 24")
    # 48 by 160: free rows below row 35 are 10, below row 36 are 9.
    t.assert_equal("36-45", span(hover(48, 160, 35)), "at 160 by 48 a box that just fits stays below the cursor row 35")
    t.assert_equal("26-35", span(hover(48, 160, 36)), "at 160 by 48 a box one row short flips above the cursor row 36")

    # Never on the status bar or the command line.
    sizes = [[24, 80], [36, 120], [48, 160]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      r = 12
      while r <= rows - 4
        assembly = hover(rows, cols, r)
        floats = assembly.state.tab.floats
        float = floats.at(floats.count - 1)
        t.assert_equal(true, float.box_bottom <= rows - 2 && float.box_top >= 1, "the hover from row #{r} keeps off the status bar and the tab bar at #{cols}")
        r += 5
      end
    end

    t.finish
  end
end

AdaptersPopupFlipTest.main if __FILE__ == $0
