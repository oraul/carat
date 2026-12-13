require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The containers panel counts display cells, not characters: a wide
# character (CJK) takes two cells, a combining mark none, so a name is cut
# to 30 cells and an image to 40, and the image and state columns start at
# the same cell on every row.
module EditorContainersCellsTest
  ID = "0123456789ab"
  OTHER = "ba9876543210"
  THIRD = "001122334455"
  WIDE = "日本語"
  ACCENT = "e\u0301"

  # The lines of the panel's buffer, [] when it is not open.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.panel_lines(h)
    s = h.assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      return b.lines if b.title == "containers"
      i += 1
    end
    [""].drop(1)
  end

  # The panel's rows over containers added as [name, image, state] triples.
  #: (Array[Array[String]]) -> Array[String]
  def self.rows(list)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Carat::Plugins::Containers::Plugin.new])
    h.open("a.txt")
    ids = [ID, OTHER, THIRD]
    i = 0
    while i < list.length
      h.containers.add(ids[i].to_s, list[i][0].to_s, list[i][1].to_s, list[i][2].to_s)
      i += 1
    end
    h.type(" cc")
    h.wait
    panel_lines(h)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_cells")

    # Scenario "Columns count display cells": a wide name takes two cells a
    # character and a combining mark none, so the image column starts at the
    # same cell on every row.
    lines = rows([[WIDE, "nginx", "up"], ["db", "pg", "up"], ["#{ACCENT}x", "pg", "up"]])
    t.assert_equal(["日本語  nginx  up", "db      pg     up", "#{ACCENT}x      pg     up"], lines, "a wide name is padded by cells, a combining mark takes none")

    # A name over 30 cells is cut to at most 30 with an ellipsis, a wide
    # character never split; the same for an image over 40.
    wide = "日" * 40
    lines = rows([[wide, "a" * 50, "up"]])
    t.assert_equal(["#{"日" * 14}…  #{"a" * 39}…  up"], lines, "a name of wide characters is cut by cells and an image by cells")

    # A name of 20 cells that holds 40 characters is not cut.
    lines = rows([[ACCENT * 20, "pg", "up"]])
    t.assert_equal(["#{ACCENT * 20}  pg  up"], lines, "a name of combining marks over 30 characters but 20 cells is not cut")

    t.finish
  end
end

EditorContainersCellsTest.main if __FILE__ == $0
