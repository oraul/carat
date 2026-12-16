require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The keys that matter sit in the bottom border, two cells between one
# hint and the next (docs/design.md section 1, Spacing): `⌫ back  Esc
# close` in the key hints' border, `⏎ open  ^s split  ^v vsplit  ^t tab` in
# the finder's and grep's, the blanks dim on the float like the keys.
# Checked on the drawn cells at 80 by 24, 120 by 36, and 160 by 48.
module EditorHintBordersTest
  ROOT = "/p"

  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/alpha.rb", "needle one\nneedle two\n")
    files.put("docs/guide.md", "guide\n")
    files
  end

  # The finder plugin's editor of the size on lib/alpha.rb, the keys typed.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.picker(rows, cols, keys)
    h = Carat::Doubles::EditorHarness.with_plugins(disk, rows.to_i, cols.to_i, [Carat::Plugins::Finder::Plugin.new])
    h.open("lib/alpha.rb")
    h.type(keys.to_s)
    h.wait
    h
  end

  # The row whose text holds the text, -1 when none does.
  #: (Carat::Doubles::EditorHarness, Integer, String) -> Integer
  def self.row_of(h, rows, text)
    r = 0
    while r < rows
      return r if h.row(r).include?(text)
      r += 1
    end
    -1
  end

  # The two cells after the text's first match on the row and the groups
  # of both.
  #: (Carat::Doubles::EditorHarness, Integer, String) -> Array[untyped] # the rows read are mixed
  def self.blanks(h, r, text)
    at = h.row(r).index(text).to_i + text.length
    [h.row(r)[at, 2], h.frame.hl_at(r, at), h.frame.hl_at(r, at + 1)]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_hint_borders")
    dim = Carat::Domain::Highlight::MESSAGE_DIM + Carat::Domain::Highlight::FLOAT_LAYER
    keys = "⏎ open  ^s split  ^v vsplit  ^t tab "

    [[24, 80], [36, 120], [48, 160]].each do |size|
      rows = size[0].to_i
      cols = size[1].to_i

      # The key hints' border at the dock's bottom row, rows - 3.
      files = Carat::Doubles::MemoryFiles.new
      files.put("a.txt", "one\n")
      h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.with(""), rows: rows, cols: cols, plugins: [])
      h.open("a.txt")
      h.type("<Space>")
      h.wait
      r = rows - 3
      t.assert_equal(true, h.row(r).include?("╰ ⌫ back  Esc close ─"), "the key hints' border reads ⌫ back, two cells, Esc close at #{cols}")
      t.assert_equal(["  ", dim, dim], blanks(h, r, "⌫ back"), "the two blanks between the hints are dim on the float at #{cols}")

      # The finder's and grep's border, on the row of the float's bottom.
      ["<Space>ff", "<Space>fg"].each do |open|
        h = picker(rows, cols, open)
        r = row_of(h, rows, "╰ " + keys)
        t.assert_equal(true, r > 0, "the picker #{open} border reads the four hints two cells apart at #{cols}")
        t.assert_equal(["  ", dim, dim], blanks(h, r, "⏎ open"), "the blanks after open are dim on the float for #{open} at #{cols}")
        t.assert_equal(["  ", dim, dim], blanks(h, r, "^s split"), "the blanks after split are dim on the float for #{open} at #{cols}")
      end
    end

    t.finish
  end
end

EditorHintBordersTest.main if __FILE__ == $0
