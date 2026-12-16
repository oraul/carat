require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The palette writes its keys in carat notation once, when it opens, so a
# frame builds no key string: the palette's keys hold the notation before
# any key is typed and the same strings after the filter changed, at 80 by
# 24, 120 by 36, and 160 by 48.
#
# Scenario: The keys are ready when the palette opens.
module EditorPaletteKeysOnceTest
  # An editor of the size on a.txt with the keys typed.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.session(rows, cols, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    h = Carat::Doubles::EditorHarness.default(files, rows.to_i, cols.to_i)
    h.open("a.txt")
    h.type(keys.to_s)
    h
  end

  # The key of the entry named name, "-" for none.
  #: (Carat::Doubles::EditorHarness, String) -> String
  def self.key_of(h, name)
    palette = h.assembly.palette
    i = 0
    while i < palette.names.length
      return palette.keys[i].to_s if palette.names[i] == name.to_s
      i += 1
    end
    "-"
  end

  # How many keys still spell the leader in the Vim notation.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.spelled(h)
    count = 0
    h.assembly.palette.keys.each do |key|
      count += 1 if key.to_s.include?("<Space>")
    end
    count
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_palette_keys_once")
    sizes = [[24, 80], [36, 120], [48, 160]]

    # Scenario: The keys are ready when the palette opens: the leader as
    # the glyph, a control key as a caret, the other keys as Vim spells
    # them, an ex command without a key.
    sizes.each do |size|
      h = session(size[0], size[1], "<Space>p")
      t.assert_equal(["␣p", "␣bb", "^Ws", "<C-PageDown>", "", 0], [key_of(h, "palette.open"), key_of(h, "buffer.list"), key_of(h, "window.split"), key_of(h, "tab.next"), key_of(h, ":split"), spelled(h)], "the palette's keys are in carat notation when it opens at #{size[1]}")
    end

    # Scenario: Typing changes no key: the filter reads the keys built when
    # the palette opened.
    sizes.each do |size|
      h = session(size[0], size[1], "<Space>p")
      before = h.assembly.palette.keys.join(",")
      h.type("split<C-n><C-p>x<BS>")
      t.assert_equal([true, 0], [before == h.assembly.palette.keys.join(","), spelled(h)], "the keys stay as they were built while the filter changes at #{size[1]}")
    end
    t.finish
  end
end

EditorPaletteKeysOnceTest.main if __FILE__ == $0
