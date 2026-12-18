require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module EditorExplorerTest
  ROOT = "/home/ada/proj"
  H = Carat::Domain::Highlight

  # /home/ada/proj with two files, a docs directory, a nested lib
  # directory, and hidden entries.
  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("a.md", "alpha\n")
    files.put("b.rb", "puts 1\n")
    files.put("docs/guide.md", "guide\n")
    files.put("lib/deep/x.rb", "x\n")
    files.put(".env", "K=1\n")
    files.put(".git/HEAD", "ref\n")
    files
  end

  # The shipped configuration with the icon set and further lines.
  #: (String, String) -> Carat::Domain::Config
  def self.config_with(icons, more)
    Carat::Doubles::FixedConfig.with("option.icons #{icons}\nplugin.explorer.width 30\n#{more}")
  end

  # An editor with the registry's plugins over the disk, on path, with the
  # given configuration.
  #: (String, Carat::Domain::Config) -> Carat::Doubles::EditorHarness
  def self.editor_on(path, config)
    h = Carat::Doubles::EditorHarness.new(files: disk, config: config, rows: 24, cols: 80, plugins: Carat::Plugins::Registry.all)
    h.open(path)
    h
  end

  #: (untyped) -> Carat::Doubles::EditorHarness # a table value is mixed
  def self.session(keys)
    h = editor_on("a.md", config_with("ascii", ""))
    h.type(keys)
    h
  end

  # A session in which each "|" in keys lets more than timeoutlen pass
  # with no key, as a person pausing would.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.slow_session(keys)
    h = editor_on("a.md", config_with("ascii", ""))
    parts = keys.split("|")
    i = 0
    while i < parts.length
      if i > 0
        h.wait
        h.wait
        h.wait
      end
      h.type(parts[i].to_s)
      i += 1
    end
    h
  end

  # The lines of the tree's buffer, [] when it is not listed, the line of
  # the current file, the buffer's marked row, shown with a bar in its
  # marker column: the buffer's text leaves that column blank, and the
  # presenter draws the bar on the cursor's row alone.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.tree_lines(h)
    s = h.assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      if b.title == "explorer"
        out = []
        j = 0
        while j < b.lines.length
          line = b.lines[j]
          out << (j == b.marked_row ? "|" + line[1, line.length - 1].to_s : line)
          j += 1
        end
        return out
      end
      i += 1
    end
    []
  end

  # The paths of the listed file buffers, the tree's scratch buffer left
  # out, "" for an unnamed one.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.file_paths(h)
    s = h.assembly.buffers
    out = []
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      path = b.path
      out << (path.nil? ? "" : path) unless b.tabless?
      i += 1
    end
    out
  end

  # Every window as [col, columns, name].
  #: (Carat::Doubles::EditorHarness) -> Array[untyped] # the rows read are mixed
  def self.shape(h)
    layout = h.state.tab.layout
    out = []
    layout.leaves.each do |id|
      w = layout.window_at(id)
      name = w.buffer.display_name
      out << [w.col, w.width, name.nil? ? "" : name]
    end
    out
  end

  TREE = [" > docs", " > lib", "|m a.md", " r b.rb"]
  OPEN = [[0, 30, "explorer"], [31, 49, "a.md"]]
  DOCS = [" - docs", "   m guide.md", " > lib", "|m a.md", " r b.rb"]
  LIB = [" > docs", " - lib", "   > deep", "|m a.md", " r b.rb"]
  DEEP = [" > docs", " - lib", "   - deep", "     r x.rb", "|m a.md", " r b.rb"]

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_explorer")

    # Opening, focusing, and closing: rows are [label, keys, [windows, current
    # window, cursor]].
    t.table([
      ["<leader>e opens the tree at the left, focused on the current file", " e", [OPEN, 1, [2, 0]]],
      ["<leader>e from the file window focuses the tree", " e<C-w>l e", [OPEN, 1, [2, 0]]],
      ["<leader>e in the tree closes it", " e e", [[[0, 80, "a.md"]], 1, [0, 0]]],
      [":Explorer opens the tree", ":Explorer<CR>", [OPEN, 1, [2, 0]]],
      [":Explorer twice closes it", ":Explorer<CR>:Explorer<CR>", [[[0, 80, "a.md"]], 1, [0, 0]]],
      ["q closes the tree", " eq", [[[0, 80, "a.md"]], 1, [0, 0]]],
      [":q in the tree closes only the tree", " e:q<CR>", [[[0, 80, "a.md"]], 1, [0, 0]]],
      ["Ctrl-W l and h move out of the tree and back", " e<C-w>l", [OPEN, 2, [0, 0]]],
      ["Ctrl-W h returns to the tree", " e<C-w>l<C-w>h", [OPEN, 1, [2, 0]]],
      ["Ctrl-W Ctrl-L leaves the tree", " e<C-w><C-l>", [OPEN, 2, [0, 0]]],
      ["Ctrl-W Ctrl-H returns to the tree", " e<C-w><C-l><C-w><C-h>", [OPEN, 1, [2, 0]]],
      ["a count before Ctrl-W Ctrl-W picks the tree from the file window", " e<C-w><C-l>1<C-w><C-w>", [OPEN, 1, [2, 0]]],
      ["Ctrl-W = leaves the tree's width alone", " e<C-w>l<C-w>v<C-w>=", [[[0, 30, "explorer"], [31, 24, "a.md"], [56, 24, "a.md"]], 2, [0, 0]]],
      ["j and k fall through to the normal keymap", " eggj", [OPEN, 1, [1, 0]]],
      ["G falls through too", " eG", [OPEN, 1, [3, 0]]]
    ]) do |keys|
      h = session(keys)
      [shape(h), h.window_index, h.cursor]
    end

    # The window commands into and out of the tree with a pause after
    # <C-w> ("|"), where the tree's own h and l must not run instead:
    # rows are [label, keys, [windows, current window, cursor, tree]].
    t.table([
      ["Ctrl-W, a pause, and l leave the tree", " e<C-w>|l", [OPEN, 2, [0, 0], TREE]],
      ["Ctrl-W, a pause, and h return to the tree", " e<C-w>|l<C-w>|h", [OPEN, 1, [2, 0], TREE]],
      ["Ctrl-W w leaves the tree", " e<C-w>w", [OPEN, 2, [0, 0], TREE]],
      ["Ctrl-W w twice cycles back to the tree", " e<C-w>w<C-w>|w", [OPEN, 1, [2, 0], TREE]],
      ["Ctrl-W W leaves the tree backwards, wrapping", " e<C-w>|W", [OPEN, 2, [0, 0], TREE]],
      ["Ctrl-W p goes back to the file window", " e<C-w>l<C-w>h<C-w>|p", [OPEN, 2, [0, 0], TREE]],
      ["Ctrl-W p from the file window returns to the tree", " e<C-w>|l<C-w>|p", [OPEN, 1, [2, 0], TREE]],
      ["a pause after the leader still opens the tree", " |e", [OPEN, 1, [2, 0], TREE]],
      ["Ctrl-W, a pause, and Ctrl-L leave the tree", " e<C-w>|<C-l>", [OPEN, 2, [0, 0], TREE]],
      ["Ctrl-W, a pause, and Ctrl-H return to the tree", " e<C-w>|<C-l><C-w>|<C-h>", [OPEN, 1, [2, 0], TREE]],
      ["Ctrl-W Ctrl-W leaves the tree", " e<C-w><C-w>", [OPEN, 2, [0, 0], TREE]],
      ["Ctrl-W Ctrl-W twice cycles back to the tree", " e<C-w><C-w><C-w>|<C-w>", [OPEN, 1, [2, 0], TREE]],
      ["Ctrl-W Ctrl-P goes back to the file window", " e<C-w><C-l><C-w><C-h><C-w>|<C-p>", [OPEN, 2, [0, 0], TREE]],
      ["Ctrl-W Ctrl-P from the file window returns to the tree", " e<C-w>|<C-l><C-w>|<C-p>", [OPEN, 1, [2, 0], TREE]]
    ]) do |keys|
      h = slow_session(keys.to_s)
      [shape(h), h.window_index, h.cursor, tree_lines(h)]
    end

    h = session(" e")
    t.assert_equal(TREE, tree_lines(h), "the directories, then the files, the current file marked")
    t.assert_equal(["explorer", "30"], [h.status_row[11, 8], h.plugins.option("explorer", "width")], "the status bar shows the tree's title and the width option is 30")
    h.type("<C-w>l:q<CR>")
    t.assert_equal(true, h.quit?, "quitting the last file window ends the editor with the tree open")

    # Buffer tabs beside the tree, under option.gt buffers. Scenario "Quit
    # beside the explorer closes the buffer tab": started on no file, as
    # `carat .`, a file opened as a tab from the tree, another opened as a
    # tab from the tree, :q.
    h = Carat::Doubles::EditorHarness.new(files: disk, config: config_with("ascii", ""), rows: 24, cols: 80, plugins: Carat::Plugins::Registry.all)
    h.type(" eGkt")
    t.assert_equal([["a.md"], 1, false], [file_paths(h), h.tab_count, h.row(0).include?("[No Name]")], "a file opened as a tab from the tree takes the startup buffer's place")
    h.type(" ejt")
    t.assert_equal([["a.md", "b.rb"], 1, "b.rb"], [file_paths(h), h.tab_count, h.buffer.path.to_s], "a second file opened as a tab from the tree is a second buffer tab")
    h.type(":q<CR>")
    t.assert_equal([false, ["a.md"], 1, [[0, 30, "explorer"], [31, 49, "a.md"]]], [h.quit?, file_paths(h), h.tab_count, shape(h)], "Quit beside the explorer closes the buffer tab")
    h = session(":e b.rb<CR> e<C-w>l:q<CR>")
    t.assert_equal([false, ["a.md"], [[0, 30, "explorer"], [31, 49, "a.md"]]], [h.quit?, file_paths(h), shape(h)], ":q beside the tree closes the buffer tab and the tree stays")
    # Scenario "Delete beside the explorer keeps every file window".
    h = session(":e b.rb<CR>:b 1<CR> e<C-w>l:tabe a.md<CR>:bd<CR>")
    t.assert_equal([2, "b.rb", false], [h.tab_count, h.buffer.path, h.buffer_paths.include?("a.md")], "Delete beside the explorer keeps every file window: the tab page stays, showing b.rb")
    h.type(":tabfir<CR>")
    t.assert_equal([[0, 30, "explorer"], [31, 49, "b.rb"]], shape(h), "and the first tab page keeps the tree and its file window, showing b.rb")
    # Scenario "Delete the last buffer beside the explorer".
    h = session(" e:bd 1<CR>")
    t.assert_equal([[""], 2, ""], [file_paths(h), h.state.tab.layout.leaf_count, h.message], "Delete the last buffer beside the explorer: the file window shows a new empty buffer")
    h.type(" e")
    t.assert_equal([1, "", ""], [h.state.tab.layout.leaf_count, h.buffer.path.to_s, h.message], "and the tree then closes without E444")
    # Scenario "Delete under tab pages keeps the last file window beside the explorer".
    h = editor_on("a.md", config_with("ascii", "option.gt tabpages\n"))
    h.type(":e b.rb<CR>:b 1<CR> e<C-w>l:bd<CR>")
    t.assert_equal([[[0, 30, "explorer"], [31, 49, "b.rb"]], ["b.rb"]], [shape(h), file_paths(h)], "Delete under tab pages keeps the last file window beside the explorer")
    # Scenario "The explorer toggle in a lone tree opens a file window".
    h = session(" e:only<CR> e")
    t.assert_equal([[[0, 80, "a.md"]], "a.md", ""], [shape(h), h.buffer.path.to_s, h.message], "The explorer toggle in a lone tree opens a file window")

    # The configuration: the right side, and disabled.
    config = config_with("ascii", "plugin.explorer.side right\n")
    h = editor_on("a.md", config)
    h.type(" e")
    t.assert_equal([[[0, 49, "a.md"], [50, 30, "explorer"]], 2], [shape(h), h.window_index], "the side option puts the tree at the right")
    config = config_with("ascii", "plugin.explorer.enabled false\n")
    h = editor_on("a.md", config)
    h.type(" e:Explorer<CR>")
    t.assert_equal([1, "E492: Not an editor command: Explorer"], [h.window_count, h.message], "a disabled explorer opens nothing")
    config = config_with("ascii", "plugin.explorer.show_hidden true\n")
    h = editor_on("a.md", config)
    h.type(" e")
    t.assert_equal(" . .env", tree_lines(h)[2], "show_hidden lists dot files but not ignored names")

    # Follow: the current file is revealed and marked.
    h = editor_on("lib/deep/x.rb", config_with("ascii", ""))
    h.type(" e")
    t.assert_equal([[" > docs", " - lib", "   - deep", "|    r x.rb", " m a.md", " r b.rb"], [3, 0]], [tree_lines(h), h.cursor], "the directories above the current file are expanded on open and the cursor is on it")
    h = session(" e<C-w>l:e docs/guide.md<CR>")
    t.assert_equal([" - docs", "|  m guide.md", " > lib", " m a.md", " r b.rb"], tree_lines(h), "the tree follows another file")
    h.type(":e b.rb<CR>")
    t.assert_equal("|r b.rb", tree_lines(h)[4], "and the next one")
    h = session(" e<C-w>l:e lib/deep/x.rb<CR><C-w>hggjh<C-w>l:ExplorerFind<CR>")
    t.assert_equal([1, [3, 0], "   - deep"], [h.window_index, h.cursor, tree_lines(h)[2]], ":ExplorerFind reveals the current file, focuses the tree, and puts the cursor on it")
    h = session(":ExplorerFind<CR>")
    t.assert_equal([1, [2, 0], 2], [h.window_index, h.cursor, h.window_count], ":ExplorerFind opens a closed tree")

    # The scenarios of the explorer's requirements are proven by the tables
    # of this file:
    # Revealed on open: the follow rows above.
    # Enter toggles a directory, Expand and collapse with o: the directory table.
    # Only the tree is left, Parent of a collapsed directory: the opening and directory tables.
    # Create a file, Create a directory, Prompt cancelled, Name taken: the create table.
    # Rename an open file, Separator refused: the rename rows.
    # Movement falls through: j and G in the first table.
    # Opening files and directories: rows are [label, keys, [windows, current
    # window, tab pages, current buffer, message]].
    t.table([
      ["Enter opens the file in the editing window", " ej<CR>", [[[0, 30, "explorer"], [31, 49, "b.rb"]], 2, 1, "b.rb", "\"b.rb\" 1L, 7B"]],
      ["l opens it too", " ejl", [[[0, 30, "explorer"], [31, 49, "b.rb"]], 2, 1, "b.rb", "\"b.rb\" 1L, 7B"]],
      ["o on a file opens it too", " ejo", [[[0, 30, "explorer"], [31, 49, "b.rb"]], 2, 1, "b.rb", "\"b.rb\" 1L, 7B"]],
      ["Enter on a file in an expanded directory opens it", " egg<CR>j<CR>", [[[0, 30, "explorer"], [31, 49, "docs/guide.md"]], 2, 1, "docs/guide.md", "\"docs/guide.md\" 1L, 6B"]],
      ["Enter on a file in a nested directory opens it", " eggjlj<CR>j<CR>", [[[0, 30, "explorer"], [31, 49, "lib/deep/x.rb"]], 2, 1, "lib/deep/x.rb", "\"lib/deep/x.rb\" 1L, 2B"]],
      ["s opens it in a horizontal split", " ejs", [[[0, 30, "explorer"], [31, 49, "b.rb"], [31, 49, "a.md"]], 2, 1, "b.rb", "\"b.rb\" 1L, 7B"]],
      ["v opens it in a vertical split", " ejv", [[[0, 30, "explorer"], [31, 24, "b.rb"], [56, 24, "a.md"]], 2, 1, "b.rb", "\"b.rb\" 1L, 7B"]],
      ["t opens it as a buffer tab in the editing window", " ejt", [[[0, 30, "explorer"], [31, 49, "b.rb"]], 2, 1, "b.rb", "\"b.rb\" 1L, 7B"]],
      ["s on a directory does nothing", " eggs", [OPEN, 1, 1, "explorer", ""]],
      ["with only the tree left the file gets a new window", " e<C-w>l<C-w>cj<CR>", [[[0, 30, "explorer"], [31, 49, "b.rb"]], 2, 1, "b.rb", "\"b.rb\" 1L, 7B"]]
    ]) do |keys|
      h = session(keys)
      name = h.buffer.display_name
      [shape(h), h.window_index, h.tab_count, name.nil? ? "" : name, h.message]
    end
    h = session(" e<C-w>l<C-w>v<C-w>l1<C-w>wj<CR>")
    t.assert_equal([3, "b.rb", "a.md"], [h.window_index, h.state.tab.layout.window_at(h.state.tab.layout.leaves[2]).buffer.path, h.state.tab.layout.window_at(h.state.tab.layout.leaves[1]).buffer.path], "Enter opens in the window used before the tree")
    h = session(" e<C-w>l<C-w>cj<CR>")
    t.assert_equal([true, false], [h.state.tab.layout.window_at(h.state.tab.layout.leaves[0]).fixed_width, h.state.window.fixed_width], "the new tree is fixed-width and the file window is not")

    # t follows the top row. Scenario "t opens a buffer tab".
    # Scenario "Open as a tab under buffer tabs".
    h = session(" ejt")
    t.assert_equal([1, true, true, "b.rb", ["a.md", "b.rb"]], [h.tab_count, h.row(0).include?("a.md"), h.row(0).include?("b.rb"), h.buffer.path.to_s, file_paths(h)], "t opens a buffer tab: one tab page, the row shows a.md and b.rb, b.rb current")
    h.type("gT")
    t.assert_equal([[[0, 30, "explorer"], [31, 49, "a.md"]], 2, "a.md"], [shape(h), h.window_index, h.buffer.path.to_s], "and gT then shows a.md in the file window, the tree kept")
    # Scenario "t on a listed file shows its tab".
    h = session(":e b.rb<CR> ekt")
    t.assert_equal([[[0, 30, "explorer"], [31, 49, "a.md"]], ["a.md", "b.rb"], 1], [shape(h), file_paths(h), h.tab_count], "t on a listed file shows its tab")
    # Scenarios "Tab page" and "Open as a tab under tab pages".
    h = editor_on("a.md", config_with("ascii", "option.gt tabpages\n"))
    h.type(" ejt")
    t.assert_equal([2, 2, 1, "b.rb"], [h.tab_count, h.tab_index, h.window_count, h.buffer.path.to_s], "Tab page: under option.gt tabpages t opens tab page 2")

    # Buffer switches from the tree act on the file window: rows are
    # [label, keys, [windows, current window, current buffer, tab pages]].
    # Scenarios "gt from the explorer moves the file window's buffer tab",
    # "gT from the explorer moves the file window's buffer tab", and
    # ":bn and :bp from the explorer switch the file window".
    t.table([
      ["gt from the explorer moves the file window's buffer tab", ":e b.rb<CR>:b 1<CR> egt", [[[0, 30, "explorer"], [31, 49, "b.rb"]], 2, "b.rb", 1]],
      ["gT from the explorer moves the file window's buffer tab", ":e b.rb<CR>:b 1<CR> egT", [[[0, 30, "explorer"], [31, 49, "b.rb"]], 2, "b.rb", 1]],
      [":bn from the explorer switches the file window", ":e b.rb<CR>:b 1<CR> e:bn<CR>", [[[0, 30, "explorer"], [31, 49, "b.rb"]], 2, "b.rb", 1]],
      [":bp from the explorer switches the file window", ":e b.rb<CR>:b 1<CR> e:bn<CR><C-w>h:bp<CR>", [[[0, 30, "explorer"], [31, 49, "a.md"]], 2, "a.md", 1]],
      [":b N from the explorer switches the file window", ":e b.rb<CR>:b 1<CR> e:b 2<CR>", [[[0, 30, "explorer"], [31, 49, "b.rb"]], 2, "b.rb", 1]],
      ["a refused switch keeps the focus in the explorer", ":set nohidden<CR>:e b.rb<CR>:b 1<CR>x e:bn<CR>", [[[0, 30, "explorer"], [31, 49, "a.md"]], 1, "", 1]]
    ]) do |keys|
      h = session(keys)
      [shape(h), h.window_index, h.buffer.path.to_s, h.tab_count]
    end
    h = session(":set nohidden<CR>:e b.rb<CR>:b 1<CR>x e:bn<CR>")
    t.assert_equal("E37: No write since last change (add ! to override)", h.message, "the refusal is E37")
    # Scenario "A switch from a lone side window is refused".
    h = session(" e:only<CR>:bn<CR>")
    t.assert_equal([1, "explorer", "No file window to show the buffer in"], [h.window_count, h.buffer.display_name.to_s, h.message], "A switch from a lone side window is refused")

    # Directories: rows are [label, keys, [tree lines, cursor]].
    t.table([
      ["Enter expands a directory", " egg<CR>", [DOCS, [0, 0]]],
      ["l expands it too", " eggl", [DOCS, [0, 0]]],
      ["Enter closes an expanded directory", " egg<CR><CR>", [TREE, [0, 0]]],
      ["Enter closes a directory l expanded", " eggl<CR>", [TREE, [0, 0]]],
      ["l leaves an expanded directory expanded", " eggll", [DOCS, [0, 0]]],
      ["l leaves a directory Enter expanded expanded", " egg<CR>l", [DOCS, [0, 0]]],
      ["o expands a directory", " eggo", [DOCS, [0, 0]]],
      ["o toggles it closed again", " eggoo", [TREE, [0, 0]]],
      ["o closes a directory Enter expanded", " egg<CR>o", [TREE, [0, 0]]],
      ["h collapses an expanded directory", " egglh", [TREE, [0, 0]]],
      ["h collapses a directory Enter expanded", " egg<CR>h", [TREE, [0, 0]]],
      ["h on a collapsed top-level directory does nothing", " eggh", [TREE, [0, 0]]],
      ["Enter expands a nested directory", " eggjlj<CR>", [DEEP, [2, 0]]],
      ["Enter closes a nested directory", " eggjlj<CR><CR>", [LIB, [2, 0]]],
      ["l leaves a nested directory expanded", " eggjljll", [DEEP, [2, 0]]],
      ["o toggles a nested directory", " eggjljoo", [LIB, [2, 0]]],
      ["h collapses an expanded nested directory", " eggjlj<CR>h", [LIB, [2, 0]]],
      ["h on a collapsed nested directory goes to its parent", " eggjljh", [LIB, [1, 0]]],
      ["Enter expands a directory in the tree reached through Ctrl-W", " e<C-w>l<C-w>hgg<CR>", [DOCS, [0, 0]]],
      ["Enter closes it there", " e<C-w>l<C-w>hgg<CR><CR>", [TREE, [0, 0]]],
      ["l leaves it expanded there", " e<C-w>l<C-w>hggll", [DOCS, [0, 0]]],
      ["o toggles it there", " e<C-w>l<C-w>hggoo", [TREE, [0, 0]]],
      ["h collapses it there", " e<C-w>l<C-w>hgg<CR>h", [TREE, [0, 0]]],
      ["Enter toggles in the tree reached through Ctrl-W w", " e<C-w>w<C-w>wggjlj<CR><CR>", [LIB, [2, 0]]],
      ["h on a file goes to its parent", " eggljh", [DOCS, [0, 0]]],
      ["h on a top-level entry does nothing", " eh", [TREE, [2, 0]]],
      ["H shows hidden files but not ignored ones", " eH", [[" > docs", " > lib", " . .env", "|m a.md", " r b.rb"], [2, 0]]],
      ["H again hides them", " eHH", [TREE, [2, 0]]],
      ["- moves the root up and keeps the old root expanded", " e-", [[" - proj", "   > docs", "   > lib", "|  m a.md", "   r b.rb"], [0, 0]]],
      ["C makes the directory under the cursor the root", " eggC", [[" m guide.md"], [0, 0]]],
      ["C on a file makes its directory the root", " eC", [TREE, [0, 0]]]
    ]) do |keys|
      h = session(keys)
      [tree_lines(h), h.cursor]
    end

    h = session(" e")
    h.files.put("z.rb", "")
    h.type("R")
    t.assert_equal(" r z.rb", tree_lines(h)[4], "R lists the directories again")
    h.type("?")
    t.assert_equal("<CR>/o toggle", h.message[0, 13], "? shows the keys in the message row")

    # Create: rows are [label, keys, [tree lines, cursor, message, mode]].
    t.table([
      ["a on a top-level file creates a file in the root", " ea" + "new.rb<CR>", [[" > docs", " > lib", "|m a.md", " r b.rb", " r new.rb"], [4, 0], "Created new.rb", :normal]],
      ["a trailing slash creates a directory", " ea" + "pkg/<CR>", [[" > docs", " > lib", " > pkg", "|m a.md", " r b.rb"], [2, 0], "Created pkg", :normal]],
      ["a on a directory creates inside it", " egga" + "n.md<CR>", [[" - docs", "   m guide.md", "   m n.md", " > lib", "|m a.md", " r b.rb"], [2, 0], "Created docs/n.md", :normal]],
      ["a on a file creates next to it", " ea" + "c.c<CR>", [[" > docs", " > lib", "|m a.md", " r b.rb", " c c.c"], [4, 0], "Created c.c", :normal]],
      ["Escape cancels", " ea" + "x<Esc>", [TREE, [2, 0], "", :normal]],
      ["an empty name creates nothing", " ea<CR>", [TREE, [2, 0], "", :normal]],
      ["an existing name is refused", " ea" + "b.rb<CR>", [TREE, [2, 0], "Already exists: b.rb", :normal]],
      ["a name leaving the root is refused", " ea" + "../x.rb<CR>", [TREE, [2, 0], "Outside the tree root: /home/ada/x.rb", :normal]]
    ]) do |keys|
      h = session(keys)
      [tree_lines(h), h.cursor, h.message, h.mode]
    end
    h = session(" ea")
    t.assert_equal("Create in proj/: ", h.message_row.rstrip + " ", "the prompt names the directory")
    # A tree with no entry has no row under the cursor: a creates in the root.
    h = editor_on("a.md", config_with("ascii", "plugin.explorer.ignore a.md b.rb docs lib\n"))
    h.type(" e")
    t.assert_equal([[" Empty folder  a add"], -1], [tree_lines(h).reject { |line| line.empty? }, h.buffer.marked_row], "an empty tree lists one sentence and marks no row")
    h.type("rd")
    t.assert_equal([:normal, ""], [h.mode, h.message], "r and d with no entry under the cursor do nothing")
    h.type("a" + "x.rb<CR>")
    t.assert_equal([true, "Created x.rb"], [h.files.exist?("x.rb"), h.message], "a with no entry under the cursor creates in the root")
    h = session(" ea" + "pkg/<CR>")
    t.assert_equal([true, nil], [h.files.directory?("pkg"), h.files.get("pkg")], "the directory exists on disk and no file was made")
    h = session(" ea" + "b.rb<CR>")
    t.assert_equal(true, h.state.message_error, "a refusal is an error")
    h = editor_on("a.md", config_with("ascii", ""))
    h.files.mkdir("/srv")
    h.files.mkdir("out")
    h.files.link_to("out", "/srv")
    h.type(" ea" + "out/x.rb<CR>")
    t.assert_equal(["Outside the tree root: out/x.rb", true, false], [h.message, h.state.message_error, h.files.exist?("out/x.rb")], "a name below a link leading out of the root is refused")

    # Rename.
    h = session(" ej<CR><C-w>hr")
    t.assert_equal("Rename to: b.rb", h.message_row.rstrip, "the prompt starts with the current name")
    h.type("<BS><BS><BS><BS>c.rb<CR>")
    t.assert_equal([nil, "puts 1\n", ["a.md", "", "c.rb"], "Renamed b.rb to c.rb"], [h.files.get("b.rb"), h.files.get("c.rb"), h.buffer_paths, h.message], "a rename changes the disk and the open buffer follows")
    t.assert_equal(["|r c.rb", [3, 0]], [tree_lines(h)[3], h.cursor], "the tree lists the new name, still marked, with the cursor on it")
    h = session(" er<BS><BS><BS><BS>x/y.md<CR>")
    t.assert_equal(["Name contains a path separator: x/y.md", "alpha\n"], [h.message, h.files.get("a.md")], "a separator is refused")
    h = session(" eggr")
    t.assert_equal("Rename to: docs", h.message_row.rstrip, "the first row is an entry of the root, which has no row of its own to rename")
    h = session(" er<Esc>")
    t.assert_equal(["", "alpha\n"], [h.message, h.files.get("a.md")], "Escape renames nothing")

    # Delete.
    h = session(" ejd")
    t.assert_equal("Delete b.rb? (y/n): ", h.message_row.rstrip + " ", "the confirmation names the entry")
    h.type("y<CR>")
    t.assert_equal([false, [" > lib", "|m a.md"], "Deleted b.rb"], [h.files.exist?("b.rb"), tree_lines(h)[1, 2], h.message], "yes deletes the file")
    t.assert_equal(3, tree_lines(h).length, "and it is no longer listed")
    t.table([
      ["n declines", " ejd" + "n<CR>", [true, "Delete cancelled"]],
      ["Escape declines", " ejd<Esc>", [true, "Delete cancelled"]],
      ["YES confirms", " ejd" + "YES<CR>", [false, "Deleted b.rb"]]
    ]) do |keys|
      h = session(keys)
      [h.files.exist?("b.rb"), h.message]
    end
    h = session(" eggd" + "y<CR>")
    t.assert_equal([true, "Directory not empty: docs", true], [h.files.exist?("docs/guide.md"), h.message, h.state.message_error], "a directory with entries is refused")
    h = session(" ed" + "y<CR>")
    t.assert_equal([false, ["a.md", ""], true], [h.files.exist?("a.md"), h.buffer_paths, h.assembly.buffers.buffer_at(0).modified?], "deleting the open file keeps its buffer, modified")
    h.type("<C-w>l:q<CR>")
    t.assert_equal([false, "E37: No write since last change (add ! to override)"], [h.quit?, h.message], "and :q asks for a write")
    h = session(" eggd")
    t.assert_equal("Delete docs? (y/n): ", h.message_row.rstrip + " ", "the first row is an entry of the root, never the root")

    # The tree window in every icon set, as the presenter draws it, under
    # the left slot's header on row 0.
    t.table([
      ["ascii", "ascii", [" > docs", " > lib", "|m a.md", " r b.rb"]],
      ["unicode", "unicode", [" ▸ docs", " ▸ lib", "▎¶ a.md", " ◊ b.rb"]],
      ["nerd", "nerd", [" \u{F07B} docs", " \u{F07B} lib", "\u{258E}\u{E73E} a.md", " \u{E791} b.rb"]]
    ]) do |set|
      h = editor_on("a.md", config_with(set.to_s, ""))
      h.type(" e")
      rows = []
      i = 1
      while i < 5
        rows << h.row(i)[0, 30].rstrip
        i += 1
      end
      rows
    end
    # Scenarios "A Ruby file and a directory" and "Syntax on again": icons
    # in their file type's color, through the tree's own syntax.
    h = editor_on("a.md", config_with("unicode", ""))
    h.type(" e")
    t.assert_equal([H::ICON_FOLDER, H::ICON_FOLDER, H::ICON_RUBY], [H.base(h.frame.hl_at(1, 1)), H.base(h.frame.hl_at(2, 1)), H.base(h.frame.hl_at(4, 1))], "each icon is drawn in its file type's group, right after the marker column")
    t.assert_equal([H::NORMAL, H::NORMAL, H::NORMAL], [H.base(h.frame.hl_at(4, 0)), H.base(h.frame.hl_at(4, 2)), H.base(h.frame.hl_at(4, 3))], "the rest of the line keeps the normal group")
    h.type(":set syntax?<CR>")
    t.assert_equal("  syntax=explorer", h.message, "the tree buffer takes the explorer's filetype")
    h.type(":syntax off<CR>")
    t.assert_equal(H::NORMAL, H.base(h.frame.hl_at(4, 1)), ":syntax off draws the icons plain")
    h.type(":syntax on<CR>")
    t.assert_equal(H::ICON_RUBY, H.base(h.frame.hl_at(4, 1)), ":syntax on colors them again")

    # Scenario "The tree starts at the root's entries": the first row under
    # the tab row's head is the first entry, not the project's name.
    h = editor_on("a.md", config_with("unicode", ""))
    h.type(" e")
    t.assert_equal([" proj", " ▸ docs"], [h.row(0)[0, 30].rstrip, h.row(1)[0, 30].rstrip], "the tree starts at the root's entries: the first tree row is the first directory, the head above it names the project")
    t.assert_equal(["▸ docs", "▸ lib"], [tree_lines(h)[0].strip, tree_lines(h)[1].strip], "no line of the tree repeats the root")

    # Scenario "The current row is a full-width highlight": the cursor's row
    # is PmenuLabelSel across the tree window with the bar in
    # PmenuMarkSel, the others stay on the panel.
    t.assert_equal(["▎", H::POPUP_MENU_MARK_SELECTED, H::POPUP_MENU_LABEL_SELECTED, H::POPUP_MENU_LABEL_SELECTED, H::NORMAL, H::NORMAL], [h.row(3)[0, 1], H.base(h.frame.hl_at(3, 0)), H.base(h.frame.hl_at(3, 10)), H.base(h.frame.hl_at(3, 29)), H.base(h.frame.hl_at(4, 10)), H.base(h.frame.hl_at(2, 29))], "the current row is a full-width highlight with the bar in its first cell, the other rows are not")
    t.assert_equal([H::SIDEBAR_LAYER + H::POPUP_MENU_LABEL_SELECTED, H::SIDEBAR_LAYER + H::POPUP_MENU_LABEL_SELECTED, H::NORMAL], [h.frame.hl_at(3, 29), h.frame.hl_at(3, 30), H.base(h.frame.hl_at(3, 31))], "the highlight keeps the sidebar's layer and runs over the edge cell, then ends")
    h.type("<C-w>l:e b.rb<CR>")
    t.assert_equal([" ", " ", H::SIDEBAR_LAYER + H::SIDEBAR_PROJECT, H::SIDEBAR_LAYER], [h.row(3)[0, 1], h.row(4)[0, 1], h.frame.hl_at(4, 3), h.frame.hl_at(3, 3)], "The current file's bright name follows the file that becomes current, with no bar while the tree is out of focus")
    h.type("<C-w>h")
    t.assert_equal(["▎", H::POPUP_MENU_MARK_SELECTED, H::POPUP_MENU_LABEL_SELECTED, H::SIDEBAR_LAYER + H::SIDEBAR_PROJECT], [h.row(3)[0, 1], H.base(h.frame.hl_at(3, 0)), H.base(h.frame.hl_at(3, 10)), h.frame.hl_at(4, 3)], "and the cursor's row takes the bar and the fill with the tree focused, the current file keeping its bright name")

    h = editor_on("a.md", config_with("ascii", ""))
    h.type(" e")
    t.assert_equal([" ", H::SIDEBAR_LAYER, ""], [h.row(0)[30, 1], h.frame.hl_at(0, 30), h.row(6)[0, 1]], "the tree has no line numbers and no separator glyph at its right, a blank cell of its darker layer, and no tilde under its rows")
    t.assert_equal([" proj", H::SIDEBAR_LAYER + H::SIDEBAR_PROJECT, H::SIDEBAR_LAYER, " > docs"], [h.row(0)[0, 30].rstrip, h.frame.hl_at(0, 1), h.frame.hl_at(0, 12), h.row(1)[0, 30].rstrip], "the left slot's one view has no explorer title: its first row reads the project, the tree starts under it at the root's first entry")

    # Names with a space or a bar open as named, never parsed as an ex
    # command line.
    h = session(" e")
    h.files.put("my notes.md", "spaced\n")
    h.files.put("a|b.md", "barred\n")
    h.type("R")
    t.assert_equal([" m a|b.md", " m my notes.md"], [tree_lines(h)[3], tree_lines(h)[5]], "the tree lists both names")
    h.type("6Gs")
    t.assert_equal([3, "my notes.md", ["spaced"]], [h.window_count, h.buffer.path, h.lines], "s opens a name with a space in a split")
    # Scenario "A name with a bar in a tab page".
    h = editor_on("a.md", config_with("ascii", "option.gt tabpages\n"))
    h.type(" e")
    h.files.put("a|b.md", "barred\n")
    h.type("R4Gt")
    t.assert_equal([2, "a|b.md", ["barred"]], [h.tab_count, h.buffer.path, h.lines], "t opens a name with a bar in a tab page")
    h = session(" e")
    h.files.put("my notes.md", "spaced\n")
    h.type("R5Gv")
    t.assert_equal([3, "my notes.md", ["spaced"]], [h.window_count, h.buffer.path, h.lines], "v opens a name with a space in a vertical split")

    # Names that are not UTF-8 are listed with one replacement cell per
    # illegal byte, the explorer stays enabled, and they open.
    h = session(" e")
    h.files.put("caf\xE9.md", "latin\n")
    h.files.put("\xF4\x90\x80\x80.md", "beyond\n")
    h.type("R")
    listed = tree_lines(h)
    t.assert_true(listed.include?(" m caf\xE9.md") && listed.include?(" m \xF4\x90\x80\x80.md"), "the tree lists names that are not UTF-8 as they are")
    drawn = h.screen.join("\n")
    t.assert_true(drawn.include?("m caf\u{FFFD}.md") && drawn.include?("m \u{FFFD}\u{FFFD}\u{FFFD}\u{FFFD}.md"), "the screen shows each illegal byte as one replacement character")
    t.assert_true(h.plugins.enabled?("explorer"), "the explorer stays enabled after listing them")
    h.files.put("CAFE.md", "upper\n")
    h.type("R")
    folded = tree_lines(h)
    t.assert_true(folded.index(" m CAFE.md").to_i < folded.index(" m caf\xE9.md").to_i, "a name with an illegal byte sorts by its name over the ASCII letters")
    listed = folded
    row = listed.index(" m \xF4\x90\x80\x80.md").to_i
    h.type("#{row + 1}G<CR>")
    t.assert_equal(["\xF4\x90\x80\x80.md", ["beyond"]], [h.buffer.path, h.lines], "Enter opens a name that is not UTF-8")
    t.assert_true(h.status_row.include?("\u{FFFD}\u{FFFD}\u{FFFD}\u{FFFD}.md"), "the status line names the opened file with one replacement character per illegal byte")

    t.finish
  end
end

EditorExplorerTest.main if __FILE__ == $0
