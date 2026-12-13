require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The empty views (docs/design.md section 6): the finder's list for text
# that matches nothing and the explorer's empty folder each say one dim
# sentence that names the key to use.
module EditorEmptyStatesTest
  H = Carat::Domain::Highlight
  ROOT = "/p"

  # /p with lib/alpha.rb and docs/guide.md.
  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("lib/alpha.rb", "a = 1\n")
    files.put("docs/guide.md", "guide\n")
    files
  end

  # A finder over the disk with the keys typed, no color when plain.
  #: (String, bool) -> Carat::Doubles::EditorHarness
  def self.finder(keys, plain)
    h = Carat::Doubles::EditorHarness.new(files: disk, config: Carat::Doubles::FixedConfig.with(""), rows: 24, cols: 80, plugins: [Carat::Plugins::Finder::Plugin.new])
    h.terminal.no_color = true if plain
    h.open("lib/alpha.rb")
    h.type(keys)
    h
  end

  # The list float's lines after the query row.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.list(h)
    lines = h.state.tab.floats.at(0).window.buffer.lines
    lines[1, lines.length - 1].to_a
  end

  # The group, without its layer, of the cell of the list float's row r (0
  # is the query row) at its text column col.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Integer
  def self.group(h, r, col)
    window = h.state.tab.floats.at(0).window
    H.base(h.frame.hl_at(window.row + r, window.col + col))
  end

  # The explorer over a root whose only entries are ignored, so its tree
  # lists none.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.explorer(icons)
    config = Carat::Doubles::FixedConfig.with("option.icons #{icons}\nplugin.explorer.ignore lib docs\n")
    h = Carat::Doubles::EditorHarness.new(files: disk, config: config, rows: 24, cols: 80, plugins: Carat::Plugins::Registry.all)
    h.open("lib/alpha.rb")
    h.type(" e")
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_empty_states")
    extra = H::POPUP_MENU_EXTRA
    sentence = "  No matches  Esc close"

    # Scenario: The finder's empty list names the key that leaves.
    h = finder("<Space>ffzzz", false)
    t.assert_equal([sentence], list(h), "The finder's empty list names the key that leaves: one sentence, no row")
    t.assert_equal([extra, extra, extra, extra, extra], [group(h, 1, 2), group(h, 1, 5), group(h, 1, 13), group(h, 1, 16), group(h, 1, 22)], "The finder's empty list is dim: every cell of the sentence in PmenuExtra")

    # Scenario: The grep picker's empty list names the key that leaves.
    h = finder("<Space>fgzzz", false)
    t.assert_equal([sentence, extra, extra], [list(h)[0], group(h, 1, 2), group(h, 1, 22)], "The grep picker's empty list names the key that leaves, dim")

    # Scenario: The empty list leaves the sentence plain under NO_COLOR.
    h = finder("<Space>ffzzz", true)
    t.assert_equal([sentence, group(h, 1, 30), group(h, 1, 30)], [list(h)[0], group(h, 1, 2), group(h, 1, 22)], "The empty list under NO_COLOR keeps the sentence and its group plain")

    # Scenario: The grep picker's hint stays before any text is typed.
    h = finder("<Space>fg", false)
    t.assert_equal(["  Type to search the files' lines"], list(h), "The grep picker's hint stays before any text is typed")

    # Scenario: The explorer's empty folder names its key
    # Scenario: An empty folder names its key
    h = explorer("ascii")
    t.assert_equal([" Empty folder  a add", "", ""], [h.row(1)[0, 20], h.row(2)[0, 1], h.row(2)[1, 29].to_s.strip], "The explorer's empty folder reads one sentence with its key, and no other row")
    t.assert_equal([H::COMMENT, H::COMMENT, H::COMMENT], [H.base(h.frame.hl_at(1, 1)), H.base(h.frame.hl_at(1, 10)), H.base(h.frame.hl_at(1, 19))], "The explorer's empty folder is dim: its sentence in the comment group")
    h.type("a" + "x.rb<CR>")
    t.assert_equal([true, "Created x.rb"], [h.files.exist?("x.rb"), h.message], "the key the sentence names creates in the root")
    t.assert_equal(true, h.row(1)[0, 20].include?("x.rb"), "the tree lists the new file in place of the sentence")

    # Scenario: The empty folder's sentence under option.icons unicode is the same.
    h = explorer("unicode")
    t.assert_equal(" Empty folder  a add", h.row(1)[0, 20], "The empty folder's sentence under option.icons unicode is the same")

    t.finish
  end
end

EditorEmptyStatesTest.main if __FILE__ == $0
