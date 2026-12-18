require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# FloatPainter on its own, without the frame presenter: the boxes it keys,
# the rows it paints for a float and a notification, plain and not, and
# the rows it leaves when only some were painted again, and the rows of a
# float opened with wrap: a line longer than the text room on further rows,
# each with a faint ↪ in the mark column (the two cells every line of such a
# float starts with), after the hang, broken after the last space or one of
# `, ( .` within its last 16 cells, else at the last text cell, a wide
# character never split, the rows that fit shown. The whole frames
# with floats and notifications are test/editor_floats.rb and
# test/editor_messages.rb.
# Scenario: A wrap float paints a long line on further rows with a faint mark.
# Scenario: A wrap float breaks after a space within the last 16 cells.
# Scenario: A float row past the last text cell ends in a dim ellipsis.
# Scenario: A line exactly as wide as the float has no mark.
# Scenario: The mark under NO_COLOR and under ascii.
# Scenario: A wrap float hangs a continuation by the line's indent.
# Scenario: A wrap float breaks after a space and never splits a wide character.
# Scenario: A wrap float shows the rows that fit.
# Scenario: The mark of a wrap float under ascii and NO_COLOR.
# Scenario: A float without wrap keeps its paint.
# Scenario: The plugin API is 2.27.
module AdaptersFloatPainterTest
  D = Carat::Domain
  H = D::Highlight
  ROWS = 8
  COLS = 30

  # A float painter, the floats it paints, and a frame to paint on.
  class Setup
    attr_reader :painter #: Carat::Adapters::FloatPainter
    attr_reader :floats #: Carat::Domain::FloatLayer
    attr_reader :frame #: Carat::Domain::Frame

    #: (painter: Carat::Adapters::FloatPainter, floats: Carat::Domain::FloatLayer, frame: Carat::Domain::Frame) -> void
    def initialize(painter:, floats:, frame:)
      @painter = painter
      @floats = floats
      @frame = frame
    end
  end

  # A painter with a bordered float titled T over two lines when float,
  # and a notification when notice, plain when asked, under the default
  # options with the icons of the icon set given.
  #: (bool, bool, bool, String) -> AdaptersFloatPainterTest::Setup
  def self.setup(float, notice, plain, icons)
    notices = D::Notices.new(message_history: D::MessageHistory.new)
    notices.add("saved", D::MessageHistory::WARNING, 0.0) if notice
    painter = Carat::Adapters::FloatPainter.new(cache: D::LineCache.new, notices: notices)
    painter.plain = plain
    options = D::Options.new
    options.icons = icons.to_s
    painter.configure(options)
    floats = D::FloatLayer.new
    if float
      spec = D::FloatSpec.new(anchor: "editor", row: 3, col: 1, height: 2, width: 8, border: true, title: "T", z: 50)
      window = D::Window.new(buffer: D::Buffer.new(lines: ["one", "two"], path: nil, line_ending: "\n"))
      box = D::FloatWindow.new(window: window, spec: spec)
      box.place(0, 0, ROWS, COLS, true)
      floats.add(box, false)
    end
    Setup.new(painter: painter, floats: floats, frame: D::Frame.new(rows: ROWS, cols: COLS))
  end

  # The rows a setup paints in full, joined by "/".
  #: (AdaptersFloatPainterTest::Setup) -> String
  def self.painted(s)
    s.painter.build_key(s.floats, ROWS, COLS, 0)
    s.painter.paint(s.frame, s.floats, Array.new(ROWS, 1), 8, ROWS, COLS, true)
    s.frame.text_rows.join("/")
  end

  # The rows a case paints.
  #: (untyped) -> String # a table value is mixed
  def self.case_rows(name)
    case name.to_s
    when "float" then painted(setup(true, false, false, "unicode"))
    when "notice" then painted(setup(false, true, false, "unicode"))
    when "plain" then painted(setup(false, true, true, "unicode"))
    when "ascii" then painted(setup(true, false, false, "ascii"))
    when "both" then painted(setup(true, true, false, "unicode"))
    when "counted" then painted(counted)
    else "unknown case #{name}"
    end
  end

  # A setup whose float is 14 columns wide and titled "Files 2069".
  #: () -> AdaptersFloatPainterTest::Setup
  def self.counted
    s = setup(true, false, false, "unicode")
    float = s.floats.at(0)
    float.spec = D::FloatSpec.new(anchor: "editor", row: 3, col: 1, height: 2, width: 14, border: true, title: "Files 2069", z: 50)
    float.place(0, 0, ROWS, COLS, true)
    s
  end

  # The groups of the counted float's title cells: the corner's blank, the
  # name's first cell, the blank before the count, the count's first and
  # last cells, and the blank after it.
  #: () -> Array[Integer]
  def self.count_groups
    s = counted
    painted(s)
    [s.frame.hl_at(3, 2), s.frame.hl_at(3, 3), s.frame.hl_at(3, 8), s.frame.hl_at(3, 9), s.frame.hl_at(3, 12), s.frame.hl_at(3, 13)]
  end

  # The key of a float and a notification: STRIDE integers a box.
  #: () -> Array[Integer]
  def self.key_of
    s = setup(true, true, false, "unicode")
    s.painter.build_key(s.floats, ROWS, COLS, 0)
    out = []
    s.painter.key.each { |v| out << v }
    out
  end

  # With full off only the rows marked in repainted are painted.
  #: () -> String
  def self.partial_rows
    s = setup(true, false, false, "unicode")
    s.painter.build_key(s.floats, ROWS, COLS, 0)
    repainted = Array.new(ROWS, 0)
    repainted[4] = 1
    s.painter.paint(s.frame, s.floats, repainted, 8, ROWS, COLS, false)
    s.frame.text_rows.join("/")
  end

  # The groups of a case's border corner, title, and text cells, at the
  # cells given as row and column pairs.
  #: (String, Array[Integer]) -> Array[Integer]
  def self.groups(name, cells)
    kind = name.to_s
    float = kind == "float"
    s = setup(float, !float, kind == "plain", "unicode")
    painted(s)
    out = []
    i = 0
    while i + 1 < cells.length
      out << s.frame.hl_at(cells[i].to_i, cells[i + 1].to_i)
      i += 2
    end
    out
  end

  WROWS = 10
  # The lines of a wrap float, each after the two cells of the mark column:
  # a short one, one of indent 2 and 14 `a`, one with a space to break at,
  # and a last one.
  WRAP_LINES = ["  # short", "    aaaaaaaaaaaaaa", "  aaaa bbbbbbbbbb", "  z"].freeze
  HANG_LINES = ["  " + " " * 8 + "a" * 10, "  z"].freeze
  WIDE_LINES = ["  " + "a" * 9 + "中x"].freeze
  FAR_LINES = ["  xx " + "y" * 24].freeze
  NEAR_LINES = ["  " + "x" * 10 + " " + "y" * 20].freeze

  # A painter over a float of width text cells and height rows that wraps,
  # holding the lines, under the icons given, plain when asked, painted in
  # full on a frame of WROWS rows.
  #: (Array[String], Integer, Integer, String, bool) -> AdaptersFloatPainterTest::Setup
  def self.wrapped(lines, width, height, icons, plain)
    shown(lines, width, height, icons, plain, true)
  end

  # The same float with wrap as given.
  #: (Array[String], Integer, Integer, String, bool, bool) -> AdaptersFloatPainterTest::Setup
  def self.shown(lines, width, height, icons, plain, wrap)
    notices = D::Notices.new(message_history: D::MessageHistory.new)
    painter = Carat::Adapters::FloatPainter.new(cache: D::LineCache.new, notices: notices)
    painter.plain = plain
    options = D::Options.new
    options.icons = icons.to_s
    painter.configure(options)
    floats = D::FloatLayer.new
    spec = D::FloatSpec.new(anchor: "editor", row: 1, col: 1, height: height, width: width, border: true, title: "", z: 50)
    window = D::Window.new(buffer: D::Buffer.new(lines: lines.dup, path: nil, line_ending: "\n"))
    box = D::FloatWindow.new(window: window, spec: spec)
    box.wrap = wrap
    box.place(0, 0, WROWS, COLS, true)
    floats.add(box, false)
    s = Setup.new(painter: painter, floats: floats, frame: D::Frame.new(rows: WROWS, cols: COLS))
    s.painter.build_key(s.floats, WROWS, COLS, 0)
    s.painter.paint(s.frame, s.floats, Array.new(WROWS, 1), 8, WROWS, COLS, true)
    s
  end

  # The text rows of a wrapped float, from the first row of its window,
  # joined by "/".
  #: (Array[String], Integer, Integer, String, bool) -> String
  def self.wrapped_rows(lines, width, height, icons, plain)
    shown_rows(lines, width, height, icons, plain, true)
  end

  # The rows of the text areas given, each between the padding and the
  # border, in the unicode border or the ASCII one, joined by "/".
  #: (Array[String], bool) -> String
  def self.boxes(inner, ascii)
    out = []
    i = 0
    while i < inner.length
      out << (ascii ? " | " + inner[i].to_s + " |" : " │ " + inner[i].to_s + " │")
      i += 1
    end
    out.join("/")
  end

  # The text rows of a float with wrap as given, as wrapped_rows gives them.
  #: (Array[String], Integer, Integer, String, bool, bool) -> String
  def self.shown_rows(lines, width, height, icons, plain, wrap)
    rows = shown(lines, width, height, icons, plain, wrap).frame.text_rows
    out = []
    i = 0
    while i < height
      out << rows[2 + i].to_s
      i += 1
    end
    out.join("/")
  end

  # The group of the cell at the row and column of a wrap float's paint.
  #: (bool, Integer, Integer) -> Integer
  def self.wrap_group(plain, row, col)
    wrapped(WRAP_LINES, 12, 6, "unicode", plain).frame.hl_at(row, col)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_float_painter")

    # Rows are [label, case, the rows painted joined by "/"].
    t.table([
      ["a bordered float with its title, its padding, and its text", "float", "/// ╭ T ───────╮/ │ one      │/ │ two      │/ ╰──────────╯/"],
      ["a notification at the top right with its level glyph as the title", "notice", "                    ╭ ▲ ────╮/                    │ saved │/                    ╰───────╯/////"],
      ["a plain notification in ASCII", "plain", "                    + ! ----+/                    | saved |/                    +-------+/////"],
      ["a float under option.icons ascii in ASCII", "ascii", "/// + T -------+/ | one      |/ | two      |/ +----------+/"],
      ["a float title from the left corner with its count", "counted", "/// ╭ Files 2069 ────╮/ │ one            │/ │ two            │/ ╰────────────────╯/"],
      ["a float and a notification together", "both", "                    ╭ ▲ ────╮/                    │ saved │/                    ╰───────╯/ ╭ T ───────╮/ │ one      │/ │ two      │/ ╰──────────╯/"]
    ]) { |name| case_rows(name) }

    t.assert_equal([3, 7, 1, 13, 0, 0, 0, 0, 0, -1, 0, 0, 3, 20, 29, 1, 1, 0, 0, 0, -1, 0], key_of, "the key: the float's box, then the notification's")
    t.assert_equal("//// │ one      │///", partial_rows, "with full off only a row painted again is painted")
    t.assert_equal([H::FLOAT_BORDER, H::FLOAT_TITLE, H::NORMAL_FLOAT], groups("float", [3, 1, 3, 3, 4, 3]), "a float's corner in FloatBorder, its title in FloatTitle, its text in NormalFloat")
    t.assert_equal([H::FLOAT_TITLE, H::FLOAT_TITLE, H::FLOAT_TITLE, H::MESSAGE_DIM + H::FLOAT_LAYER, H::MESSAGE_DIM + H::FLOAT_LAYER, H::FLOAT_TITLE], count_groups, "a float title's count is dim: the name and its blanks in FloatTitle, the count in MsgDim")
    t.assert_equal([H::FLOAT_BORDER, H::DIAGNOSTIC_WARN + H::FLOAT_LAYER, H::NORMAL_FLOAT], groups("notice", [0, 20, 0, 22, 1, 22]), "a notification's corner in FloatBorder, its glyph in DiagnosticWarn on FLOAT, its text in NormalFloat")
    t.assert_equal([H::NORMAL, H::NORMAL, H::NORMAL], groups("plain", [0, 20, 0, 25, 1, 22]), "a plain notification all in Normal")
    t.assert_equal([false, true, true], [setup(false, false, false, "unicode").painter.boxes?(D::FloatLayer.new), setup(false, true, false, "unicode").painter.boxes?(D::FloatLayer.new), setup(true, false, false, "unicode").painter.boxes?(setup(true, false, false, "unicode").floats)], "boxes? with no float and no notification, with a notification, with a float")

    # Scenario: A wrap float paints a long line on further rows with a faint
    # mark: the line of 16 cells after its mark column on a room of 10 takes
    # a second row that starts with the mark and a space, then the hang.
    wrap = ["  # short   ", "    aaaaaaaa", "↪   aaaaaa  ", "  aaaa      ", "↪ bbbbbbbbbb", "  z         "]
    t.assert_equal(boxes(wrap, false), wrapped_rows(WRAP_LINES, 12, 6, "unicode", false), "A wrap float paints a long line on further rows with a faint mark, and breaks after a space within the last 16 cells")
    hang = ["          aa", "↪      aaaaa", "↪      aaa  ", "  z         "]
    t.assert_equal(boxes(hang, false), wrapped_rows(HANG_LINES, 12, 4, "unicode", false), "A wrap float hangs a continuation by the line's indent, at most half the room: 8 spaces hang 5")
    t.assert_equal(boxes(["  aaaaaaaaa ", "↪ 中x       "], false), wrapped_rows(WIDE_LINES, 12, 2, "unicode", false), "A wrap float never splits a wide character: it starts the next row")
    t.assert_equal(boxes(["  xx yyyyyyyyyyyyyyyyyyy", "↪ yyyyy                 "], false), wrapped_rows(FAR_LINES, 24, 2, "unicode", false), "A wrap float breaks at the last text cell when no break is in the last 16 cells")
    t.assert_equal(boxes(["  xxxxxxxxxx            ", "↪ yyyyyyyyyyyyyyyyyyyy  "], false), wrapped_rows(NEAR_LINES, 24, 2, "unicode", false), "A wrap float breaks after the last space within the last 16 cells")
    t.assert_equal(boxes(["  # short   ", "    aaaaaaaa", "↪   aaaaaa  ", "  aaaa      "], false), wrapped_rows(WRAP_LINES, 12, 4, "unicode", false), "A wrap float shows the rows that fit")
    ascii = ["  # short   ", "    aaaaaaaa", ">   aaaaaa  ", "  aaaa      ", "> bbbbbbbbbb", "  z         "]
    t.assert_equal(boxes(ascii, true), wrapped_rows(WRAP_LINES, 12, 6, "ascii", false), "The mark of a wrap float under option.icons ascii is >")
    t.assert_equal([H::MESSAGE_DIM + H::FLOAT_LAYER, H::NORMAL_FLOAT], [wrap_group(false, 4, 3), wrap_group(true, 4, 3)], "The mark is faint on the float layer, in the float's own group under NO_COLOR")
    t.assert_equal(boxes(["  abcdefghi…", "  z         "], false), shown_rows(["  abcdefghijklmn", "  z"], 12, 2, "unicode", false, false), "A float without wrap cuts a row that runs past its room with a dim ellipsis on the last text cell")
    t.assert_equal(boxes(["  abcdefghij", "  z         "], false), shown_rows(["  abcdefghij", "  z"], 12, 2, "unicode", false, false), "A line exactly as wide as the float has no mark")
    t.assert_equal(boxes(["  abcdefghi…"], true), shown_rows(["  abcdefghijklmn"], 12, 1, "unicode", true, false), "The mark of a cut row under NO_COLOR is the plain ellipsis")
    t.assert_equal(boxes(["  abcdefg..."], true), shown_rows(["  abcdefghijklmn"], 12, 1, "ascii", false, false), "The mark of a cut row under option.icons ascii is three dots ending on the last text cell")
    options = Carat::PluginApi::FloatOptions.new(anchor: "editor", row: 0, col: 0, height: 1, width: 4, border: true, title: "", z: 50, enter: false, wrap: true)
    t.assert_equal([false, true], [Carat::PluginApi::FloatOptions.at(0, 0, 1, 4).wrap, options.wrap], "A float without wrap keeps its paint: FloatOptions.at has wrap false")
    t.assert_equal("2.27", Carat::PluginApi::VERSION, "The plugin API is 2.27")

    t.finish
  end
end

AdaptersFloatPainterTest.main if __FILE__ == $0
