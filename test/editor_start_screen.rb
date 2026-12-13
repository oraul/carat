require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The start screen at 24 by 80: the window's 22 text rows hold the 16 by
# 40 canvas from row 3 and column 20, its gem the StartGem table in half
# blocks from row 4 and column 31. Every frame, in color and plain, is
# printed into the snapshot.
module EditorStartScreenTest
  D = Carat::Domain
  TOP = 3
  LEFT = 20
  GEM_TOP = 4
  GEM_LEFT = 31

  #: () -> Carat::Doubles::MemoryFiles
  def self.files
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    files.mkdir("src")
    files
  end

  # A harness over the shipped defaults and the project lines given.
  #: (String, Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.editor(text, rows, cols)
    Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.with(text.to_s), rows: rows, cols: cols, plugins: [])
  end

  #: (String) -> Carat::Doubles::EditorHarness
  def self.started(text)
    h = editor(text, 24, 80)
    h.open("")
    h
  end

  # The canvas rows of the screen, from its left column.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.canvas(h)
    out = []
    r = TOP
    while r < TOP + D::StartArt::HEIGHT
      text = h.row(r)
      out << (text.length > LEFT ? text[LEFT, text.length - LEFT] : "")
      r += 1
    end
    out
  end

  # The gem's seven cell rows of the screen, from its left column, a
  # blank cell a space.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.gem_rows(h)
    out = []
    r = GEM_TOP
    while r < GEM_TOP + D::StartGem::CELL_ROWS
      out << (h.row(r) + " " * 80)[GEM_LEFT, D::StartGem::WIDTH].to_s
      r += 1
    end
    out
  end

  # The text of a screen row from a column, a number of cells.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> String
  def self.slice(h, row, col, length)
    (h.row(row) + " " * 80)[col, length].to_s
  end

  # Whether the gem's rows are the test card of the step's stage, the
  # pavilion's, 3, being the last.
  #: (Carat::Doubles::EditorHarness, Integer) -> bool
  def self.on_card?(h, step)
    gem_rows(h) == D::StartGem.card(step > 3 ? 3 : step)
  end

  #: (String, Carat::Doubles::EditorHarness) -> Array[String]
  def self.print_frame(label, h)
    puts "#{label}:"
    canvas(h).each { |line| puts "  |#{line}" }
  end

  # The cells of the canvas that hold anything but a space: [ascii,
  # normal], whether all are ASCII and all are Normal.
  #: (Carat::Doubles::EditorHarness) -> Array[untyped] # the rows read are mixed
  def self.plain_cells(h)
    ascii = true
    normal = true
    r = TOP
    while r < TOP + D::StartArt::HEIGHT
      c = LEFT
      while c < LEFT + D::StartArt::WIDTH
        code = h.frame.code_at(r, c)
        if code != 32
          ascii = false if code >= 128
          normal = false if h.frame.hl_at(r, c) != D::Highlight::NORMAL
        end
        c += 1
      end
      r += 1
    end
    [ascii, normal]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_start_screen")

    # Scenario "Frames on the clock": every frame on the clock, 0.125 s apart.
    h = started("")
    start = h.assembly.start_screen
    print_frame("frame 0", h)
    t.assert_equal([true, 0, 0.0], [start.showing, start.step, h.clock.now], "no argument shows the first frame at once")
    t.assert_equal([D::StartArt::POINT, D::Highlight::TYPE, 1], [h.frame.code_at(7, 39), h.frame.hl_at(7, 39), canvas(h).join.strip.length], "the first frame is the point alone")
    steps = []
    times = []
    off_card = []
    i = 1
    while i < D::StartArt::FRAMES
      h.wait
      print_frame("frame #{i}", h)
      steps << start.step
      times << h.clock.now
      off_card << start.step unless on_card?(h, start.step)
      i += 1
    end
    # Scenario "The gem is drawn in half blocks": the first step is the
    # point alone, and each of the five after it draws the gem rows of the
    # test card of its stage.
    t.assert_equal([], off_card, "each of the five steps after the point draws the gem in half blocks as the test card of its stage")
    t.assert_equal([[1, 2, 3, 4, 5], [0.125, 0.25, 0.375, 0.5, 0.625]], [steps, times], "each frame comes 0.125 s after the one before, the last at 0.625 s")
    t.assert_equal(["c a r a t", "v" + Carat::VERSION], [h.row(13).strip, h.row(14).strip], "the wordmark and the version under it")
    # Scenario "The hints centre on the gem": the key columns sit at the
    # widest key plus 2, a key and its words at columns 24 and 28, then a
    # key and its words at 42 and 47, the block centred by floor.
    t.assert_equal([["i", "insert text", "␣p", "commands"], [":e", "open a file", "␣e", "explorer"], [":q", "quit", "␣bb", "buffers"]],
      [[slice(h, 16, 24, 1), slice(h, 16, 28, 11).strip, slice(h, 16, 42, 2), slice(h, 16, 47, 8).strip], [slice(h, 17, 24, 2), slice(h, 17, 28, 11).strip, slice(h, 17, 42, 2), slice(h, 17, 47, 8).strip], [slice(h, 18, 24, 2), slice(h, 18, 28, 4).strip, slice(h, 18, 42, 3), slice(h, 18, 47, 8).strip]],
      "the key hints under it in two columns")
    last = h.screen
    h.wait
    h.wait
    t.assert_equal([5, true, last, 1.125], [start.step, start.showing, h.screen, h.clock.now], "the last frame stays, the loop back at its idle wait")

    # The theme's groups.
    # Scenario: Colors. The sparkle is in the accent, in StartSparkle, the
    # wordmark in Title.
    t.assert_equal([D::Highlight::TITLE, D::Highlight::START_SPARKLE, D::Highlight::OPERATOR, D::Highlight::FUNCTION, D::Highlight::KEYWORD, D::Highlight::SPECIAL, D::Highlight::COMMENT, D::Highlight::SPECIAL, D::Highlight::COMMENT, D::Highlight::MESSAGE_DIM],
      [h.frame.hl_at(13, 35), h.frame.hl_at(3, 44), h.frame.hl_at(4, 36), h.frame.hl_at(5, 33), h.frame.hl_at(5, 45), h.frame.hl_at(16, 24), h.frame.hl_at(16, 28), h.frame.hl_at(16, 42), h.frame.hl_at(16, 47), h.frame.hl_at(14, 37)],
      "wordmark, sparkle, table, crown, hint keys and words of both columns, and the version in their groups")
    t.assert_equal([D::StartArt::SPARKLE, 0x2588, 0x2584], [h.frame.code_at(3, 44), h.frame.code_at(4, 36), h.frame.code_at(4, 34)], "the sparkle, a cell of the table, and a facet's lower half block")
    # Scenario "A cell where the crown meets the pavilion has two colors":
    # the upper half block with the crown's tone as its foreground and the
    # pavilion's as its background.
    t.assert_equal([[0x2580, D::Highlight::START_GEM_LEFT], [0x2580, D::Highlight::START_GEM_LEFT], [0x2580, D::Highlight::START_GEM_RIGHT], [0x2580, D::Highlight::START_GEM_RIGHT], [0x2588, D::Highlight::OPERATOR]],
      [[h.frame.code_at(6, 31), h.frame.hl_at(6, 31)], [h.frame.code_at(6, 34), h.frame.hl_at(6, 34)], [h.frame.code_at(6, 44), h.frame.hl_at(6, 44)], [h.frame.code_at(6, 47), h.frame.hl_at(6, 47)], [h.frame.code_at(6, 38), h.frame.hl_at(6, 38)]],
      "the cells where the crown meets the pavilion are upper half blocks in two colors")
    art = D::StartArt.from_depth(false, false, "0.1.0")
    wide = []
    art.codes.each { |code| wide << code if code != 0 && D::DisplayWidth.of(code) != 1 }
    t.assert_equal([], wide, "every glyph takes one cell")
    plain = D::StartArt.from_depth(true, false, "0.1.0")
    t.assert_equal([D::StartArt::FRAMES * D::StartArt::HEIGHT * D::StartArt::WIDTH, 9], [plain.codes.length, plain.mark_codes.length], "six frames of the canvas and the wordmark, computed once")

    # Scenario "The triangles stay at 16 colors": a terminal of 16 colors
    # keeps the gem of triangles and facet blocks, and no half block.
    sixteen = editor("", 24, 80)
    sixteen.terminal.colors = 16
    sixteen.open("")
    5.times { sixteen.wait }
    t.assert_equal([0x25E2, D::Highlight::FUNCTION, 0x2588, D::Highlight::OPERATOR, false], [sixteen.frame.code_at(4, 35), sixteen.frame.hl_at(4, 35), sixteen.frame.code_at(4, 36), sixteen.frame.hl_at(4, 36), gem_rows(sixteen).join.include?("▀")], "16 colors keep the triangles and draw no half block")
    t.assert_equal([D::StartArt::SPARKLE, D::Highlight::START_SPARKLE], [sixteen.frame.code_at(3, 44), sixteen.frame.hl_at(3, 44)], "16 colors keep the sparkle, in StartSparkle")

    # Scenario "The hints centre on the gem at every size": at 120 columns
    # the keys stand at 44 and 62, the words at 48 and 67, the block 44-74
    # centred on col 59; at 160 columns the keys at 64 and 82; at 80
    # columns at 24 and 42.
    [[24, 120, 36, 22], [24, 80, 24, 16], [24, 160, 48, 28]].each do |size|
      rows = size[2].to_i
      cols = size[1].to_i
      hint = size[3].to_i
      big = editor("", rows, cols)
      big.open("")
      5.times { big.wait }
      key = (cols - 31) / 2
      t.assert_equal([["i", "insert text", "␣p", "commands"], [":q", "quit", "␣bb", "buffers"]],
        [[slice(big, hint, key, 1), slice(big, hint, key + 4, 11).strip, slice(big, hint, key + 18, 2), slice(big, hint, key + 23, 8).strip], [slice(big, hint + 2, key, 2), slice(big, hint + 2, key + 4, 4).strip, slice(big, hint + 2, key + 18, 3), slice(big, hint + 2, key + 23, 8).strip]],
        "#{cols} columns: the hint columns sit at #{key}, #{key + 4}, #{key + 18}, and #{key + 23}")
    end
    screen120 = editor("", 36, 120)
    screen120.open("")
    5.times { screen120.wait }
    t.assert_equal([44, 62], [(screen120.row(22) + " " * 120).index("i"), (screen120.row(22) + " " * 120).index("␣p")], "120 columns: the keys at col 44 and 62")

    # Scenario "No cursor on the start screen": the cursor is hidden while
    # the screen shows, at every frame, and a key brings it back.
    shown = started("")
    t.assert_equal([:hidden, false], [shown.frame.cursor_shape, shown.terminal.last_write.end_with?("\e[?25h\e[?2026l")], "the first frame hides the cursor")
    5.times { shown.wait }
    t.assert_equal([:hidden, false, true], [shown.frame.cursor_shape, shown.terminal.last_write.include?("\e[?25h"), shown.terminal.last_write.end_with?("\e[?2026l")], "the last frame leaves the cursor hidden, the synchronized output closed")
    shown.type("i")
    t.assert_equal([:bar, true], [shown.frame.cursor_shape, shown.terminal.last_write.end_with?("\e[?25h\e[?2026l")], "a key ends the screen and shows the cursor again")

    # The status line and the message row stay as they are.
    off = editor("option.startscreen false\n", 24, 80)
    off.open("")
    t.assert_equal([off.row(22), off.row(23)], [h.row(22), h.row(23)], "the status line and the message row are the editor's")

    # Any key ends the screen and is handled.
    h = started("")
    h.wait
    h.type("i")
    off = editor("option.startscreen false\n", 24, 80)
    off.open("")
    off.type("i")
    t.assert_equal([false, :insert, off.screen], [h.assembly.start_screen.showing, h.mode, h.screen], "a key during the animation ends it, enters insert mode, and the window shows the buffer")
    clock = h.clock.now
    h.wait
    t.assert_equal(0.25, h.clock.now - clock, "with the screen gone the loop waits its idle time")
    h = started("")
    6.times { h.wait }
    h.type(":")
    t.assert_equal([false, " :"], [h.assembly.start_screen.showing, h.row(23)], "a key after the animation ends it and reaches the command line")
    h.type("<Esc>")
    t.assert_equal(["   1", ""], [h.row(0), h.row(1)], "the window is drawn in full after the screen")

    # The options.
    off = editor("option.startscreen false\n", 24, 80)
    off.open("")
    t.assert_equal([false, "   1", "", ""], [off.assembly.start_screen.showing, off.row(0), off.row(1), off.message], "startscreen false starts on the empty buffer")
    h = started("option.reducedmotion true\n")
    reduced = h.screen
    h = started("")
    5.times { h.wait }
    t.assert_equal(h.screen, reduced, "reducedmotion shows the last frame at once")
    h = started("option.reducedmotion true\n")
    clock = h.clock.now
    h.wait
    t.assert_equal([5, 0.25], [h.assembly.start_screen.step, h.clock.now - clock], "with reducedmotion the clock brings no other frame")

    # NO_COLOR.
    h = editor("", 24, 80)
    h.terminal.no_color = true
    h.open("")
    print_frame("plain frame 0", h)
    i = 1
    while i < D::StartArt::FRAMES
      h.wait
      print_frame("plain frame #{i}", h)
      i += 1
    end
    t.assert_equal([true, true], plain_cells(h), "NO_COLOR draws ASCII glyphs in the Normal group")
    t.assert_equal(["c a r a t", "v" + Carat::VERSION, "i   insert text   SPC p   commands"], [h.row(13).strip, h.row(14).strip, h.row(16).strip], "the plain wordmark, version, and hints in two columns")

    # Scenario "Small terminal": a small window shows the wordmark alone,
    # cut at the edge.
    h = editor("", 10, 40)
    h.open("")
    t.assert_equal(["", "", "", "               c a r a t", "", "", "", ""], h.screen[0, 8], "a 10 by 40 terminal shows only the wordmark on the window's middle row")
    h.wait
    t.assert_equal("               c a r a t", h.row(3), "every frame shows it")
    h.resize(24, 80)
    4.times { h.wait }
    t.assert_equal(["c a r a t", D::StartArt::SPARKLE], [h.row(13).strip, h.frame.code_at(3, 44)], "a larger terminal shows the picture again")
    h = editor("", 24, 6)
    h.open("")
    t.assert_equal("c a r", h.row(10), "a narrow window cuts the wordmark")

    # The argument.
    h = editor("", 24, 80)
    h.open("src")
    t.assert_equal([true, "", ""], [h.assembly.start_screen.showing, h.buffer.path_text, h.message], "a directory shows the start screen over an empty buffer")
    h = editor("option.startscreen false\n", 24, 80)
    h.open("src")
    t.assert_equal([false, true], [h.assembly.start_screen.showing, h.message.include?("is a directory")], "with startscreen off a directory is refused as before")
    h = editor("", 24, 80)
    h.open("a.txt")
    t.assert_equal([false, "   1  one"], [h.assembly.start_screen.showing, h.row(0)], "a file shows no start screen")

    # advance says whether it moved, so the input controller's tick needs
    # no animating? or due? test of its own.
    screen = D::StartScreen.new
    t.assert_equal(false, screen.advance(10.0), "advance: a screen that does not show does not move")
    screen.start(0.0, true, D::StartArt.none)
    t.assert_equal([false, 0], [screen.advance(0.0), screen.step], "advance: a frame not yet due moves nothing")
    t.assert_equal([true, 1], [screen.advance(0.125), screen.step], "advance: a frame whose time has come moves one step")
    t.assert_equal([true, 4], [screen.advance(0.5), screen.step], "advance: several late frames move at once")
    t.assert_equal([true, D::StartArt::LAST], [screen.advance(10.0), screen.step], "advance: the last frame is reached")
    t.assert_equal([false, D::StartArt::LAST], [screen.advance(20.0), screen.step], "advance: the last frame stays")

    t.finish
  end
end

EditorStartScreenTest.main if __FILE__ == $0
