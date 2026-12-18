require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The finder's rows (docs/design.md section 8): the folder dim (PmenuExtra),
# the file name bright, the matched letters sapphire (PmenuMatch, and
# PmenuMatchSel on the highlighted row), the highlighted row marked as in
# section 5. Printable ASCII rows only; under NO_COLOR the spans are not
# drawn.
module EditorFinderRowsTest
  H = Carat::Domain::Highlight
  ROOT = "/p"

  # /p with lib/alpha.rb, lib/beta.rb, and docs/guide.md, and two lines
  # holding "needle" in lib/a.txt and lib/b.txt.
  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/alpha.rb", "a = 1\n")
    files.put("lib/beta.rb", "b = 2\n")
    files.put("docs/guide.md", "guide\n")
    files.put("lib/a.txt", "x needle y\n")
    files.put("lib/b.txt", "x needle y\n")
    files
  end

  # A finder over the disk with the keys typed, no color when plain.
  #: (String, bool) -> Carat::Doubles::EditorHarness
  def self.session(keys, plain)
    h = Carat::Doubles::EditorHarness.new(files: disk, config: Carat::Doubles::FixedConfig.with(""), rows: 24, cols: 80, plugins: [Carat::Plugins::Finder::Plugin.new])
    h.terminal.no_color = true if plain
    h.open("lib/alpha.rb")
    h.type(keys)
    h
  end

  # The group, without its layer, of the cell of the text column col in the
  # list float's row r (0 is the query row).
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Integer
  def self.group(h, r, col)
    window = h.state.tab.floats.at(0).window
    H.base(h.frame.hl_at(window.row + r, window.col + col))
  end

  # The groups of the columns of the row.
  #: (Carat::Doubles::EditorHarness, Integer, Array[Integer]) -> Array[Integer]
  def self.groups(h, r, columns)
    out = []
    columns.each { |c| out << group(h, r, c.to_i) }
    out
  end

  # A 24-bit color as the r;g;b of an SGR sequence.
  #: (Integer) -> String
  def self.rgb(color)
    c = color.to_i
    "#{(c >> 16) & 255};#{(c >> 8) & 255};#{c & 255}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_finder_rows")
    dark = Carat::Domain::Themes.find("carat-dark", "terminal", "")
    menu = H::POPUP_MENU
    extra = H::POPUP_MENU_EXTRA
    match = H::POPUP_MENU_MATCH
    match_sel = H::POPUP_MENU_MATCH_SELECTED
    label = H::POPUP_MENU_LABEL_SELECTED

    # Scenario: A file row has its folder dim and its matched letters sapphire.
    # Row 1 "▎ lib/a.txt" is the highlighted one, row 2 "  lib/alpha.rb".
    h = session("<Space>ffa", false)
    lines = h.state.tab.floats.at(0).window.buffer.lines
    t.assert_equal(["▎ lib/a.txt", "  lib/alpha.rb"], [lines[1], lines[2]], "the rows the typed a lists, best first")
    t.assert_equal([extra, extra, extra, extra, match, menu, menu, menu, menu], groups(h, 2, [2, 3, 4, 5, 6, 7, 8, 9, 10]), "A file row has its folder dim and its matched letters sapphire: lib/ in PmenuExtra, the a of alpha.rb in PmenuMatch, the rest in Pmenu")

    # Scenario: The highlighted row keeps its label and shows its matched letters.
    t.assert_equal([label, label, label, label, match_sel, label, label, label], groups(h, 1, [2, 3, 4, 5, 6, 7, 8, 9]), "The highlighted row keeps its label and shows its matched letters: the folder in PmenuLabelSel, the a of a.txt in PmenuMatchSel")

    # Scenario: The matched letters are drawn at every color depth.
    float = h.state.tab.floats.at(0).window
    sgr = Carat::Adapters::SgrTable.from_theme(dark, Carat::Domain::ColorDepth::TRUECOLOR)
    letter = h.frame.hl_at(float.row + 2, float.col + 6)
    folder = h.frame.hl_at(float.row + 2, float.col + 2)
    name = h.frame.hl_at(float.row + 2, float.col + 7)
    t.assert_equal([true, true], [sgr.at(letter).start_with?("\e[0;38;2;#{rgb(dark.fg(match))}"), sgr.at(folder).include?("38;2;#{rgb(dark.fg(extra))}")], "The matched letters are drawn at every color depth: under truecolor the letter is the accent, regular, and the folder takes the dim color")
    sgr16 = Carat::Adapters::SgrTable.from_theme(dark, Carat::Domain::ColorDepth::COLORS_16)
    t.assert_equal([true, true], [sgr16.at(letter) != sgr16.at(name), sgr16.at(folder) != sgr16.at(name)], "The matched letters are drawn at every color depth: at 16 colors the letter and the folder differ from the file name")

    # Scenario: Initials and several terms mark every term's place.
    h = session("<Space>fflb rb", false)
    t.assert_equal([match_sel, label, label, label, match_sel, label, label, label, label, match_sel, match_sel], groups(h, 1, [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]), "Initials and several terms mark every term's place: the l and the b of lib/beta.rb for lb, the rb at its end")

    # Scenario: A grep row has its folder dim and its matched words sapphire.
    h = session("<Space>fgneedle", false)
    rows = h.state.tab.floats.at(0).window.buffer.lines
    t.assert_equal(["▎ lib/a.txt  1  x needle y", "  lib/b.txt  1  x needle y"], [rows[1], rows[2]], "the grep rows the typed word lists")
    t.assert_equal([extra, extra, extra, extra, menu, menu, match, match, match, match, match, match, menu, menu], groups(h, 2, [2, 3, 4, 5, 6, 17, 18, 19, 20, 21, 22, 23, 24, 25]), "A grep row has its folder dim and its matched words sapphire: lib/ in PmenuExtra and needle in PmenuMatch")
    t.assert_equal([match_sel, match_sel, label], [group(h, 1, 18), group(h, 1, 23), group(h, 1, 25)], "The highlighted grep row shows the matched word in PmenuMatchSel")

    # Scenario: The spans are not drawn under NO_COLOR.
    h = session("<Space>ffa", true)
    t.assert_equal([group(h, 2, 7), group(h, 2, 7), group(h, 2, 7)], [group(h, 2, 2), group(h, 2, 5), group(h, 2, 6)], "The spans are not drawn under NO_COLOR: the folder and the matched letter keep the row's group")

    t.finish
  end
end

EditorFinderRowsTest.main if __FILE__ == $0
