require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The completion menu is framed with the shared float inset (docs/design.md
# section 9): its border at b = the word's column - 6, the padding at b+1,
# the selected row's bar at b+2, a space, the kind letter at b+4, a space,
# and the label at b+6 on the word's column, the bar never touching the
# frame; where b would be under 1 it is 1 and the label shifts right.
# The line is indented eight columns so the word stands past the gutter.
# Checked on the drawn cells at 80 by 24, 120 by 36, and 160 by 48 (the
# kind letters are the ascii icons').
module EditorCompletionFrameTest
  D = Carat::Domain
  SPACE = 32

  # An editor of the size on a.txt holding "_tail" and the three
  # candidates, "fi" typed at the start of its line, so the popup shows.
  #: (Integer, Integer, String, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, text, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", text.to_s)
    config = Carat::Doubles::FixedConfig.with_user("option.icons ascii\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [])
    h.completions.add("file_name", "variable", "String", "")
    h.completions.add("filter", "function", "Array", "")
    h.completions.add("final", "keyword", "", "")
    h.open("a.txt")
    h.type(keys.to_s)
    h
  end

  # The popup's float.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::FloatWindow
  def self.popup(h)
    floats = h.state.tab.floats
    floats.at(floats.index_of(h.assembly.completion_menu.float_id))
  end

  # The screen column of the typed word's first character.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.word_col(h)
    window = h.state.tab.layout_window
    window.col + window.gutter_width(h.state.options) + window.cursor.col - window.left - 2
  end

  # The screen row of the cursor.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.cursor_row(h)
    window = h.state.tab.layout_window
    window.row + window.row_offset(window.cursor.row)
  end

  # The codes of the cells at the columns from from, count of them, joined.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> String
  def self.codes(h, row, from, count)
    out = +""
    i = 0
    while i < count
      out << h.frame.code_at(row, from + i).chr
      i += 1
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_completion_frame")

    [[24, 80], [36, 120], [48, 160]].each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      h = session(rows, cols, "        \n", "Afi")
      float = popup(h)
      b = word_col(h) - 6
      top = float.window.row

      # Scenario "The popup keeps the inset": the border b, the label on the
      # word's column.
      t.assert_equal([true, b], [float.edged?, float.box_left], "the menu is framed and its border is the word's column less 6 at #{cols}")
      t.assert_equal([D::Highlight::FLOAT_BORDER, D::Highlight::FLOAT_BORDER, D::Highlight::FLOAT_BORDER], [D::Highlight.base(h.frame.hl_at(float.box_top, b)), D::Highlight.base(h.frame.hl_at(top + 1, b)), D::Highlight.base(h.frame.hl_at(float.box_bottom - 1, float.box_right - 1))], "the frame is drawn in the border group at #{cols}")
      t.assert_equal(cursor_row(h) + 1, float.box_top, "the frame's top border is on the row under the cursor row at #{cols}")

      # Scenario "The popup keeps the inset": pad, bar column, space, kind
      # letter, space, label.
      t.assert_equal(["  ", "k", "final"], [codes(h, top, b + 1, 1) + codes(h, top, b + 3, 1), codes(h, top, b + 4, 1), codes(h, top, b + 6, 5)], "the selected row has its pad and space empty, the kind at b+4, the label at b+6 at #{cols}")
      t.assert_equal([SPACE, true, D::Highlight::POPUP_MENU_MARK_SELECTED], [h.frame.code_at(top, b + 1), h.frame.code_at(top, b + 2) != SPACE, D::Highlight.base(h.frame.hl_at(top, b + 2))], "the bar stands at b+2 in the selected mark group, the padding empty at #{cols}")
      t.assert_equal(["  ", "f", "filter", "  ", "v", "file_name"], [codes(h, top + 1, b + 1, 1) + codes(h, top + 1, b + 2, 1), codes(h, top + 1, b + 4, 1), codes(h, top + 1, b + 6, 6), codes(h, top + 2, b + 1, 1) + codes(h, top + 2, b + 2, 1), codes(h, top + 2, b + 4, 1), codes(h, top + 2, b + 6, 9)], "the other rows have their bar column empty, the kind at b+4, the label at b+6 at #{cols}")
      t.assert_equal(true, D::Highlight.base(h.frame.hl_at(top, float.box_right - 2)) == D::Highlight::POPUP_MENU_SELECTED && h.frame.code_at(top, float.box_right - 2) == SPACE, "the cell before the right border stays empty at #{cols}")
    end

    # Scenario "The frame stays on the screen": at 40 columns the word is
    # at column 6, so b = 1 and the label shifts right.
    h = session(12, 40, "_tail\n", "ifi")
    float = popup(h)
    t.assert_equal([1, 6, "final"], [float.box_left, word_col(h), codes(h, float.window.row, 7, 5)], "with the border pushed to column 1 the label shifts right to column 7")

    # Scenario "Above the word at the bottom of the screen": the bottom border ends on the row above
    # the cursor row.
    sizes = [[24, 80], [36, 120], [48, 160]]
    sizes.each do |size|
      lines = +""
      i = 0
      while i < size[0] + 4
        lines << "x\n"
        i += 1
      end
      lines << "        \n"
      h = session(size[0], size[1], lines, "GAfi")
      float = popup(h)
      t.assert_equal([cursor_row(h), 5], [float.box_bottom, float.box_bottom - float.box_top], "on the last text row the framed menu ends on the row above the cursor at #{size[1]}")
    end

    t.finish
  end
end

EditorCompletionFrameTest.main if __FILE__ == $0
