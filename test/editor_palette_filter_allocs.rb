require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The palette keeps each entry's name without its leading colons from the
# moment the entry is added, so a key typed into the filter makes no string
# per ex command: every command added to the palette cost the bench's
# palette scenario an object per key (make metrics-compare reads that
# figure against main's, and it must not grow). Here 300 ex commands are
# added to the open palette and a text that matches none of them is typed,
# the bytes the key allocates measured against the same key with none
# added; a typed name still finds its command.
#
# Scenario: The filter reads the names kept without their colons.
# Scenario: A key typed into the filter makes no string per command.
module EditorPaletteFilterAllocsTest
  COMMANDS = 300

  # An editor on a.txt with the palette open and count ex commands added.
  #: (Integer) -> Carat::Doubles::EditorHarness
  def self.session(count)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    h = Carat::Doubles::EditorHarness.default(files, 24, 80)
    h.open("a.txt")
    h.type("<F1>")
    n = 0
    while n < count
      h.assembly.palette.add(":cmd#{n}", "", "Describe the command")
      n += 1
    end
    h
  end

  # The bytes the key q allocates in a fresh session, -1 when a collection
  # ran meanwhile, which makes the figure meaningless.
  #: (Integer) -> Integer
  def self.cost(count)
    h = session(count)
    cycle = GC.stat("cycle")
    before = GC.stat("bytes")
    h.type("q")
    after = GC.stat("bytes")
    cycle == GC.stat("cycle") ? after - before : -1
  end

  # The least cost of a few tries that no collection spoiled, 1 million
  # when all were.
  #: (Integer) -> Integer
  def self.least(count)
    least = 1_000_000
    try = 0
    while try < 5
      cost = cost(count)
      least = cost if cost >= 0 && cost < least
      try += 1
    end
    least
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_palette_filter_allocs")

    # Scenario: The filter reads the names kept without their colons.
    h = session(COMMANDS)
    palette = h.assembly.palette
    h.type("cmd7")
    t.assert_equal(":cmd7", palette.names[palette.selected_entry], "a typed command name finds the ex command whose name starts so, its colon not part of the match")

    # Scenario: A key typed into the filter makes no string per command.
    extra = least(COMMANDS) - least(0)
    t.assert_equal(true, extra < 2000, "300 added commands add under 2000 bytes to a key of the filter")

    t.finish
  end
end

EditorPaletteFilterAllocsTest.main if __FILE__ == $0
