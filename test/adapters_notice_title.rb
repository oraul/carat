require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A notice's title of docs/design.md section 1: the level glyph (`✖ ▲ ◆`,
# `X ! i` under ascii) and not a word, at col left + 2 of the notice's
# border row with a blank on each side, its cells on the float's own
# fill (the group's FLOAT_LAYER form), never on the screen's; all in
# Normal when plain. Checked at 80 by 24, 120 by 36, and 160 by 48.
# Scenario: The title is on the float.
module AdaptersNoticeTitleTest
  D = Carat::Domain
  H = Carat::Domain::Highlight

  # An editor of the size with a tab row on a.txt, with the user's lines,
  # NO_COLOR when plain, holding an info, a warning, and an error notice
  # of 16 cells, so the frame is 20 cells wide.
  #: (Integer, Integer, String, bool) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, user, plain)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with_user("option.showtabline 2\n" + user.to_s)
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [])
    h.terminal.no_color = plain
    h.open("a.txt")
    h.assembly.notices.add("sixteen letters.", D::MessageHistory::INFO, h.clock.now)
    h.assembly.notices.add("sixteen letters.", D::MessageHistory::WARNING, h.clock.now)
    h.assembly.notices.add("sixteen letters.", D::MessageHistory::ERROR, h.clock.now)
    h.redraw
    h
  end

  # The glyph's code and the three title cells' groups of the border row, from
  # the blank after the corner: the blank, the glyph, the blank.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Array[Integer]
  def self.title(h, row, left)
    glyph = h.frame.code_at(row, left + 2)
    [glyph, h.frame.hl_at(row, left + 1), h.frame.hl_at(row, left + 2), h.frame.hl_at(row, left + 3)]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_notice_title")

    [[24, 80], [36, 120], [48, 160]].each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      left = cols - 1 - 20
      float = H::FLOAT_LAYER

      # The three border rows are 1, 3, and 5; each title is the glyph of
      # its level on FLOAT, in the level's group.
      h = session(rows, cols, "", false)
      t.assert_equal([0x25C6, H::DIAGNOSTIC_INFO + float, H::DIAGNOSTIC_INFO + float, H::DIAGNOSTIC_INFO + float], title(h, 1, left), "the info title is its glyph on FLOAT at #{cols}")
      t.assert_equal([0x25B2, H::DIAGNOSTIC_WARN + float, H::DIAGNOSTIC_WARN + float, H::DIAGNOSTIC_WARN + float], title(h, 3, left), "the warning title is its glyph on FLOAT at #{cols}")
      t.assert_equal([0x2716, H::DIAGNOSTIC_ERROR + float, H::DIAGNOSTIC_ERROR + float, H::DIAGNOSTIC_ERROR + float], title(h, 5, left), "the error title is its glyph on FLOAT at #{cols}")
      t.assert_equal([H::FLOAT_BORDER, H::FLOAT_BORDER, H::NORMAL_FLOAT], [h.frame.hl_at(1, left), h.frame.hl_at(1, left + 4), h.frame.hl_at(2, left + 2)], "the border stays in FloatBorder and the text in NormalFloat at #{cols}")
      words = 0
      r = 0
      while r < rows
        text = h.row(r)
        words += 1 if text.include?("Info") || text.include?("Warning") || text.include?("Error")
        r += 1
      end
      t.assert_equal(0, words, "no level word is drawn at #{cols}")

      # Under option.icons ascii the glyphs are X, !, and i, in the same
      # groups.
      h = session(rows, cols, "option.icons ascii\n", false)
      t.assert_equal([0x69, 0x21, 0x58], [title(h, 1, left)[0], title(h, 3, left)[0], title(h, 5, left)[0]], "the ascii glyphs mark the levels at #{cols}")

      # Plain: every cell in Normal, the glyphs in ASCII.
      h = session(rows, cols, "", true)
      t.assert_equal([0x69, H::NORMAL, H::NORMAL, H::NORMAL], title(h, 1, left), "a plain title is its ascii glyph in Normal at #{cols}")
      t.assert_equal([0x58, H::NORMAL, H::NORMAL, H::NORMAL], title(h, 5, left), "a plain error title is X in Normal at #{cols}")
    end

    t.finish
  end
end

AdaptersNoticeTitleTest.main if __FILE__ == $0
