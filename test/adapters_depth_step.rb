require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The depth step of docs/design.md section 1: under a modal float (the
# finder, grep, the palette, a pick list) one column to the right of its
# box and one row below it draw in the SHADOW group, the step starting one
# cell in from the box's corner, so the float and its step keep one free
# cell on each side. A non-modal float, the notices, NO_COLOR, and 16
# colors draw no step. Checked on the float painter alone and on the
# finder and the palette at 80 by 24, 120 by 36, and 160 by 48, rows and
# columns 0-based.
# Scenario: No step without colors.
# Scenario: The step lies under the finder.
# Scenario: The step lies under the palette.
# Scenario: The palette takes the step's cells back where none is drawn.
# Scenario: The palette takes the step's column back.
module AdaptersDepthStepTest
  D = Carat::Domain
  H = D::Highlight

  # The frame of the float painter alone over a 12 by 40 screen, the
  # float's box rows 3 to 7 and columns 8 to 21, modal or not, plain or
  # not, on 16 colors or not, with a notification when asked.
  #: (bool, bool, bool, bool) -> Carat::Domain::Frame
  def self.painted(modal, plain, basic, notified)
    notices = D::Notices.new(message_history: D::MessageHistory.new)
    notices.add("one", D::MessageHistory::INFO, 0.0) if notified
    painter = Carat::Adapters::FloatPainter.new(cache: D::LineCache.new, notices: notices)
    painter.plain = plain
    painter.basic_colors = basic
    painter.configure(D::Options.new)
    spec = D::FloatSpec.new(anchor: "editor", row: 3, col: 8, height: 3, width: 10, border: true, title: "T", z: 50)
    window = D::Window.new(buffer: D::Buffer.new(lines: ["one", "two", "three"], path: nil, line_ending: "\n"))
    box = D::FloatWindow.new(window: window, spec: spec)
    box.place(0, 0, 12, 40, true)
    box.modal = modal
    floats = D::FloatLayer.new
    floats.add(box, false)
    frame = D::Frame.new(rows: 12, cols: 40)
    painter.build_key(floats, 12, 40, 0)
    painter.paint(frame, floats, Array.new(12, 1), 8, 12, 40, true)
    frame
  end

  # The cells of the step of a frame painted alone: the right column on
  # its rows 4 to 8, the bottom row on its columns 9 to 22, the corner
  # cell beside the box's top right and the one under its bottom left,
  # and a cell of the free column and row beyond the step, as a count of
  # the cells in SHADOW and the glyph in the first.
  #: (Carat::Domain::Frame) -> String
  def self.step_of(frame)
    right = 0
    r = 4
    while r <= 8
      right += 1 if H.base(frame.hl_at(r, 22)) == H::SHADOW
      r += 1
    end
    bottom = 0
    c = 9
    while c <= 22
      bottom += 1 if H.base(frame.hl_at(8, c)) == H::SHADOW
      c += 1
    end
    outside = 0
    outside += 1 if H.base(frame.hl_at(3, 22)) == H::SHADOW
    outside += 1 if H.base(frame.hl_at(8, 8)) == H::SHADOW
    outside += 1 if H.base(frame.hl_at(9, 12)) == H::SHADOW
    outside += 1 if H.base(frame.hl_at(5, 23)) == H::SHADOW
    "right #{right} bottom #{bottom} outside #{outside}"
  end

  # An editor on a file with the keys typed, the finder loaded.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/p")
    files.put("lib/alpha.rb", "needle one\nneedle two\n")
    files.put("docs/guide.md", "guide\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, rows.to_i, cols.to_i, [Carat::Plugins::Finder::Plugin.new])
    h.open("lib/alpha.rb")
    h.type(keys.to_s)
    h
  end

  # The same on a terminal of that many colors, plain (NO_COLOR) or not.
  #: (Integer, Integer, Integer, bool, String) -> Carat::Doubles::EditorHarness
  def self.session_at(rows, cols, colors, plain, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/p")
    files.put("lib/alpha.rb", "needle one\nneedle two\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, rows.to_i, cols.to_i, [Carat::Plugins::Finder::Plugin.new])
    h.terminal.colors = colors
    h.terminal.no_color = plain
    h.open("lib/alpha.rb")
    h.type(keys.to_s)
    h
  end

  # The palette's box: its left column, the column after its last, its
  # top row, and the row after its last.
  #: (Carat::Doubles::EditorHarness) -> Array[Integer]
  def self.palette_box(h)
    box = h.state.tab.floats.at(0)
    [box.box_left, box.box_right, box.box_top, box.box_bottom]
  end

  # The cells of the SHADOW group of the screen: the first row, the last
  # row, the first column, and the last column they take, "none" for no
  # cell.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> String
  def self.shaded(h, rows, cols)
    n = 0
    top = rows
    bottom = -1
    left = cols
    right = -1
    r = 0
    while r < rows
      c = 0
      while c < cols
        if H.base(h.frame.hl_at(r, c)) == H::SHADOW
          n += 1
          top = r if r < top
          bottom = r if r > bottom
          left = c if c < left
          right = c if c > right
        end
        c += 1
      end
      r += 1
    end
    n == 0 ? "none" : "rows #{top}-#{bottom} cols #{left}-#{right}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_depth_step")

    # A modal float on the painter alone: 5 cells on its right column
    # from the row under its top border to the row under its box, 14 on
    # the row under it from the column after its left corner to the
    # column after its box, and none of the cells outside.
    t.assert_equal("right 5 bottom 14 outside 0", step_of(painted(true, false, false, false)), "A modal float draws its depth step, one cell in from its corners")
    frame = painted(true, false, false, false)
    t.assert_equal([H::SHADOW, H::SHADOW], [frame.hl_at(5, 22), frame.hl_at(8, 15)], "The step is drawn in the SHADOW group")
    t.assert_equal("right 0 bottom 0 outside 0", step_of(painted(false, false, false, false)), "A float that is not modal draws no step")
    t.assert_equal("right 0 bottom 0 outside 0", step_of(painted(true, true, false, false)), "NO_COLOR draws no step")
    t.assert_equal("right 0 bottom 0 outside 0", step_of(painted(true, false, true, false)), "16 colors draw no step")
    t.assert_equal("right 0 bottom 0 outside 0", step_of(painted(false, false, false, true)), "A notice draws no step")

    # The finder and the palette: the float one column and one row
    # smaller than the place of design section 9, its step in the last
    # column and the last row of that place, the cells beside the place
    # free: rows 2-32 and cols 1-118 at 120 by 36 for the finder.
    want = {
      80 => "rows 3-20 cols 2-78",
      120 => "rows 3-32 cols 2-118",
      160 => "rows 3-44 cols 2-158"
    }
    palette = {
      80 => "rows 3-19 cols 2-78",
      120 => "rows 3-19 cols 14-106",
      160 => "rows 3-19 cols 34-126"
    }
    sizes = [[24, 80], [36, 120], [48, 160]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      t.assert_equal(want[cols], shaded(session(rows, cols, "<Space>ff"), rows, cols), "The finder's step at #{cols} by #{rows}")
      t.assert_equal(want[cols], shaded(session(rows, cols, "<Space>fgneedle"), rows, cols), "The grep picker's step at #{cols} by #{rows}")
      t.assert_equal(palette[cols], shaded(session(rows, cols, "<Space>p"), rows, cols), "The palette's step at #{cols} by #{rows}")
    end

    # The float itself ends one row and one column before the step.
    h = session(36, 120, "<Space>ff")
    list = h.state.tab.floats.at(0)
    shown = h.state.tab.floats.at(h.state.tab.floats.count - 1)
    t.assert_equal([2, 32, 1, 118], [list.box_top, list.box_bottom, list.box_left, shown.box_right], "The finder's boxes cover rows 2 to 31 and columns 1 to 117")

    # Closing the float takes the step with it.
    t.assert_equal("none", shaded(session(36, 120, "<Space>ff<Esc>"), 36, 120), "Closing the finder draws no step")

    # The palette takes the column of the step back where none is drawn: at
    # 16 colors and under NO_COLOR its width, where it is the screen's room
    # less the step and not capped, is one cell more; its rows are as they
    # were, since the place's last row already holds its box; where capped
    # (120, 160) it is as it was; and nothing is in the SHADOW group at
    # those depths.
    depth = Carat::Domain::ColorDepth
    t.assert_equal([[1, 78, 2, 19], [13, 106, 2, 19], [33, 126, 2, 19]], [palette_box(session_at(24, 80, depth::COLORS_256, false, "<Space>p")), palette_box(session_at(36, 120, depth::COLORS_256, false, "<Space>p")), palette_box(session_at(48, 160, depth::COLORS_256, false, "<Space>p"))], "At 256 colors the palette's box ends on column 77 at 80 and is as it was where capped")
    t.assert_equal([[1, 79, 2, 19], [13, 106, 2, 19], [33, 126, 2, 19]], [palette_box(session_at(24, 80, depth::COLORS_16, false, "<Space>p")), palette_box(session_at(36, 120, depth::COLORS_16, false, "<Space>p")), palette_box(session_at(48, 160, depth::COLORS_16, false, "<Space>p"))], "At 16 colors the palette's box ends on column 78 at 80 and is as it was where capped")
    t.assert_equal([[1, 79, 2, 19], [13, 106, 2, 19], [33, 126, 2, 19]], [palette_box(session_at(24, 80, depth::TRUECOLOR, true, "<Space>p")), palette_box(session_at(36, 120, depth::TRUECOLOR, true, "<Space>p")), palette_box(session_at(48, 160, depth::TRUECOLOR, true, "<Space>p"))], "Under NO_COLOR the palette's box ends on column 78 at 80 and is as it was where capped")
    t.assert_equal(["none", "none"], [shaded(session_at(24, 80, depth::COLORS_16, false, "<Space>p"), 24, 80), shaded(session_at(24, 80, depth::TRUECOLOR, true, "<Space>p"), 24, 80)], "The palette draws no step at 16 colors and under NO_COLOR")
    t.assert_equal([[1, 78, 2, 14], [1, 79, 2, 14]], [palette_box(session_at(16, 80, depth::COLORS_256, false, "<Space>p")), palette_box(session_at(16, 80, depth::COLORS_16, false, "<Space>p"))], "On a short screen the palette keeps its rows and gains the column where no step is drawn")

    t.finish
  end
end

AdaptersDepthStepTest.main if __FILE__ == $0
