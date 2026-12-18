require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The quiet backdrop of docs/design.md section 1: behind a modal float no
# cursor line and no bold number are drawn, and every backdrop cell, the
# signs and the margin columns beside a full-width float included, draws in
# the GUIDE tone on the editor background. Checked on the drawn cells of
# the palette and the finder at 80 by 24, 120 by 36, and 160 by 48, and on
# the float painter alone; NO_COLOR keeps the backdrop plain.
module AdaptersModalBackdropTest
  D = Carat::Domain
  H = D::Highlight

  # An editor on a file of 60 lines, the cursor on line 1, a sign of each
  # kind on rows 2 to 4, and a line of 120 characters on line 6 whose tail
  # reaches the last column beside a full-width float.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/p")
    text = ""
    i = 0
    while i < 60
      text += i == 5 ? "#{"x" * 119}t\n" : "line #{i}\n"
      i += 1
    end
    files.put("lib/alpha.rb", text)
    files.put("lib/beta.rb", "b = 2\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, rows.to_i, cols.to_i, [Carat::Plugins::Finder::Plugin.new])
    h.open("lib/alpha.rb")
    h.buffer.place_sign("test", 1, 1, "X", H::SIGN_COLUMN)
    h.buffer.place_sign("test", 2, 1, "!", H::DIAGNOSTIC_ERROR)
    h.buffer.place_sign("test", 3, 1, "+", H::ADDED)
    h.type(keys.to_s)
    h
  end

  # Whether a box of the tab page's floats covers the cell.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> bool
  def self.covered?(h, r, c)
    layer = h.state.tab.floats
    i = 0
    while i < layer.count
      f = layer.at(i)
      return true if r >= f.box_top && r < f.box_bottom && c >= f.box_left && c < f.box_right
      i += 1
    end
    false
  end

  # The backdrop cells that are not quiet: a glyph outside the GUIDE
  # tone, or any cell on the cursor line's background, in the rows from the
  # one under the tab bar to the one above the message row, the floats'
  # boxes left out and the depth step (the SHADOW group) too. "none" when
  # there are none, else the first three as "row,col:group".
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> String
  def self.loud(h, rows, cols)
    found = []
    r = 1
    while r < rows - 2
      c = 0
      while c < cols
        unless covered?(h, r, c)
          hl = h.frame.hl_at(r, c)
          glyph = h.frame.code_at(r, c) != 32
          stepped = H.base(hl) == H::SHADOW
          found << "#{r},#{c}:#{hl}" if !stepped && (hl >= H::CURSOR_LINE_LAYER || (glyph && H.base(hl) != H::INDENT_GUIDE))
        end
        c += 1
      end
      r += 1
    end
    found.empty? ? "none" : "#{found.length} #{found.first(3).join(" ")}"
  end

  # The frame of the float painter alone over a cursor line of a number
  # in CursorLineNr, a sign in SignColumn, a diagnostic sign, and a blank
  # on the cursor line, the float modal or not, plain or not.
  #: (bool, bool) -> Carat::Domain::Frame
  def self.painted(modal, plain)
    notices = D::Notices.new(message_history: D::MessageHistory.new)
    painter = Carat::Adapters::FloatPainter.new(cache: D::LineCache.new, notices: notices)
    painter.plain = plain
    painter.configure(D::Options.new)
    spec = D::FloatSpec.new(anchor: "editor", row: 3, col: 8, height: 2, width: 8, border: true, title: "T", z: 50)
    window = D::Window.new(buffer: D::Buffer.new(lines: ["one", "two"], path: nil, line_ending: "\n"))
    box = D::FloatWindow.new(window: window, spec: spec)
    box.place(0, 0, 8, 30, true)
    box.modal = modal
    floats = D::FloatLayer.new
    floats.add(box, false)
    frame = D::Frame.new(rows: 8, cols: 30)
    frame.put(1, 0, "!", H::DIAGNOSTIC_ERROR + H::CURSOR_LINE_LAYER)
    frame.put(1, 1, "1", H::CURSOR_LINE_NUMBER + H::CURSOR_LINE_LAYER)
    frame.put(1, 3, "text", H::NORMAL + H::CURSOR_LINE_LAYER)
    frame.put(1, 7, " ", H::NORMAL + H::CURSOR_LINE_LAYER)
    frame.put(2, 0, "X", H::SIGN_COLUMN)
    frame.put(2, 1, "5", H::LINE_NUMBER_FIFTH)
    frame.put(3, 0, "~", H::CHANGED)
    painter.build_key(floats, 8, 30, 0)
    painter.paint(frame, floats, Array.new(8, 1), 8, 8, 30, true)
    frame
  end

  # The groups of the cells of painted: the sign and the bold number on
  # the cursor line, its text and its blank, a sign on another row, a fifth
  # number, and a changed sign.
  #: (bool, bool) -> Array[Integer]
  def self.groups(modal, plain)
    f = painted(modal, plain)
    [f.hl_at(1, 0), f.hl_at(1, 1), f.hl_at(1, 3), f.hl_at(1, 7), f.hl_at(2, 0), f.hl_at(2, 1), f.hl_at(3, 0)]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_modal_backdrop")

    quiet = [H::INDENT_GUIDE, H::INDENT_GUIDE, H::INDENT_GUIDE, H::NORMAL, H::INDENT_GUIDE, H::INDENT_GUIDE, H::INDENT_GUIDE]
    t.assert_equal(quiet, groups(true, false), "Under a modal float every glyph is in the GUIDE tone, its cursor-line layer gone, a blank on the cursor line on the plain background")
    t.assert_equal([H::DIAGNOSTIC_ERROR + H::CURSOR_LINE_LAYER, H::CURSOR_LINE_NUMBER + H::CURSOR_LINE_LAYER, H::NORMAL + H::CURSOR_LINE_LAYER, H::NORMAL + H::CURSOR_LINE_LAYER, H::SIGN_COLUMN, H::LINE_NUMBER_FIFTH, H::CHANGED], groups(false, false), "A non-modal float leaves the cursor line, its bold number, and the signs as they are")
    t.assert_equal([H::DIAGNOSTIC_ERROR + H::CURSOR_LINE_LAYER, H::CURSOR_LINE_NUMBER + H::CURSOR_LINE_LAYER, H::NORMAL + H::CURSOR_LINE_LAYER, H::NORMAL + H::CURSOR_LINE_LAYER, H::SIGN_COLUMN, H::LINE_NUMBER_FIFTH, H::CHANGED], groups(true, true), "NO_COLOR keeps the plain backdrop, the cursor line included")

    sizes = [[24, 80], [36, 120], [48, 160]]
    sizes.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      t.assert_equal("none", loud(session(rows, cols, "<Space>p"), rows, cols), "Behind the palette no cell is loud at #{cols} by #{rows}")
      t.assert_equal("none", loud(session(rows, cols, "<Space>ff"), rows, cols), "Behind the finder no cell is loud at #{cols} by #{rows}")
      t.assert_equal("none", loud(session(rows, cols, "<Space>fg"), rows, cols), "Behind the grep picker no cell is loud at #{cols} by #{rows}")
    end

    # The cursor line and the signs come back with the float closed.
    h = session(36, 120, "<Space>p<Esc>")
    t.assert_equal(true, loud(h, 36, 120) != "none", "Closing the float draws the cursor line and the signs again")

    t.finish
  end
end

AdaptersModalBackdropTest.main if __FILE__ == $0
