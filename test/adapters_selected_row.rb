require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The selected row of docs/design.md section 5: the sapphire bar
# (PmenuMarkSel), the SELECTION fill, and a bold label (PmenuLabelSel), in
# every list: a menu float (the palette, the completion menu, the command
# line's menu), drawn with no band of PmenuSel under its label, and a
# plugin's marked row (the explorer's current row). The float painter
# alone first, then the whole editor, at 24-bit color, 16 colors, and
# NO_COLOR.
module AdaptersSelectedRowTest
  D = Carat::Domain
  H = D::Highlight
  ROWS = 8
  COLS = 30

  # A bordered menu float of three rows with the second selected, painted
  # in full on a frame: the painter plain or not, under the icon set given,
  # its first text row, the row's text overridden when given.
  #: (bool, String, String) -> Carat::Domain::Frame
  def self.menu_frame(plain, icons, second)
    notices = D::Notices.new(message_history: D::MessageHistory.new)
    painter = Carat::Adapters::FloatPainter.new(cache: D::LineCache.new, notices: notices)
    painter.plain = plain
    options = D::Options.new
    options.icons = icons.to_s
    painter.configure(options)
    spec = D::FloatSpec.new(anchor: "editor", row: 2, col: 1, height: 3, width: 8, border: true, title: "", z: 50)
    window = D::Window.new(buffer: D::Buffer.new(lines: ["one", second.to_s, "three"], path: nil, line_ending: "\n"))
    box = D::FloatWindow.new(window: window, spec: spec)
    box.place(0, 0, ROWS, COLS, true)
    box.selected = 1
    floats = D::FloatLayer.new
    floats.add(box, false)
    frame = D::Frame.new(rows: ROWS, cols: COLS)
    painter.build_key(floats, ROWS, COLS, 0)
    painter.paint(frame, floats, Array.new(ROWS, 1), 8, ROWS, COLS, true)
    frame
  end

  # The glyph and the group of the selected row's padding cell on the
  # left, its first and its last text cell, and its padding cell on the
  # right (columns 2 to 11 of row 4), then the unselected row's first
  # padding cell and first text cell.
  #: (Carat::Domain::Frame) -> Array[untyped] # the rows read are mixed
  def self.row_cells(f)
    [f.cell(4, 2).char, H.base(f.cell(4, 2).hl), H.base(f.cell(4, 3).hl), H.base(f.cell(4, 10).hl), H.base(f.cell(4, 11).hl), f.cell(3, 2).char, H.base(f.cell(3, 2).hl), H.base(f.cell(3, 3).hl)]
  end

  # The [row, column] of every bar glyph, a bar or a pipe, in PmenuMarkSel
  # of the editor's screen, as "row,column" text.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.bars(h)
    out = []
    r = 0
    while r < h.state.screen_rows
      c = 0
      while c < h.state.screen_cols
        cell = h.frame.cell(r, c)
        out << "#{r},#{c}" if (cell.char == "▎" || cell.char == "|") && H.base(cell.hl) == H::POPUP_MENU_MARK_SELECTED
        c += 1
      end
      r += 1
    end
    out
  end

  # The groups, without layers, of the cells of row r from column c on,
  # for n cells.
  #: (Carat::Doubles::EditorHarness, Integer, Integer, Integer) -> Array[Integer]
  def self.groups(h, r, c, n)
    out = []
    i = 0
    while i < n
      out << H.base(h.frame.hl_at(r, c + i))
      i += 1
    end
    out
  end

  # An editor on a.txt over a small disk, no color when plain, with the
  # terminal's color depth given.
  #: (bool, Integer) -> Carat::Doubles::EditorHarness
  def self.editor(plain, colors)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "fi_tail\n")
    config = Carat::Doubles::FixedConfig.with_user("option.icons ascii\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [])
    h.terminal.no_color = true if plain
    h.terminal.colors = colors
    h.completions.add("file_name", "variable", "String", "")
    h.completions.add("filter", "function", "Array", "")
    h.open("a.txt")
    h
  end

  # The explorer's tree over a small disk with b.rb current, no color when
  # plain, at the color depth given.
  #: (bool, Integer) -> Carat::Doubles::EditorHarness
  def self.explorer(plain, colors)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to("/home/ada/proj")
    files.put("a.md", "alpha\n")
    files.put("b.rb", "puts 1\n")
    files.put("docs/guide.md", "guide\n")
    config = Carat::Doubles::FixedConfig.with("option.icons unicode\nplugin.explorer.width 30\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: Carat::Plugins::Registry.all)
    h.terminal.no_color = true if plain
    h.terminal.colors = colors
    h.open("b.rb")
    h.type(" e")
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_selected_row")

    # Scenario: A menu's selected row is the selected row of section 5. The
    # bar stands in the padding cell at the left, in PmenuMarkSel, the
    # label in PmenuLabelSel across the text cells, the padding cell at the
    # right in PmenuSel; the other rows stay in Pmenu with a blank padding.
    t.assert_equal(["▎", H::POPUP_MENU_MARK_SELECTED, H::POPUP_MENU_LABEL_SELECTED, H::POPUP_MENU_LABEL_SELECTED, H::POPUP_MENU_SELECTED, " ", H::POPUP_MENU, H::POPUP_MENU], row_cells(menu_frame(false, "unicode", "two")), "A menu's selected row: the bar in PmenuMarkSel, the label in PmenuLabelSel, the fill to the right, and no band; the other rows in Pmenu")

    # Scenario: The ascii set draws the bar as a pipe, and so does NO_COLOR.
    t.assert_equal(["|", H::POPUP_MENU_MARK_SELECTED, H::POPUP_MENU_LABEL_SELECTED, H::POPUP_MENU_LABEL_SELECTED, H::POPUP_MENU_SELECTED, " ", H::POPUP_MENU, H::POPUP_MENU], row_cells(menu_frame(false, "ascii", "two")), "Under option.icons ascii the selected row's bar is a pipe")
    t.assert_equal(["|", H::POPUP_MENU_MARK_SELECTED, H::POPUP_MENU_LABEL_SELECTED, H::POPUP_MENU_LABEL_SELECTED, H::POPUP_MENU_SELECTED, " ", H::POPUP_MENU, H::POPUP_MENU], row_cells(menu_frame(true, "unicode", "two")), "Under NO_COLOR the selected row keeps its bar, as a pipe, and its bold label")

    # Scenario: A row that holds its own bar is not marked twice (the
    # finder's rows start with one).
    t.assert_equal([" ", H::POPUP_MENU_SELECTED, "▎"], [menu_frame(false, "unicode", "▎ two").cell(4, 2).char, H.base(menu_frame(false, "unicode", "▎ two").cell(4, 2).hl), menu_frame(false, "unicode", "▎ two").cell(4, 3).char], "A row that starts with the bar keeps its own: the padding cell holds none and takes the fill")

    # Scenario: The palette, the completion menu, and the command line's
    # menu draw it, at every color depth.
    [["24 bits", false, 16_777_216], ["16 colors", false, 16], ["NO_COLOR", true, 256]].each do |mode|
      label = mode[0].to_s
      h = editor(mode[1] == true, mode[2].to_i)
      h.type("<Space>p")
      found = bars(h)
      first = found.empty? ? "0,0" : found[0].to_s
      r = first.split(",")[0].to_s.to_i
      c = first.split(",")[1].to_s.to_i
      t.assert_equal([1, "|", [H::POPUP_MENU_LABEL_SELECTED, H::POPUP_MENU_LABEL_SELECTED]], [found.length, h.frame.cell(r, c).char, groups(h, r, c + 1, 2)], "The palette's selected row is the bar and a bold label: #{label}")
      h.type("<Esc>")
      h.type("ifi")
      found = bars(h)
      first = found.empty? ? "0,0" : found[0].to_s
      r = first.split(",")[0].to_s.to_i
      c = first.split(",")[1].to_s.to_i
      t.assert_equal([1, "|", H::POPUP_MENU_LABEL_SELECTED], [found.length, h.frame.cell(r, c).char, H.base(h.frame.hl_at(r, c + 2))], "The completion menu's selected row is the bar and a bold label: #{label}")
      h.type("<Esc>:e <Tab>")
      found = bars(h)
      t.assert_equal(true, found.length <= 1, "The command line's menu marks at most its selected row: #{label}")
    end

    # Scenario: A plugin's marked row, the explorer's current row, is the
    # bar and a bold label, at every color depth.
    [["24 bits", false, 16_777_216], ["16 colors", false, 16], ["NO_COLOR", true, 256]].each do |mode|
      label = mode[0].to_s
      h = explorer(mode[1] == true, mode[2].to_i)
      found = bars(h)
      first = found.empty? ? "0,0" : found[0].to_s
      r = first.split(",")[0].to_s.to_i
      c = first.split(",")[1].to_s.to_i
      side = H::SIDEBAR_LAYER
      t.assert_equal([1, 0, side + H::POPUP_MENU_MARK_SELECTED, side + H::POPUP_MENU_LABEL_SELECTED, side + H::POPUP_MENU_LABEL_SELECTED], [found.length, c, h.frame.hl_at(r, c), h.frame.hl_at(r, 1), h.frame.hl_at(r, 29)], "The explorer's current row is the bar and a bold label across the tree: #{label}")
    end

    t.finish
  end
end

AdaptersSelectedRowTest.main if __FILE__ == $0
