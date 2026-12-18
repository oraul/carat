require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The palette's cut has one shape (docs/design.md section 9, truncation):
# the cut mark right after the last kept character, the blanks the cut
# leaves at the end of the kept text trimmed first, and the row's last cell
# free. Checked at 80 by 24, 120 by 36, and 160 by 48 with a plugin whose
# two actions have a description cut on a blank and one cut inside a word.
#
# Scenario: A cut on a blank keeps no blank before the mark.
# Scenario: A cut at a blank keeps no blank before the mark.
# Scenario: A cut inside a word keeps its shape.
module EditorCutPaletteTest
  # A plugin of two actions with the descriptions, no key.
  class Pair < Carat::PluginApi::Plugin
    # @rbs @blank: String
    # @rbs @word: String

    #: (String, String) -> void
    def initialize(blank, word)
      @blank = blank
      @word = word
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(name: "pair", version: "1.0.0", api_version: Carat::PluginApi::VERSION, actions: { "plugin.pair.blank" => @blank, "plugin.pair.word" => @word }, commands: {}, bindings: [], events: [], options: [], option_types: {}, filetypes: [])
    end
  end

  # An editor of the size on a.txt with the plugin, the palette open on
  # plugin.pair.
  #: (Integer, Integer, String, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, blank, word)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.with(""), rows: rows.to_i, cols: cols.to_i, plugins: [Pair.new(blank, word)])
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

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_cut_palette")
    sizes = [[24, 80], [36, 120], [48, 160]]

    sizes.each do |size|
      # The cells of a description's column: a short row's whole width less
      # the inset.
      room = lines(session(size[0], size[1], "x", "z")).at(0).to_s.length - 2

      # The kept text is room - 2 characters; the description puts a blank
      # last among them.
      h = session(size[0], size[1], "x" * (room - 3) + " " + "y" * 60, "z" * (room + 20))

      # Scenario: A cut on a blank keeps no blank before the mark.
      # Scenario: A cut at a blank keeps no blank before the mark.
      blank = row_starting(h, "xxx")
      t.assert_equal("  " + "x" * (room - 3) + "…" + "  ", blank, "a cut on a blank puts the mark right after the last letter at #{size[1]}")

      # Scenario: A cut inside a word keeps its shape. The mark follows the
      # kept letters, and the last cell of the row is free.
      word = row_starting(h, "zzz")
      t.assert_equal("  " + "z" * (room - 2) + "…" + " ", word, "a cut inside a word ends in the mark and one free cell at #{size[1]}")
    end
    t.finish
  end
end

EditorCutPaletteTest.main if __FILE__ == $0
