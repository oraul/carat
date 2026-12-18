require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The notice frame of docs/design.md sections 1 and 9: the notices stack
# in one frame of one width, its right border on column cols - 2 and its
# top border on row 1, the notices joined by `├──┤` rows and the frame
# closed by one `╰──╯` row, never a `╰──╯` over a `╭──╮`. The width is
# min(widest + 4, 60, floor(cols / 2)): columns 39 to 78 at 80 by 24, 59
# to 118 at 120 by 36, 99 to 158 at 160 by 48, rows and columns 0-based.
# Scenario: Three notices share one frame.
# Scenario: A long notice caps the frame.
module AdaptersNoticeFrameTest
  D = Carat::Domain

  # An editor of the size with a tab row on a.txt.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with_user("option.showtabline 2\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [])
    h.open("a.txt")
    h
  end

  #: (Carat::Doubles::EditorHarness, String, Integer) -> Array[Integer]
  def self.notify(h, text, level)
    h.assembly.notices.add(text.to_s, level.to_i, h.clock.now)
  end

  # The cells of a frame row from a column, a count of them.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> String
  def self.cells(h, row, from, count)
    h.row(row)[from.to_i, count.to_i].to_s
  end

  # A border row: the left corner, a blank, the glyph, a blank, the edge
  # up to the right corner, width cells in all.
  #: (String, String, String, Integer) -> String
  def self.rule(left, glyph, right, width)
    left + " " + glyph + " " + "─" * (width - 5) + right
  end

  # A text row: the side, a blank, the text padded to width - 4 cells, a
  # blank, the side.
  #: (String, Integer) -> String
  def self.line(text, width)
    "│ " + text + " " * (width - 4 - text.length) + " │"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_notice_frame")

    [[24, 80], [36, 120], [48, 160]].each do |size|
      rows = size[0].to_i
      cols = size[1].to_i

      # Three short notices share one frame as wide as the widest text
      # and four: 24 cells, the right border on col cols - 2.
      h = session(rows, cols)
      notify(h, "saved", D::MessageHistory::INFO)
      notify(h, "disk almost full", D::MessageHistory::WARNING)
      notify(h, "unknown cop Style/Gx", D::MessageHistory::ERROR)
      h.redraw
      left = cols - 1 - 24
      want = [
        rule("╭", "◆", "╮", 24),
        line("saved", 24),
        rule("├", "▲", "┤", 24),
        line("disk almost full", 24),
        rule("├", "✖", "┤", 24),
        line("unknown cop Style/Gx", 24),
        "╰" + "─" * 22 + "╯"
      ]
      got = []
      r = 1
      while r <= 7
        got << cells(h, r, left, 24)
        r += 1
      end
      t.assert_equal(want, got, "three notices are one frame of one width, joined by tee rows, rows 1 to 7 at #{cols}")
      t.assert_equal([0x256E, 0x20], [h.frame.code_at(1, cols - 2), h.frame.code_at(1, cols - 1)], "the frame's right border is on col cols - 2 at #{cols}")
      t.assert_equal([0x20, 0x20], [h.frame.code_at(1, left - 1), h.frame.code_at(1, cols - 1)], "the cells beside the frame stay free at #{cols}")
      closings = 0
      r = 0
      while r < rows
        closings += 1 if h.frame.code_at(r, left) == 0x2570
        r += 1
      end
      t.assert_equal(1, closings, "only the last notice closes the frame with a bottom corner at #{cols}")

      # A long text caps the width at 60 and at half the screen: cols 39
      # to 78 at 80, 59 to 118 at 120, 99 to 158 at 160.
      h = session(rows, cols)
      notify(h, "an error text that is long enough to take the whole width of the frame it is in", D::MessageHistory::ERROR)
      h.redraw
      wide = cols / 2
      wide = 60 if wide > 60
      left = cols - 1 - wide
      close = 2
      while h.frame.code_at(close, left) != 0x2570 && close < rows - 3
        close += 1
      end
      t.assert_equal([0x256D, 0x256E, 0x2570, 0x256F, true], [h.frame.code_at(1, left), h.frame.code_at(1, cols - 2), h.frame.code_at(close, left), h.frame.code_at(close, cols - 2), close > 2], "a long notice's frame is #{wide} cells wide, cols #{left} to #{cols - 2} at #{cols}")
    end

    t.finish
  end
end

AdaptersNoticeFrameTest.main if __FILE__ == $0
