require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The completion's detail column is drawn dim (docs/design.md section 9):
# PmenuExtra on a row, its selected form on the selected row, and the
# label and the kind letter stay in the menu's own groups. Checked on the
# drawn cells at 80 by 24, 120 by 36, and 160 by 48.
module EditorCompletionDetailTest
  D = Carat::Domain
  H = Carat::Domain::Highlight

  # An editor of the size on a.txt holding eight spaces, the ascii icons,
  # and the three candidates, "fi" typed after the spaces, then the keys.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "        \n")
    config = Carat::Doubles::FixedConfig.with_user("option.icons ascii\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [])
    h.completions.add("file_name", "variable", "String", "")
    h.completions.add("filter", "function", "Array", "")
    h.completions.add("final", "keyword", "", "")
    h.open("a.txt")
    h.type("Afi" + keys.to_s)
    h
  end

  # The screen column of the typed word's first character.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.word_col(h)
    window = h.state.tab.layout_window
    window.col + window.gutter_width(h.state.options) + window.cursor.col - window.left - 2
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_completion_detail")

    [[24, 80], [36, 120], [48, 160]].each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      h = session(rows, cols, "")
      floats = h.state.tab.floats
      float = floats.at(floats.index_of(h.assembly.completion_menu.float_id))
      top = float.window.row
      label = word_col(h)
      detail = label + 9 + 2

      # Scenario "The detail is dim": the rows are final (no detail),
      # filter, file_name; the selected row is final.
      t.assert_equal([H::POPUP_MENU_EXTRA, H::POPUP_MENU_EXTRA, "A", "S"], [H.base(h.frame.hl_at(top + 1, detail)), H.base(h.frame.hl_at(top + 2, detail + 5 - 1)), h.frame.code_at(top + 1, detail).chr, h.frame.code_at(top + 2, detail).chr], "the detail of a row is drawn in PmenuExtra at #{cols}")
      t.assert_equal([H::POPUP_MENU, H::POPUP_MENU], [H.base(h.frame.hl_at(top + 1, label)), H.base(h.frame.hl_at(top + 1, label - 4))], "the label and the kind letter keep the menu's group at #{cols}")
      t.assert_equal([H::POPUP_MENU, H::POPUP_MENU], [H.base(h.frame.hl_at(top + 1, detail - 1)), H.base(h.frame.hl_at(top + 1, detail + 5))], "the cells around the detail keep the menu's group at #{cols}")

      # Scenario "The detail is dim": the selection moved to
      # file_name, whose detail takes the selected form.
      h.type("<C-p>")
      t.assert_equal([H::POPUP_MENU_EXTRA_SELECTED, H::POPUP_MENU_EXTRA], [H.base(h.frame.hl_at(top + 2, detail)), H.base(h.frame.hl_at(top + 1, detail))], "the selected row's detail is drawn in PmenuExtraSel at #{cols}")
    end

    t.finish
  end
end

EditorCompletionDetailTest.main if __FILE__ == $0
