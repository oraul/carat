require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module EditorWindowsTest
  D = Carat::Domain
  E36 = "E36: Not enough room"
  E37 = "E37: No write since last change (add ! to override)"
  E444 = "E444: Cannot close last window"

  # An editor on "a.txt" (three lines) with "b.txt" and "c.txt" on disk.
  # The windows show no winbar, as in Neovim, whose winbar is empty by
  # default, so the rectangles are Neovim's; test/editor_breadcrumbs.rb
  # covers the winbars.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.editor(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    files.put("b.txt", "zz\n")
    files.put("c.txt", "cc\n")
    h = Carat::Doubles::EditorHarness.default(files, rows, cols)
    h.state.options.breadcrumbs = "never"
    h.open("a.txt")
    h
  end

  # A 24 by 80 editor after typing keys.
  #: (untyped) -> Carat::Doubles::EditorHarness # a table value is mixed
  def self.session(keys)
    h = editor(24, 80)
    h.type(keys)
    h
  end

  # The window count, the current window's number, and every window's
  # [row, col, text rows, columns] in layout order.
  #: (Carat::Doubles::EditorHarness) -> Array[untyped] # the rows read are mixed
  def self.shape(h)
    out = []
    all = h.windows
    i = 0
    while i < all.length
      out << all[i][0, 4]
      i += 1
    end
    [h.window_count, h.window_index, out]
  end

  # The paths shown by the windows in layout order.
  #: (Carat::Doubles::EditorHarness) -> Array[untyped] # the rows read are mixed
  def self.paths(h)
    out = []
    all = h.windows
    i = 0
    while i < all.length
      out << Carat::Json.element(all[i], 4)
      i += 1
    end
    out
  end

  # The same editor with "e.txt" holding text opened in its window, after
  # typing keys.
  #: (String, String) -> Carat::Doubles::EditorHarness
  def self.session_on(text, keys)
    h = editor(24, 80)
    h.files.put("e.txt", text)
    h.open("e.txt")
    h.type(keys)
    h
  end

  # Each window's cursor [row, col] in layout order.
  #: (Carat::Doubles::EditorHarness) -> Array[untyped] # the rows read are mixed
  def self.cursors(h)
    out = []
    h.windows.each { |w| out << [Carat::Json.element(w, 5), Carat::Json.element(w, 6)] }
    out
  end

  # A 24 by 80 editor after typing keys in which each "|" lets more
  # than timeoutlen pass with no key, as a person pausing would.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.slow_session(keys)
    h = editor(24, 80)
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

  ONE = [[0, 0, 22, 80]]
  STACKED = [[0, 0, 11, 80], [12, 0, 10, 80]]
  BESIDE = [[0, 0, 22, 40], [0, 41, 22, 39]]
  # Beside the left window, the right one split with one text row on top.
  NESTED = [[0, 0, 22, 40], [0, 41, 1, 39], [2, 41, 20, 39]]
  # The same with a second file listed, under the buffer tabs row.
  TABBED_STACKED = [[1, 0, 11, 80], [13, 0, 9, 80]]
  TABBED_BESIDE = [[1, 0, 21, 40], [1, 41, 21, 39]]

  # The sizes the split rows are checked at: [rows, cols, the row where a
  # window split in two stacks the lower window's winbar, the lower
  # window's text rows with winbars, the column where a window split
  # beside another stops].
  SPLIT_SIZES = [[24, 80, 11, 10, 40], [36, 120, 17, 16, 60], [48, 160, 23, 22, 80]]

  # An editor on "a.txt" and "b.txt" in rows by cols, with the breadcrumbs
  # mode "always" (a winbar over every window) or "never", after typing
  # keys.
  #: (Integer, Integer, String, String) -> Carat::Doubles::EditorHarness
  def self.split_editor(rows, cols, crumbs, keys)
    h = editor(rows, cols)
    h.state.options.breadcrumbs = crumbs
    h.type(keys)
    h
  end

  #: (String) -> String
  def self.unsaved(name)
    "E37: No write since last change\nE162: No write since last change for buffer \"#{name}\""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_windows")

    # Splitting, moving, cycling, closing: rows are [label, keys, [count, current, rectangles]].
    t.table([
      ["Ctrl-W s splits with the new window above", "<C-w>s", [2, 1, STACKED]],
      [":sp splits", ":sp<CR>", [2, 1, STACKED]],
      [":split splits", ":split<CR>", [2, 1, STACKED]],
      ["a count sets the new window's rows", "5<C-w>s", [2, 1, [[0, 0, 5, 80], [6, 0, 16, 80]]]],
      ["Ctrl-W v splits with the new window left", "<C-w>v", [2, 1, BESIDE]],
      [":vs splits vertically", ":vs<CR>", [2, 1, BESIDE]],
      [":vsplit splits vertically", ":vsplit<CR>", [2, 1, BESIDE]],
      ["a count sets the new window's columns", "30<C-w>v", [2, 1, [[0, 0, 22, 30], [0, 31, 22, 49]]]],
      ["Ctrl-W j moves down", "<C-w>s<C-w>j", [2, 2, STACKED]],
      ["Ctrl-W k moves back up", "<C-w>s<C-w>j<C-w>k", [2, 1, STACKED]],
      ["Ctrl-W k with nothing above stays", "<C-w>s<C-w>k", [2, 1, STACKED]],
      ["Ctrl-W l moves right", "<C-w>v<C-w>l", [2, 2, BESIDE]],
      ["Ctrl-W h moves back left", "<C-w>v<C-w>l<C-w>h", [2, 1, BESIDE]],
      ["Ctrl-W l with nothing to the right stays", "<C-w>v<C-w>l<C-w>l", [2, 2, BESIDE]],
      ["a count moves several windows and stops at the edge", "<C-w>s<C-w>s5<C-w>j", [3, 3, [[0, 0, 5, 80], [6, 0, 5, 80], [12, 0, 10, 80]]]],
      ["Ctrl-W l picks the neighbour by layout rectangles: on the first row, the upper right window", "<C-w>v<C-w>l1<C-w>s<C-w>h<C-w>l", [3, 2, NESTED]],
      ["Ctrl-W l picks the neighbour by layout rectangles: lower on the screen, the lower right window", "<C-w>v<C-w>l1<C-w>s<C-w>hjj<C-w>l", [3, 3, NESTED]],
      ["Ctrl-W h from a right window whose rectangle abuts the left one goes there", "<C-w>v<C-w>l1<C-w>s<C-w>j<C-w>h", [3, 1, NESTED]],
      ["Ctrl-W w goes to the next window", "<C-w>s<C-w>w", [2, 2, STACKED]],
      ["Ctrl-W w wraps to the first", "<C-w>s<C-w>w<C-w>w", [2, 1, STACKED]],
      ["Ctrl-W W wraps to the last", "<C-w>s<C-w>W", [2, 2, STACKED]],
      ["Ctrl-W W goes to the previous window", "<C-w>s<C-w>W<C-w>W", [2, 1, STACKED]],
      ["a count before Ctrl-W w picks that window", "<C-w>s<C-w>s3<C-w>w", [3, 3, [[0, 0, 5, 80], [6, 0, 5, 80], [12, 0, 10, 80]]]],
      ["a count past the last window picks the last", "<C-w>s<C-w>s9<C-w>W", [3, 3, [[0, 0, 5, 80], [6, 0, 5, 80], [12, 0, 10, 80]]]],
      ["a count before Ctrl-W W picks that window too", "<C-w>s<C-w>s2<C-w>W", [3, 2, [[0, 0, 5, 80], [6, 0, 5, 80], [12, 0, 10, 80]]]],
      ["Ctrl-W p returns to the previous window", "<C-w>s<C-w>j<C-w>p", [2, 1, STACKED]],
      ["Ctrl-W p again goes forward", "<C-w>s<C-w>j<C-w>p<C-w>p", [2, 2, STACKED]],
      ["Ctrl-W p after the previous window closed stays", "<C-w>s<C-w>j<C-w>o<C-w>p", [1, 1, ONE]],
      ["Ctrl-W p after :only closed the previous window stays", "<C-w>s<C-w>j:only<CR><C-w>p", [1, 1, ONE]],
      ["Ctrl-W p after Ctrl-W o closed two windows stays", "<C-w>s<C-w>s<C-w>j<C-w>j<C-w>o<C-w>p", [1, 1, ONE]],
      ["Ctrl-W c closes the window", "<C-w>s<C-w>c", [1, 1, ONE]],
      [":close closes the window", "<C-w>s:close<CR>", [1, 1, ONE]],
      [":clo closes the window", ":sp<CR>:clo<CR>", [1, 1, ONE]],
      ["Ctrl-W c on the last window stays", "<C-w>c", [1, 1, ONE]],
      ["a count before Ctrl-W c closes that window", "<C-w>s<C-w>s3<C-w>c", [2, 1, [[0, 0, 5, 80], [6, 0, 16, 80]]]],
      ["closing the bottom window gives its rows to the one above", "<C-w>s<C-w>j<C-w>c", [1, 1, ONE]],
      ["Ctrl-W o keeps only the current window", "<C-w>s<C-w>s<C-w>o", [1, 1, ONE]],
      [":only keeps only the current window", "<C-w>v:only<CR>", [1, 1, ONE]],
      [":on keeps only the current window", "<C-w>v<C-w>l:on<CR>", [1, 1, ONE]],
      ["Ctrl-W = equalizes rows", "5<C-w>s<C-w>=", [2, 1, STACKED]],
      ["Ctrl-W = equalizes columns", "30<C-w>v<C-w>=", [2, 1, BESIDE]],
      ["Ctrl-W q closes one of two windows", "<C-w>s<C-w>q", [1, 1, ONE]],
      ["a count before Ctrl-W q quits that window", "<C-w>s<C-w>s3<C-w>q", [2, 1, [[0, 0, 5, 80], [6, 0, 16, 80]]]],
      [":q closes one of two windows", "<C-w>v:q<CR>", [1, 1, ONE]],
      [":new splits with an empty buffer", ":new<CR>", [2, 1, TABBED_STACKED]],
      [":vnew splits vertically with an empty buffer", ":vnew<CR>", [2, 1, TABBED_BESIDE]],
      [":vne splits vertically with an empty buffer", ":vne<CR>", [2, 1, TABBED_BESIDE]],
      [":sp file splits and shows the file", ":sp b.txt<CR>", [2, 1, TABBED_STACKED]],
      ["nested splits", "<C-w>v<C-w>l<C-w>s", [3, 2, [[0, 0, 22, 40], [0, 41, 11, 39], [12, 41, 10, 39]]]],
      ["Ctrl-W Ctrl-S splits as Ctrl-W s", "<C-w><C-s>", [2, 1, STACKED]],
      ["a count before Ctrl-W Ctrl-S sets the new window's rows", "5<C-w><C-s>", [2, 1, [[0, 0, 5, 80], [6, 0, 16, 80]]]],
      ["Ctrl-W Ctrl-V splits as Ctrl-W v", "<C-w><C-v>", [2, 1, BESIDE]],
      ["a count before Ctrl-W Ctrl-V sets the new window's columns", "30<C-w><C-v>", [2, 1, [[0, 0, 22, 30], [0, 31, 22, 49]]]],
      ["Ctrl-W Ctrl-J moves down", "<C-w>s<C-w><C-j>", [2, 2, STACKED]],
      ["Ctrl-W Ctrl-K moves back up", "<C-w>s<C-w><C-j><C-w><C-k>", [2, 1, STACKED]],
      ["Ctrl-W Ctrl-L moves right", "<C-w>v<C-w><C-l>", [2, 2, BESIDE]],
      ["Ctrl-W Ctrl-H moves back left", "<C-w>v<C-w><C-l><C-w><C-h>", [2, 1, BESIDE]],
      ["a count before Ctrl-W Ctrl-J moves several windows and stops at the edge", "<C-w>s<C-w>s5<C-w><C-j>", [3, 3, [[0, 0, 5, 80], [6, 0, 5, 80], [12, 0, 10, 80]]]],
      ["a count before Ctrl-W Ctrl-K moves several windows up", "<C-w>s<C-w>s5<C-w>j2<C-w><C-k>", [3, 1, [[0, 0, 5, 80], [6, 0, 5, 80], [12, 0, 10, 80]]]],
      ["Ctrl-W Ctrl-W goes to the next window", "<C-w>s<C-w><C-w>", [2, 2, STACKED]],
      ["Ctrl-W Ctrl-W wraps to the first", "<C-w>s<C-w><C-w><C-w><C-w>", [2, 1, STACKED]],
      ["a count before Ctrl-W Ctrl-W picks that window", "<C-w>s<C-w>s3<C-w><C-w>", [3, 3, [[0, 0, 5, 80], [6, 0, 5, 80], [12, 0, 10, 80]]]],
      ["Ctrl-W Ctrl-P returns to the previous window", "<C-w>s<C-w>j<C-w><C-p>", [2, 1, STACKED]],
      ["Ctrl-W Ctrl-O keeps only the current window", "<C-w>s<C-w>s<C-w><C-o>", [1, 1, ONE]],
      ["Ctrl-W Ctrl-Q closes one of two windows", "<C-w>s<C-w><C-q>", [1, 1, ONE]],
      ["a count before Ctrl-W Ctrl-Q quits that window", "<C-w>s<C-w>s3<C-w><C-q>", [2, 1, [[0, 0, 5, 80], [6, 0, 16, 80]]]],
      ["Ctrl-W Ctrl-C changes nothing", "<C-w>s<C-w><C-c>", [2, 1, STACKED]],
      ["Ctrl-W Ctrl-C drops the count typed before it", "<C-w>s<C-w>s3<C-w><C-c><C-w>w", [3, 2, [[0, 0, 5, 80], [6, 0, 5, 80], [12, 0, 10, 80]]]]
    ]) do |keys|
      shape(session(keys))
    end

    # <C-w> waits for its second key past timeoutlen: rows are [label,
    # keys with "|" for a pause, [count, current, rectangles, cursor]].
    t.table([
      ["Ctrl-W, a pause, and l move right without moving the cursor", "<C-w>v<C-w>|l", [2, 2, BESIDE, [0, 0]]],
      ["Ctrl-W, a pause, and h move back left", "<C-w>v<C-w>|l<C-w>|h", [2, 1, BESIDE, [0, 0]]],
      ["Ctrl-W, a pause, and j move down", "<C-w>s<C-w>|j", [2, 2, STACKED, [0, 0]]],
      ["Ctrl-W, a pause, and k move back up", "<C-w>s<C-w>|j<C-w>|k", [2, 1, STACKED, [0, 0]]],
      ["Ctrl-W, a pause, and w go to the next window", "<C-w>s<C-w>|w", [2, 2, STACKED, [0, 0]]],
      ["Ctrl-W, a pause, and W go to the previous window", "<C-w>s<C-w>|W", [2, 2, STACKED, [0, 0]]],
      ["Ctrl-W, a pause, and p return to the previous window", "<C-w>s<C-w>|j<C-w>|p", [2, 1, STACKED, [0, 0]]],
      ["a pause after the split itself changes nothing", "<C-w>s|<C-w>j", [2, 2, STACKED, [0, 0]]],
      ["Ctrl-W, a pause, and Ctrl-J move down", "<C-w>s<C-w>|<C-j>", [2, 2, STACKED, [0, 0]]],
      ["Ctrl-W, a pause, and Ctrl-L move right", "<C-w>v<C-w>|<C-l>", [2, 2, BESIDE, [0, 0]]],
      ["Ctrl-W, a pause, and Ctrl-W go to the next window", "<C-w>s<C-w>|<C-w>", [2, 2, STACKED, [0, 0]]],
      ["j after Ctrl-W Ctrl-C moves the cursor in the same window", "<C-w>s<C-w><C-c>j", [2, 1, STACKED, [1, 0]]]
    ]) do |keys|
      h = slow_session(keys.to_s)
      shape(h) + [h.cursor]
    end

    # Messages: rows are [label, [rows, cols, keys], message].
    t.cases([
      ["two text rows cannot be split", [4, 80, "<C-w>s"], E36],
      ["three text rows can", [5, 80, "<C-w>s"], ""],
      ["nine columns cannot be split with the gutter", [10, 9, "<C-w>v"], E36],
      ["fourteen columns cannot", [10, 14, "<C-w>v"], E36],
      ["fifteen columns can", [10, 15, "<C-w>v"], ""],
      [":sp reports E36 too", [4, 80, ":sp<CR>"], E36],
      ["closing the last window reports E444", [24, 80, "<C-w>c"], E444],
      [":close on the last window reports E444", [24, 80, ":close<CR>"], E444],
      ["Ctrl-W o with one window says so", [24, 80, "<C-w>o"], "Already only one window"],
      [":only with one window says so", [24, 80, ":only<CR>"], "Already only one window"],
      ["Ctrl-W o with two windows says nothing", [24, 80, "<C-w>s<C-w>o"], ""],
      [":sp file shows the opened message", [24, 80, ":sp b.txt<CR>"], "\"b.txt\" 1L, 3B"]
    ]) do |input|
      h = editor(input[0].to_i, input[1].to_i)
      h.type(input[2])
      h.message
    end
    h = editor(4, 80)
    h.type("<C-w>s")
    t.assert_equal(1, h.window_count, "E36 leaves one window")
    t.assert_equal(D::Highlight::DIAGNOSTIC_ERROR, h.frame.cell(3, 1).hl, "E36 is shown as an error")

    # Files in the new window: rows are [label, keys, [paths, lines, modified]].
    t.table([
      [":sp file shows the file above", ":sp b.txt<CR>", [["b.txt", "a.txt"], ["zz"], false]],
      [":vs file shows the file left", ":vs c.txt<CR>", [["c.txt", "a.txt"], ["cc"], false]],
      [":new shows an unnamed empty buffer", ":new<CR>", [["", "a.txt"], [""], false]],
      [":vnew shows an unnamed empty buffer", ":vnew<CR>", [["", "a.txt"], [""], false]],
      ["Ctrl-W s shows the same buffer", "<C-w>s", [["a.txt", "a.txt"], ["one", "two", "three"], false]],
      ["the old window keeps its buffer after Ctrl-W j", ":sp b.txt<CR><C-w>j", [["b.txt", "a.txt"], ["one", "two", "three"], false]]
    ]) do |keys|
      h = session(keys)
      [paths(h), h.lines, h.buffer.modified?]
    end

    # Edits are shared between windows on one buffer.
    h = session("<C-w>sx")
    t.assert_equal(["ne", "two", "three"], h.lines, "x deletes in the shared buffer")
    t.assert_equal(["   1  ne", "   1  ne"], [h.row(0), h.row(12)], "both windows show the edit")
    t.assert_equal(["\u2500" * 80, " NORMAL    a.txt ●"], [h.row(11), h.row(22)[0, 18]], "a separator row between the windows and the status bar carries the modified icon")

    # The status bar and the separators.
    h = session("<C-w>s<C-w>jj")
    t.assert_equal("2:1", h.row(22)[-3, 3], "the status bar shows the current window's cursor")
    t.assert_equal([D::Highlight::WINDOW_SEPARATOR, D::Highlight::STATUS_MODE_NORMAL], [h.frame.cell(11, 0).hl, h.frame.cell(22, 0).hl], "the separator row in WinSeparator, the bar's pill in its mode's group")
    t.assert_equal([13, 6], [h.frame.cursor_row, h.frame.cursor_col], "the cursor is in the bottom window")
    h = session("<C-w>v")
    t.assert_equal("│", h.frame.cell(0, 40).char, "a separator column between the windows")
    t.assert_equal(D::Highlight::WINDOW_SEPARATOR, h.frame.cell(0, 40).hl, "the separator uses WinSeparator")
    t.assert_equal("   1  one", h.row(0)[41, 9], "the right window starts after the separator")
    t.assert_equal([" NORMAL    a.txt ", " "], [h.row(22)[0, 17], h.frame.cell(22, 40).char], "one status bar runs under both windows")
    t.assert_equal([0, 6], [h.frame.cursor_row, h.frame.cursor_col], "the cursor is in the left window")
    h.type("<C-w>l")
    t.assert_equal([0, 47], [h.frame.cursor_row, h.frame.cursor_col], "the cursor moves to the right window")

    # Each window has its own cursor and scroll position.
    h = session("<C-w>sj<C-w>jjj")
    t.assert_equal([[1, 0], [2, 0]], [[Carat::Json.element(h.windows[0], 5), Carat::Json.element(h.windows[0], 6)], [Carat::Json.element(h.windows[1], 5), Carat::Json.element(h.windows[1], 6)]], "cursors are independent")
    h.type("<C-w>k")
    t.assert_equal([1, 0], h.cursor, "switching back restores the other cursor")
    lines = +""
    40.times { |i| lines << "line #{i + 1}\n" }
    files = Carat::Doubles::MemoryFiles.new
    files.put("long.txt", lines)
    h = Carat::Doubles::EditorHarness.default(files, 24, 80)
    h.open("long.txt")
    h.state.options.breadcrumbs = "never"
    h.type("<C-w>sG")
    t.assert_equal([39, 0], [Carat::Json.element(h.windows[0], 5), Carat::Json.element(h.windows[1], 5)], "G moves only the top window's cursor")
    t.assert_equal("  40  line 40", h.row(10), "the top window scrolled to the end")
    t.assert_equal("   1  line 1", h.row(12), "the bottom window did not scroll")

    # Fixed width survives equalize and resize.
    h = session("20<C-w>v")
    h.state.window.fixed_width = true
    h.type("<C-w>=")
    t.assert_equal([2, 1, [[0, 0, 22, 20], [0, 21, 22, 59]]], shape(h), "Ctrl-W = leaves a fixed-width window alone")
    h.resize(24, 60)
    t.assert_equal([[0, 0, 22, 20], [0, 21, 22, 39]], shape(h)[2], "a resize leaves a fixed-width window alone")
    h.state.window.fixed_width = false
    h.type("<C-w>=")
    t.assert_equal([[0, 0, 22, 30], [0, 31, 22, 29]], shape(h)[2], "without the flag the columns are shared")

    # Resizing the terminal keeps the layout.
    h = session("<C-w>s")
    h.resize(20, 80)
    t.assert_equal([[0, 0, 11, 80], [12, 0, 6, 80]], shape(h)[2], "the bottom window absorbs the lost rows")
    t.assert_equal("a.txt", h.row(18)[11, 5], "the status bar is on row 18")
    h = session("<C-w>v")
    h.resize(24, 40)
    t.assert_equal([[0, 0, 22, 38], [0, 39, 22, 1]], shape(h)[2], "the right window gives up its columns first, down to one")
    t.assert_equal("│", h.frame.cell(0, 38).char, "the separator moved")
    h.type("<C-w>=")
    t.assert_equal([[0, 0, 22, 20], [0, 21, 22, 19]], shape(h)[2], "equalizing shares the narrower width")

    # Quitting windows.
    h = session("<C-w>s<C-w>q")
    t.assert_equal([1, false], [h.window_count, h.quit?], "Ctrl-W q closes one of two windows")
    h = session("<C-w>q")
    t.assert_equal(true, h.quit?, "Ctrl-W q on the last window quits")
    h = session("<C-w><C-q>")
    t.assert_equal(true, h.quit?, "Ctrl-W Ctrl-Q on the last window quits")
    h = session("x<C-w>q")
    t.assert_equal([false, "✖ " + E37], [h.quit?, h.message_row], "Ctrl-W q on the last window refuses a modified buffer")
    h = session("<C-w>sx:q<CR>")
    t.assert_equal([1, false, true], [h.window_count, h.quit?, h.buffer.modified?], "the other window keeps showing the modified buffer")

    # A modified buffer whose last window closes stays hidden.
    h = session(":sp b.txt<CR>x<C-w>c:qa<CR>")
    t.assert_equal([false, unsaved("b.txt"), ["b.txt"]], [h.quit?, h.message, paths(h)], "the hidden buffer blocks :qa, which shows it")
    t.assert_equal(["a.txt", "b.txt"], h.buffer_paths, "the hidden buffer is still listed")
    h.type(":wa<CR>")
    t.assert_equal(["z\n", "\"b.txt\" 1L, 2B written"], [h.files.get("b.txt"), h.message_row], ":wa writes the hidden buffer")
    t.assert_equal(["a.txt", "b.txt"], h.buffer_paths, "the written hidden buffer stays listed")
    h.type(":qa<CR>")
    t.assert_equal(true, h.quit?, ":qa then ends the editor")
    h = session(":sp b.txt<CR>x<C-w>c:e b.txt<CR>")
    t.assert_equal([["z"], true, "\"b.txt\" 1L, 2B"], [h.lines, h.buffer.modified?, h.message_row], ":e brings the hidden buffer back without reading the file")
    h = session(":sp b.txt<CR><C-w>c")
    t.assert_equal(["a.txt", "b.txt"], h.buffer_paths, "a clean buffer stays listed when its window closes")
    h = session(":sp b.txt<CR>x:q<CR>")
    t.assert_equal([1, "a.txt", false], [h.window_count, h.buffer.path, h.quit?], ":q closes the window and keeps the buffer")
    h.type(":qa<CR>")
    t.assert_equal([false, unsaved("b.txt"), "b.txt"], [h.quit?, h.message, h.buffer.path], "and :qa is refused, showing it")
    h.type(":q<CR>")
    t.assert_equal([false, "✖ " + E37], [h.quit?, h.message_row], ":q on the last window is refused by the modified buffer it shows")
    # Under option.gt buffers :q on the last window closes the buffer tab
    # while another listed file buffer exists; the hidden-buffer refusal
    # of option.gt tabpages is in test/editor_buffers.rb.
    h.type(":b! 1<CR>:q<CR>")
    t.assert_equal([false, "", "b.txt", ["b.txt"]], [h.quit?, h.message, h.buffer.path, h.buffer_paths], ":q on the last window closes the buffer tab and shows the modified hidden buffer")
    h.type(":q<CR>")
    t.assert_equal([false, "✖ " + E37, ["z"]], [h.quit?, h.message_row, h.lines], ":q on the last listed buffer is refused by its changes")
    h.type(":q!<CR>")
    t.assert_equal(true, h.quit?, "a :q! on the last listed buffer quits")
    h = session(":sp b.txt<CR>x<C-w>c<C-w>o")
    t.assert_equal("Already only one window", h.message_row, "Ctrl-W o reports one window")
    h = session("<C-w>s<C-w>s<C-w>jx<C-w>o")
    t.assert_equal([1, true], [h.window_count, h.buffer.modified?], ":only keeps the current window with its buffer")

    # E141 names the buffer by its list position.
    h = session(":new<CR>ix<Esc><C-w>jx:wa<CR>")
    t.assert_equal(["✖ E141: No file name for buffer 2", "ne\ntwo\nthree\n"], [h.message_row, h.files.get("a.txt")], ":wa reports the nameless buffer and writes the others")
    t.assert_equal([true, false], [h.assembly.buffers.buffer_at(1).modified?, h.quit?], "the nameless buffer stays modified")
    h.type(":wqa<CR>")
    t.assert_equal([false, "✖ E141: No file name for buffer 2"], [h.quit?, h.message_row], ":wqa does not quit while a buffer could not be written")

    # Edge cases of the window use cases, which move windows and cursors
    # and read no line's text, so CRLF, multi-byte text, and trailing
    # blanks do not reach them: the last line and an empty buffer.
    h = session("G<C-w>s")
    t.assert_equal([2, [[2, 0], [2, 0]]], [h.window_count, cursors(h)], "a split from the last line keeps the cursor on the last line in both windows")
    h = session("G<C-w>s<C-w>c")
    t.assert_equal([1, [[2, 0]]], [h.window_count, cursors(h)], "Ctrl-W c from the last line leaves the other window on the last line")
    h = session("<C-w>sG<C-w>o")
    t.assert_equal([1, [[2, 0]]], [h.window_count, cursors(h)], "Ctrl-W o keeps the current window on the last line")
    h = session_on("", "<C-w>v")
    t.assert_equal([2, [""], [[0, 0], [0, 0]]], [h.window_count, h.lines, cursors(h)], "a split over an empty buffer shows its one empty line in both windows")
    h.type(":close<CR>")
    t.assert_equal([1, [""], "e.txt", false], [h.window_count, h.lines, h.buffer.path, h.buffer.modified?], ":close over an empty buffer leaves it unmodified in the other window")
    h = session_on("", ":new<CR><C-w>o")
    t.assert_equal([1, [""], ""], [h.window_count, h.lines, h.message], ":new and Ctrl-W o over an empty buffer keep the new empty window")

    # Splits meet with a joint, and the winbar strip has no notch, at 80x24,
    # 120x36, and 160x48.
    # Scenario: A horizontal split draws no rule above the lower winbar
    # Scenario: A rule meeting the separator is a tee
    # Scenario: The split cell on a winbar row is on the winbar's background
    # Scenario: NO_COLOR and 16 colours keep the joint
    SPLIT_SIZES.each do |size|
      rows = size[0].to_i
      cols = size[1].to_i
      edge = size[2]
      text = size[3]
      sep = size[4]
      at = "#{rows}x#{cols}"
      rule = "\u2500" * cols
      split = D::Highlight::WINDOW_SEPARATOR
      strip = D::Highlight::WINDOW_SEPARATOR + D::Highlight::SIDEBAR_LAYER
      h = split_editor(rows, cols, "always", "<C-w>s")
      t.assert_equal([[1, 0, text, cols], [edge + 1, 0, text, cols]], shape(h)[2], "the lower window's winbar is the edge of a horizontal split, so its window gains a code row: #{at}")
      rows_seen = []
      r = 0
      while r < rows
        rows_seen << r if h.row(r) == rule
        r += 1
      end
      t.assert_equal([], rows_seen, "no rule row sits above the lower winbar: #{at}")
      t.assert_equal([" a.txt", D::Highlight::TAB_LINE_NAME, D::Highlight::TAB_LINE], [h.row(0)[0, 6], h.frame.cell(0, 1).hl, h.frame.cell(edge, 1).hl], "the focused winbar's file draws in TabLineName and the other in TabLine: #{at}")
      t.assert_equal([" a.txt", D::Highlight::TAB_LINE_FILL], [h.row(edge)[0, 6], h.frame.cell(edge, 40).hl], "the lower window's winbar runs on the row the rule left: #{at}")
      h = split_editor(rows, cols, "never", "<C-w>v<C-w>s")
      t.assert_equal(["\u2500", "\u2524", split], [h.frame.cell(edge, sep - 1).char, h.frame.cell(edge, sep).char, h.frame.cell(edge, sep).hl], "a rule meeting the separator from the left ends in a right tee, not a plain bar: #{at}")
      h = split_editor(rows, cols, "never", "<C-w>v<C-w>l<C-w>s")
      t.assert_equal(["\u251C", "\u2500"], [h.frame.cell(edge, sep).char, h.frame.cell(edge, sep + 1).char], "a rule meeting the separator from the right starts with a left tee: #{at}")
      h = split_editor(rows, cols, "always", "<C-w>v")
      t.assert_equal(["\u2502", strip, "\u2502", split], [h.frame.cell(0, sep).char, h.frame.cell(0, sep).hl, h.frame.cell(1, sep).char, h.frame.cell(1, sep).hl], "the split cell on a winbar row takes the winbar's background: #{at}")
      h = split_editor(rows, cols, "always", "<C-w>v<C-w>s")
      t.assert_equal(["\u2502", strip, " a.txt"], [h.frame.cell(edge, sep).char, h.frame.cell(edge, sep).hl, h.row(edge)[0, 6]], "the lower left winbar meets the separator on the strip, with no joint: #{at}")
    end
    h = split_editor(24, 80, "never", "<C-w>s<C-w>j<C-w>v")
    t.assert_equal(["\u2500", "\u252C", "\u2500"], [h.frame.cell(11, 39).char, h.frame.cell(11, 40).char, h.frame.cell(11, 41).char], "a separator starting under a rule is a down tee")
    h = split_editor(24, 80, "never", "<C-w>s<C-w>v")
    t.assert_equal(["\u2500", "\u2534", "\u2500"], [h.frame.cell(11, 39).char, h.frame.cell(11, 40).char, h.frame.cell(11, 41).char], "a separator ending on a rule is an up tee")
    h = split_editor(24, 80, "never", "<C-w>v<C-w>s")
    h.assembly.frame_presenter.plain = true
    h.redraw
    t.assert_equal("\u2524", h.frame.cell(11, 40).char, "NO_COLOR keeps the joint glyph")
    h.assembly.frame_presenter.plain = false
    h.assembly.frame_presenter.basic_colors = true
    h.redraw
    t.assert_equal("\u2524", h.frame.cell(11, 40).char, "16 colours keep the joint glyph")

    t.finish
  end
end

EditorWindowsTest.main if __FILE__ == $0
