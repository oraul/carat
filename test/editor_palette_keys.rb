require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The palette's keys are written in carat notation (the leader as the
# open-box glyph, a control key as ^X) and right-aligned in a column of the
# widest key of the whole result set, whose last cell is the text area's
# last; the description runs to the key column minus 2. Checked at 80 by
# 24, 120 by 36, and 160 by 48.
#
# Scenario: The keys are right-aligned in carat notation.
module EditorPaletteKeysTest
  LEADER = 0x2423
  LONG = "Walk the whole tree of the project, one entry at a time, and report each file and folder it holds"

  # A plugin whose one action has a description longer than a row.
  class Long < Carat::PluginApi::Plugin
    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(name: "long", version: "1.0.0", api_version: Carat::PluginApi::VERSION, actions: { "plugin.long.go" => LONG }, commands: {}, bindings: ["keymap.normal Zx plugin.long.go"], events: [], options: [], option_types: {}, filetypes: [])
    end
  end

  # An editor of the size on a.txt with the Long plugin, whose action is
  # bound to Zx, the keys typed.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with("")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows.to_i, cols: cols.to_i, plugins: [Long.new])
    h.open("a.txt")
    h.type(keys.to_s)
    h
  end

  # The topmost float.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::FloatWindow
  def self.float(h)
    floats = h.state.tab.floats
    floats.at(floats.count - 1)
  end

  # The screen row of the float's list row of the entry named name, -1 for
  # none.
  #: (Carat::Doubles::EditorHarness, String) -> Integer
  def self.row_of(h, name)
    f = float(h)
    palette = h.assembly.palette
    top = palette.selected - (f.window.buffer.lines.length - 1) + 1
    top = 0 if top < 0
    i = 0
    while i < f.window.buffer.lines.length - 1
      return f.window.row + 1 + i if palette.names[palette.matches[top + i]] == name.to_s
      i += 1
    end
    -1
  end

  # The last text column of the float.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.last_col(h)
    f = float(h)
    f.window.col + f.window.width - 1
  end

  # The cells of the widest key of the whole result set, the matches and
  # not the shown rows, in carat notation, 12 at most.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.widest(h)
    palette = h.assembly.palette
    best = 0
    palette.matches.each do |entry|
      text = palette.keys[entry].to_s
      at = text.index("<Space>")
      while !at.nil?
        text = text.byteslice(0, at).to_s + "\u2423" + text.byteslice(at + 7, text.bytesize - at - 7).to_s
        at = text.index("<Space>")
      end
      w = Carat::Domain::DisplayWidth.text_width(text, 0)
      best = w if w > best
    end
    best > 12 ? 12 : best
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_palette_keys")
    sizes = [[24, 80], [36, 120], [48, 160]]

    # Scenario: The leader is the open-box glyph, three cells for a leader
    # chord, and the key ends the text area.
    sizes.each do |size|
      h = session(size[0], size[1], "<Space>pbuffer.list")
      row = row_of(h, "buffer.list")
      last = last_col(h)
      t.assert_equal([LEADER, 98, 98], [h.frame.code_at(row, last - 2), h.frame.code_at(row, last - 1), h.frame.code_at(row, last)], "the leader chord of buffer.list is the glyph and bb, ending at col #{last} at #{size[1]}")
    end

    # Scenario: The keys are right-aligned: the last cells of rows with
    # keys of two, three, and four cells meet in one column.
    sizes.each do |size|
      h = session(size[0], size[1], "<Space>pw")
      last = last_col(h)
      seen = []
      h.assembly.palette.matches.each_with_index do |entry, i|
        break if i >= 12
        row = row_of(h, h.assembly.palette.names[entry])
        next if row < 0 || h.assembly.palette.keys[entry].to_s.empty?
        seen << h.frame.code_at(row, last)
      end
      t.assert_equal(true, seen.length > 1 && seen.all? { |code| code != 32 }, "every key ends at col #{last} at #{size[1]}")
    end

    # Scenario: The description runs to the key column minus 2: a cut
    # description of a bound action ends in the mark at the last cell less
    # the key column's width and two, with the key right-aligned past it.
    sizes.each do |size|
      h = session(size[0], size[1], "<Space>pplugin.long")
      row = row_of(h, "plugin.long.go")
      last = last_col(h)
      mark = last - widest(h) - 2
      # The cut leaves no blank before the mark: the mark is the last
      # character of the description, at the column or a blank run left of it.
      shown = mark
      shown -= 1 while shown > 0 && h.frame.code_at(row, shown) == 32
      t.assert_equal([0x2026, 32, 32, 90, 120], [h.frame.code_at(row, shown), h.frame.code_at(row, mark + 1), h.frame.code_at(row, mark + 2), h.frame.code_at(row, last - 1), h.frame.code_at(row, last)], "the cut description ends at col #{mark}, two cells before the key column, and Zx ends at col #{last} at #{size[1]}")
    end
    t.finish
  end
end

EditorPaletteKeysTest.main if __FILE__ == $0
