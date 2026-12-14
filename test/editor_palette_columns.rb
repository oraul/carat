require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The palette's rows draw no id column: a row is its description, from the
# text column (b+4), up to the key column minus 2, where the name column
# stood before. Checked at 80 by 24, 120 by 36, and 160 by 48 with a plugin
# whose two actions have a description between the old and the new room and
# one longer than both.
#
# Scenario: No id column.
module EditorPaletteColumnsTest
  MEDIUM = "Describe the one thing this action does in detail"
  LONG = "Explain at length everything this action does, step by step, in a description far longer than any row of the palette can show whole"

  # A plugin of two actions, a description of 49 characters and one of
  # 130, and no key.
  class Pair < Carat::PluginApi::Plugin
    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(name: "pair", version: "1.0.0", api_version: Carat::PluginApi::VERSION, actions: { "plugin.pair.medium" => MEDIUM, "plugin.pair.long" => LONG }, commands: {}, bindings: [], events: [], options: [], option_types: {}, filetypes: [])
    end
  end

  # An editor of the size on a.txt with the Pair plugin, the palette open
  # on plugin.pair.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.with(""), rows: rows.to_i, cols: cols.to_i, plugins: [Pair.new])
    h.open("a.txt")
    h.type("<Space>pplugin.pair")
    h
  end

  # The list rows of the topmost float, under its query row.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.lines(h)
    floats = h.state.tab.floats
    all = floats.at(floats.count - 1).window.buffer.lines
    all[1, all.length - 1].to_a
  end

  # The list row that starts with the text after its two inset cells, "".
  #: (Carat::Doubles::EditorHarness, String) -> String
  def self.row_starting(h, text)
    found = ""
    lines(h).each do |line|
      found = line.to_s if line.to_s[2, text.length].to_s == text.to_s
    end
    found
  end

  # The cells of the description a row shows: its text from the inset on,
  # trailing blanks left out.
  #: (String) -> String
  def self.shown(row)
    row.to_s[2, row.to_s.length].to_s.rstrip
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_palette_columns")
    sizes = [[24, 80], [36, 120], [48, 160]]

    # Scenario: No id column. Neither action's name stands in a row.
    sizes.each do |size|
      h = session(size[0], size[1])
      all = lines(h).join("\n")
      t.assert_equal([false, false], [all.include?("plugin.pair.medium"), all.include?("plugin.pair.long")], "no row draws an action's name at #{size[1]}")
    end

    # Scenario: The description takes the name column's room. A 49-cell
    # description, past the old room of the width less 44, shows whole.
    sizes.each do |size|
      h = session(size[0], size[1])
      t.assert_equal(MEDIUM, shown(row_starting(h, "Describe")), "a description past the old room shows whole at #{size[1]}")
    end

    # Scenario: A longer description is cut with the mark and keeps more
    # cells than before: the text less the key column's 12, the gap, and
    # the inset, at least.
    sizes.each do |size|
      h = session(size[0], size[1])
      floats = h.state.tab.floats
      width = floats.at(floats.count - 1).window.width
      row = shown(row_starting(h, "Explain"))
      t.assert_equal([true, true], [row.end_with?("…"), Carat::Domain::DisplayWidth.text_width(row, 0) >= width - 16], "a long description is cut to the room of the name column at #{size[1]}")
    end
    t.finish
  end
end

EditorPaletteColumnsTest.main if __FILE__ == $0
