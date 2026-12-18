require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The key hint dock's group labels (docs/design.md section 8): the plus
# and the name of an entry that begins more bindings draw in PmenuMatch,
# the accent, in regular weight at 24 bits and at 256 colors; the one
# exception is 16 colors, where bold stands in for tone, as it does for
# table headers. Checked on the dock's drawn cells at 80 by 24, 120 by 36,
# and 160 by 48, through the SGR sequence each color depth gives the cell.
module AdaptersHintGroupTest
  D = Carat::Domain
  H = D::Highlight

  # An editor of the size on a.txt with the default configuration, Space
  # typed, and the delay passed.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.dock(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.with(""), rows: rows, cols: cols, plugins: [])
    h.open("a.txt")
    h.type("<Space>")
    h.wait
    h
  end

  # The 0-based column of the first match of the text on the row, -1 when none.
  #: (Carat::Doubles::EditorHarness, Integer, String) -> Integer
  def self.column_of(h, r, text)
    at = h.row(r).index(text)
    return -1 if at.nil?
    at
  end

  # The row of the dock that holds the text, -1 when none does.
  #: (Carat::Doubles::EditorHarness, Integer, String) -> Integer
  def self.row_of(h, rows, text)
    r = 0
    while r < rows
      return r if column_of(h, r, text) >= 0
      r += 1
    end
    -1
  end

  # The part of an SGR sequence before its colors: the reset and the
  # attributes, "\e[0" alone when the cell is regular.
  #: (String) -> String
  def self.attributes(sequence)
    at = sequence.index(";38;")
    at = sequence.length - 1 if at.nil?
    sequence[0, at]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_hint_group")
    dark = D::Themes.find("carat-dark", "terminal", "")
    match = H::POPUP_MENU_MATCH
    truecolor = Carat::Adapters::SgrTable.from_theme(dark, D::ColorDepth::TRUECOLOR)
    colors256 = Carat::Adapters::SgrTable.from_theme(dark, D::ColorDepth::COLORS_256)
    colors16 = Carat::Adapters::SgrTable.from_theme(dark, D::ColorDepth::COLORS_16)
    clay = ";38;2;#{(dark.fg(match) >> 16) & 255};#{(dark.fg(match) >> 8) & 255};#{dark.fg(match) & 255}"
    clay256 = ";38;5;#{dark.fg256(match) < 0 ? Carat::Adapters::SgrTable.index_256(dark.fg(match)) : dark.fg256(match)}"

    [[24, 80], [36, 120], [48, 160]].each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      h = dock(rows, cols)
      r = row_of(h, rows, "+files")
      t.assert_equal(true, r > 0, "the dock lists +files at #{cols}")
      at = column_of(h, r, "+files")

      # Scenario: Group labels are regular at 24 bits and 256 colors
      i = 0
      while i < 6
        hl = h.frame.hl_at(r, at + i)
        t.assert_equal(match, H.base(hl), "the cell #{i} of +files is in PmenuMatch at #{cols}")
        t.assert_equal("\e[0", attributes(truecolor.at(hl)), "Group labels are regular at 24 bits and 256 colors: cell #{i} of +files is regular at 24 bits at #{cols}")
        t.assert_equal("\e[0", attributes(colors256.at(hl)), "Group labels are regular at 24 bits and 256 colors: cell #{i} of +files is regular at 256 colors at #{cols}")
        i += 1
      end
      hl = h.frame.hl_at(r, at)
      t.assert_equal(true, truecolor.at(hl).include?(clay), "the label is clay at 24 bits at #{cols}")
      t.assert_equal(true, colors256.at(hl).include?(clay256), "the label is clay at 256 colors at #{cols}")

      # The exception: at 16 colors bold stands in for tone.
      t.assert_equal(true, colors16.at(hl).start_with?("\e[0;1;"), "the label is bold at 16 colors, where bold stands in for tone at #{cols}")
    end

    t.finish
  end
end

AdaptersHintGroupTest.main if __FILE__ == $0
