require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A long notice of docs/design.md sections 1 and 9 wraps to at most three
# rows of the frame's text width (the width less four), at a blank where
# it can, and ends in a dim `…` after its last cell, the text cut one cell
# short and its trailing blanks trimmed before the mark; a text of three
# rows or fewer ends in no mark. Checked at 80 by 24, 120 by 36, and 160
# by 48 with the frame 40, 60, and 60 cells wide.
# Scenario: A long notice wraps and ends in a mark.
module AdaptersNoticeWrapTest
  D = Carat::Domain
  H = Carat::Domain::Highlight

  # An editor of the size with a tab row on a.txt, the user's lines read,
  # and one error notice of the text.
  #: (Integer, Integer, String, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, user, text)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with_user("option.showtabline 2\n" + user.to_s)
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [])
    h.open("a.txt")
    h.assembly.notices.add(text.to_s, D::MessageHistory::ERROR, h.clock.now)
    h.redraw
    h
  end

  # The words w<from> to w<to> of two digits, one blank between.
  #: (Integer, Integer) -> String
  def self.words(from, to)
    out = +""
    n = from
    while n <= to
      out << " " if n > from
      out << "w" << (n < 10 ? "0" : "") << n.to_s
      n += 1
    end
    out
  end

  # The text cells of a frame row of a frame at left, width cells wide:
  # from left + 2, width - 4 cells.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> String
  def self.text(h, row, left, width)
    h.row(row)[left + 2, width - 4].to_s
  end

  # The cell's text as it reads, trailing blanks off.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> String
  def self.read(h, row, left, width)
    text(h, row, left, width).rstrip
  end

  #: (String, Integer) -> String
  def self.letters(c, n)
    c * n
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_notice_wrap")

    # Fifty words of three cells: the rows break at a blank, the third is
    # cut one cell short of its width and ends in the mark, the dim `…`
    # on the last text cell, col right - 2 of the frame.
    per = { 80 => 9, 120 => 14, 160 => 14 }
    [[24, 80], [36, 120], [48, 160]].each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      width = cols / 2
      width = 60 if width > 60
      left = cols - 1 - width
      n = per[cols]
      h = session(rows, cols, "", words(1, 50))
      t.assert_equal([words(1, n), words(n + 1, 2 * n), words(2 * n + 1, 3 * n) + "…"], [read(h, 2, left, width), read(h, 3, left, width), read(h, 4, left, width)], "a long notice wraps to three rows and ends in the mark at #{cols}")
      t.assert_equal([0x2026, H::MESSAGE_DIM + H::FLOAT_LAYER, H::NORMAL_FLOAT], [h.frame.code_at(4, cols - 4), h.frame.hl_at(4, cols - 4), h.frame.hl_at(4, cols - 5)], "the mark is dim on the last text cell and the text before it is not at #{cols}")
      t.assert_equal([0x2570, 0x256F], [h.frame.code_at(5, left), h.frame.code_at(5, cols - 2)], "the frame closes under the third row at #{cols}")
    end

    # A text that fills exactly three rows ends in no mark.
    h = session(36, 120, "", letters("b", 56) + letters("c", 56) + letters("d", 56))
    t.assert_equal([letters("b", 56), letters("c", 56), letters("d", 56), 0x2570], [read(h, 2, 59, 60), read(h, 3, 59, 60), read(h, 4, 59, 60), h.frame.code_at(5, 59)], "a text of three full rows is not marked")

    # A word longer than a row is broken at the width; trailing blanks
    # before the cut are trimmed before the mark.
    h = session(36, 120, "", letters("b", 56) + letters("c", 56) + letters("d", 54) + " " + letters("e", 10))
    t.assert_equal([letters("b", 56), letters("c", 56), letters("d", 54) + "…"], [read(h, 2, 59, 60), read(h, 3, 59, 60), read(h, 4, 59, 60)], "the blank before the mark is trimmed")
    t.assert_equal(0x2026, h.frame.code_at(4, 61 + 54), "the mark follows the trimmed text")

    # A short text is one row.
    h = session(36, 120, "", "short")
    t.assert_equal(["short", 0x2570], [read(h, 2, 110, 9), h.frame.code_at(3, 110)], "a short notice is one row")

    # Under option.icons ascii the mark is three dots, cut three cells short.
    h = session(36, 120, "option.icons ascii\n", letters("b", 56) + letters("c", 56) + letters("d", 60))
    t.assert_equal(letters("d", 53) + "...", read(h, 4, 59, 60), "the ascii mark is three dots")

    t.finish
  end
end

AdaptersNoticeWrapTest.main if __FILE__ == $0
