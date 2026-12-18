require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The completion's documentation pane (docs/design.md section 9): it joins
# the menu's right border, which turns into the tees of the two frames, its
# text at the joint + 2, as tall as the menu, drawn only when 24 cells fit
# between the joint and the last column but one and only when the
# candidate has documentation, never on the menu's left. Checked on the
# drawn cells at 80 by 24, 120 by 36, and 160 by 48, and with the explorer
# open at 80 and 160.
module EditorCompletionDocsTest
  D = Carat::Domain
  ROOT = "/home/ada/proj"
  TEE_DOWN = 0x252C
  TEE_UP = 0x2534
  CORNER = 0x256E

  # An editor of the size on a.txt holding spaces count wide, with the
  # unicode icons, the three candidates, and documentation on "final"; the
  # explorer is open when side is true. "fi" is typed after the spaces.
  #: (Integer, Integer, Integer, bool) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, indent, side)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("a.txt", " " * indent.to_i + "\n")
    config = Carat::Doubles::FixedConfig.with("option.icons unicode\n")
    plugins = side ? Carat::Plugins::Registry.all : []
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: plugins)
    h.completions.add("file_name", "variable", "String", "")
    h.completions.add("filter", "function", "Array", "")
    h.completions.add("final", "keyword", "", "")
    h.completions.document(2, "Ends the block.")
    h.open("a.txt")
    h.type(" e<C-w>l") if side
    h.type("Afi")
    h
  end

  # The float of a menu's float id, nil-free: the topmost float otherwise.
  #: (Carat::Doubles::EditorHarness, Integer) -> Carat::Domain::FloatWindow
  def self.float_of(h, id)
    floats = h.state.tab.floats
    floats.at(floats.index_of(id))
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_completion_docs")

    [[24, 80], [36, 120], [48, 160]].each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      h = session(rows, cols, 8, false)
      menu = h.assembly.completion_menu
      popup = float_of(h, menu.float_id)
      docs = float_of(h, menu.docs_float_id)
      joint = popup.box_right - 1

      # Scenario "Documentation beside the selected item": the left border of
      # the pane on the menu's right border, both ends tees, the two as
      # tall as each other.
      t.assert_equal([2, joint, popup.box_top, popup.box_bottom], [h.state.tab.floats.count, docs.box_left, docs.box_top, docs.box_bottom], "the documentation pane stands on the menu's right border, as tall as the menu at #{cols}")
      t.assert_equal([TEE_DOWN, TEE_UP], [h.frame.code_at(popup.box_top, joint), h.frame.code_at(popup.box_bottom - 1, joint)], "the joint is a tee down on top and a tee up below at #{cols}")
      t.assert_equal([CORNER, true], [h.frame.code_at(docs.box_top, docs.box_right - 1), docs.box_right - 1 <= cols - 2], "the pane's own corner is rounded and its right border is at cols - 2 at most at #{cols}")
      t.assert_equal([joint + 2, "E", " "], [docs.window.col, h.frame.code_at(docs.window.row, joint + 2).chr, h.frame.code_at(docs.window.row, joint + 1).chr], "the pane's text starts at the joint + 2 at #{cols}")
    end

    # Scenario "The float follows the selection": an item without any shows no pane
    # and the menu keeps its own corners.
    h = session(24, 80, 8, false)
    h.type("<C-n>")
    menu = h.assembly.completion_menu
    popup = float_of(h, menu.float_id)
    t.assert_equal([1, 0, CORNER, 0x2502], [h.state.tab.floats.count, menu.docs_float_id, h.frame.code_at(popup.box_top, popup.box_right - 1), h.frame.code_at(popup.box_top + 1, popup.box_right - 1)], "with no documentation no pane is drawn and the menu's right border is its own")

    # Scenario "No room on the right": the joint at cols - 2 - 24 draws
    # the pane, one cell less does not.
    h = session(24, 80, 30, false)
    menu = h.assembly.completion_menu
    popup = float_of(h, menu.float_id)
    t.assert_equal([80 - 2 - 24, 2], [popup.box_right - 1, h.state.tab.floats.count], "with 24 cells between the joint and the last column but one the pane is drawn")
    h = session(24, 80, 31, false)
    menu = h.assembly.completion_menu
    popup = float_of(h, menu.float_id)
    t.assert_equal([80 - 2 - 23, 1, 0], [popup.box_right - 1, h.state.tab.floats.count, menu.docs_float_id], "with 23 cells the pane is not drawn and is not put on the menu's left")

    # Scenario "No room on the right": at 80 it
    # does not fit and is not drawn, at 160 it joins the menu on its right.
    h = session(24, 80, 8, true)
    menu = h.assembly.completion_menu
    t.assert_equal([true, 1, 0], [menu.showing?, h.state.tab.floats.count, menu.docs_float_id], "with the explorer open at 80 the pane is not drawn")
    h = session(48, 160, 8, true)
    menu = h.assembly.completion_menu
    popup = float_of(h, menu.float_id)
    docs = float_of(h, menu.docs_float_id)
    t.assert_equal([2, popup.box_right - 1, true], [h.state.tab.floats.count, docs.box_left, docs.box_left > popup.box_left], "with the explorer open at 160 the pane stays on the menu's right")

    # A typed character ends in one ShowCompletion call, so the selected
    # candidate's documentation is asked for once per typed key, not twice:
    # the second call HandleKey's follow made found the popup unchanged and
    # still ran ShowCompletionDocs again.
    h = session(24, 80, 8, false)
    source = h.completions
    before = source.documented
    h.type("l")
    t.assert_equal(1, source.documented - before, "completion docs: a typed character asks for the documentation once")
    before = source.documented
    h.type("<C-n>")
    t.assert_equal(1, source.documented - before, "completion docs: a key that moves the selection asks for the documentation once")
    before = source.documented
    h.type("<Left>")
    t.assert_equal(1, source.documented - before, "completion docs: a key that is no text asks for the documentation once while the popup shows")

    t.finish
  end
end

EditorCompletionDocsTest.main if __FILE__ == $0
