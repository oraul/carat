require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The containers panel's paging keys (containers, requirement "The panel's
# head names the count and the keys"): `<C-d>` and `<C-u>` move half the
# panel's rows, floor(rows / 2), as the editor's half-page scroll does, with
# no scrolloff, so the cursor moves exactly that far whatever the option
# says; the panel's own keymap lists both keys. The panel holds eight rows
# at 80x24, 120x36, and 160x48, so a page is four.
module EditorContainersPagingTest
  # An editor of rows by cols over plugin.rb with the containers plugin and
  # twenty containers, scrolloff 5, the panel open with the cursor on its
  # first row.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.opened(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    i = 0
    while i < 20
      h.containers.add("0000000000#{i < 10 ? "0" : ""}#{i}", "svc-#{i < 10 ? "0" : ""}#{i}", "img:#{i}", "running")
      i += 1
    end
    h.type(":set scrolloff=5<CR>")
    h.type(" cc")
    h.wait
    h
  end

  # The cursor's row and the panel's first shown row after each key of the
  # keys, as "row/top" joined by a comma.
  #: (Integer, Integer, Array[String]) -> String
  def self.walk(rows, cols, keys)
    h = opened(rows, cols)
    out = ""
    keys.each do |key|
      h.type(key)
      out += "," unless out.empty?
      out += "#{h.cursor[0]}/#{h.state.window.top}"
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_paging")
    keys = ["<C-d>", "<C-d>", "<C-d>", "<C-d>", "<C-u>", "<C-u>", "<C-u>", "<C-u>", "<C-u>"]
    want = "4/4,8/8,12/12,16/12,12/8,8/4,4/0,0/0,0/0"

    # Scenario "The panel pages half its rows": the cursor and the view move
    # four rows of the eight, down to the end and back to the first row.
    t.table([
      ["80x24 pages four rows", [24, 80], want],
      ["120x36 pages four rows", [36, 120], want],
      ["160x48 pages four rows", [48, 160], want]
    ]) do |size|
      walk(size[0].to_i, size[1].to_i, keys)
    end

    # The panel's keymap lists the two keys, so its key dock shows them.
    lines = Carat::Plugins::Containers::Plugin.new.panel_keymap
    t.assert_equal([true, true], [lines.include?("keymap.normal <C-d> scroll.half_page_down"), lines.include?("keymap.normal <C-u> scroll.half_page_up")], "the panel's keymap lists <C-d> and <C-u>")

    t.finish
  end
end

EditorContainersPagingTest.main if __FILE__ == $0
