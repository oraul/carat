require_relative "../carat/test_support"
require_relative "../carat/testing"
require_relative "../carat/plugins/hello/plugin"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module EditorKeyHintsTest
  # A session on a.txt with the default configuration and the project
  # lines, the keys typed, then waits passes with no key.
  #: (untyped, untyped, untyped, untyped) -> Carat::Doubles::EditorHarness # a table value is mixed
  def self.session(project, rows, keys, waits)
    session_on("one\ntwo\nthree\n", project, rows, keys, waits)
  end

  # The same session with a.txt holding text.
  #: (String, untyped, untyped, untyped, untyped) -> Carat::Doubles::EditorHarness # a table value is mixed
  def self.session_on(text, project, rows, keys, waits)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", text.to_s)
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.with(project.to_s), rows: rows.to_i, cols: 80, plugins: [])
    h.open("a.txt")
    h.type(keys.to_s)
    i = 0
    while i < waits.to_i
      h.wait
      i += 1
    end
    h
  end

  # A session on a.txt with the hello plugin and the project lines, the
  # keys typed, then one wait passes with no key.
  #: (String, String) -> Carat::Doubles::EditorHarness
  def self.plugin_session(project, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    config = Carat::Doubles::FixedConfig.with(project.to_s)
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Hello::Plugin.new])
    h.open("a.txt")
    h.type(keys.to_s)
    h.wait
    h
  end

  # The lines of the topmost float, none when no float shows.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.hint_lines(h)
    floats = h.state.tab.floats
    return [] if floats.count == 0
    floats.at(floats.count - 1).window.buffer.lines
  end

  #: (Carat::Doubles::EditorHarness) -> String
  def self.title(h)
    floats = h.state.tab.floats
    return "" if floats.count == 0
    floats.at(floats.count - 1).spec.title
  end

  # Whether the grammar reads keys in the mode.
  #: (untyped) -> bool # a table value is mixed
  def self.reads?(mode)
    Carat::Domain::Mode.grammar?(mode)
  end

  # Whether a line of the hints holds the text.
  #: (Carat::Doubles::EditorHarness, untyped) -> bool # a table value is mixed
  def self.lists?(h, text)
    lines = hint_lines(h)
    want = text.to_s
    i = 0
    while i < lines.length
      return true if lines[i].include?(want)
      i += 1
    end
    false
  end

  # A session of rows by cols on a.txt with the project lines, the keys
  # typed, then one wait passes with no key.
  #: (String, Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.sized_session(project, rows, cols, keys)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.with(project.to_s), rows: rows.to_i, cols: cols.to_i, plugins: [])
    h.open("a.txt")
    h.type(keys.to_s)
    h.wait
    h
  end

  # How many times the text shows in the hint lines.
  #: (Carat::Doubles::EditorHarness, String) -> Integer
  def self.shown(h, text)
    lines = hint_lines(h)
    want = text.to_s
    count = 0
    i = 0
    while i < lines.length
      at = lines[i].index(want)
      while at
        count += 1
        at = lines[i].index(want, at + want.length)
      end
      i += 1
    end
    count
  end

  # The project lines of nine groups under <leader>x, each hint
  # "k  group-k" ten cells wide.
  #: () -> String
  def self.nine_groups
    text = +""
    keys = "abcdefghi"
    i = 0
    while i < keys.length
      k = keys[i].to_s
      text << "keymap.normal <leader>x" + k + "z cursor.up\n"
      text << "keymap.group <leader>x" + k + " group-" + k + "\n"
      i += 1
    end
    text
  end

  # The cells of the float's widest row.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.widest(h)
    lines = hint_lines(h)
    most = 0
    i = 0
    while i < lines.length
      w = Carat::Domain::DisplayWidth.text_width(lines[i].to_s, 0)
      most = w if w > most
      i += 1
    end
    most
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_key_hints")

    # Rows are [label, [project lines, rows, keys, waits, text], [floats,
    # title, whether a hint row holds the text]].
    t.cases([
      ["the leader hints show after the delay", ["", 24, "<Space>", 1, "w  +windows"], [1, "␣ leader", true]],
      ["the leader hints name the quit group", ["", 24, "<Space>", 1, "q  +quit"], [1, "␣ leader", true]],
      ["the leader hints name the docs group", ["", 24, "<Space>", 1, "d  +docs"], [1, "␣ leader", true]],
      ["the leader hints name the files group", ["", 24, "<Space>", 1, "f  +files"], [1, "␣ leader", true]],
      ["the leader hints name the buffers group", ["", 24, "<Space>", 1, "b  +buffers"], [1, "␣ leader", true]],
      ["the leader hints describe the palette", ["", 24, "<Space>", 1, "p  Command palette"], [1, "␣ leader", true]],
      # Scenario "Group hints list actions".
      ["a group lists its actions", ["", 24, "<Space>w", 1, "s  Split window"], [1, "␣w windows", true]],
      ["a group cuts the vertical split to its column and ends in the mark", ["", 24, "<Space>w", 1, "v  Split window vertic…"], [1, "␣w windows", true]],
      # Scenario "Shipped groups": g is goto and the leader's groups are named.
      ["g lists the tab keys, a long one cut to its column", ["", 24, "g", 1, "t  Next buffer tab…"], [1, "g goto", true]],
      ["Ctrl-W names its keys with a caret", ["", 24, "<C-w>", 1, "^S  Split window"], [1, "^W window", true]],
      ["no hint before the delay", ["", 24, "<Space>", 0, "w  +windows"], [0, "", false]],
      ["a user names a group", ["keymap.group <leader>w panes", 24, "<Space>", 1, "w  +panes"], [1, "␣ leader", true]],
      # Scenarios "A group without a name" and "A group of mixed actions".
      ["a prefix without a group is named by its actions", ["keymap.normal <leader>xa cursor.up\nkeymap.normal <leader>xb cursor.down", 24, "<Space>", 1, "x  +cursor"], [1, "␣ leader", true]],
      ["a prefix of mixed actions is a group", ["keymap.normal <leader>xa cursor.up\nkeymap.normal <leader>xb window.split", 24, "<Space>", 1, "x  +group"], [1, "␣ leader", true]],
      ["a delay of 0 shows no hints", ["option.keyhints.delay 0", 24, "<Space>", 3, "w  +windows"], [0, "", false]],
      ["insert mode shows no hints", ["keymap.insert ab <Esc>", 24, "ia", 1, "b"], [0, "", false]]
    ]) do |row|
      h = session(row[0], row[1], row[2], row[3])
      [h.state.tab.floats.count, title(h), lists?(h, row[4])]
    end

    # A remap is read from the user file only, so the key sequence row of
    # "A group of mixed actions" is a user session.
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with_user("keymap.normal <leader>xa :w<CR>\nkeymap.normal <leader>xb cursor.down\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [])
    h.open("a.txt")
    h.type("<Space>")
    h.wait
    t.assert_equal([1, true], [h.state.tab.floats.count, lists?(h, "x  +group")], "a prefix of a key sequence is a group")

    m = Carat::Domain::Mode
    t.assert_equal([true, true, true, true, true, false, false, false], [reads?(m::NORMAL), reads?(m::OPERATOR_PENDING), reads?(m::VISUAL), reads?(m::VISUAL_LINE), reads?(m::VISUAL_BLOCK), reads?(m::INSERT), reads?(m::REPLACE), reads?(m::CMDLINE)], "the grammar reads keys, and the hints show, in normal, operator-pending, and the visual modes only")

    # Scenario "The hints dock above the status bar": on 80 by 24 the
    # area above the message row is rows 0 to 22, so the box ends on row
    # 21, above the status bar's row 22, and spans the screen less the
    # one-cell margin (columns 1 to 78); after a resize to 60 columns it
    # spans columns 1 to 58 again.
    h = session("", 24, "<Space>", 1)
    float = h.state.tab.floats.at(0)
    wide = [float.box_left, float.box_right, float.box_bottom]
    h.resize(24, 60)
    float = h.state.tab.floats.at(0)
    t.assert_equal([[1, 79, 22], [1, 59, 22]], [wide, [float.box_left, float.box_right, float.box_bottom]], "The hints dock across the bottom above the status bar at 80 columns and again at 60")

    h = plugin_session("", "<Space>h")
    t.assert_equal([1, "␣h", true], [h.state.tab.floats.count, title(h), lists?(h, "h  Show a greeting")], "a plugin's binding shows its manifest's description")
    h = plugin_session("plugin.hello.enabled false\n", "<Space>h")
    t.assert_equal(0, h.state.tab.floats.count, "a disabled plugin's prefix shows no hints")

    h = session("", 24, "<Space>", 1)
    h.type("ws")
    t.assert_equal([0, 2], [h.state.tab.floats.count, h.window_count], "a key completes the binding and closes the hints")

    # Scenario "Esc cancels".
    h = session("", 24, "<Space>", 1)
    h.type("<Esc>")
    t.assert_equal([0, false, :normal], [h.state.tab.floats.count, h.assembly.input.pending?, h.mode], "Esc closes the hints and cancels the keys")
    # Edge case: a second Esc with no hints shown closes nothing and
    # leaves the window and the cursor where they were.
    h.type("<Esc>")
    t.assert_equal([0, 1, [0, 0], :normal], [h.state.tab.floats.count, h.window_count, h.cursor, h.mode], "Esc with no hints shown closes nothing")

    # Edge cases: the hints show from the last line and over an empty
    # buffer, and closing them leaves the cursor and the text unchanged.
    h = session("", 24, "G<Space>", 1)
    count = h.state.tab.floats.count
    named = title(h)
    listed = lists?(h, "w  +windows")
    h.type("<Esc>")
    t.assert_equal([1, "␣ leader", true, 0, [2, 0], ["one", "two", "three"]], [count, named, listed, h.state.tab.floats.count, h.cursor, h.lines], "the hints show from the last line and Esc leaves the cursor there")
    h = session_on("", "", 24, "<Space>", 1)
    count = h.state.tab.floats.count
    h.type("<Esc>")
    t.assert_equal([1, 0, [""]], [count, h.state.tab.floats.count, h.lines], "the hints show over an empty buffer and Esc leaves it empty")

    h = session("", 24, "<Space>", 1)
    h.type("w")
    t.assert_equal(0, h.state.tab.floats.count, "the next key closes the hints at once")
    h.wait
    t.assert_equal([1, "␣w windows"], [h.state.tab.floats.count, title(h)], "the next level shows after the delay")

    # Scenario "Ctrl-W in columns".
    h = session("", 12, "<C-w>", 1)
    floats = h.state.tab.floats
    t.assert_equal([1, 74, 7], [floats.count, floats.at(0).window.width, floats.at(0).window.height], "Ctrl-W hints fill several columns of the room")

    # Scenario "A remap of wide characters" (the group name stands for it,
    # a project file reading no remap): a hint of wide or combining
    # characters is cut to its column of 25 cells at 80 (the label to 20
    # less the cell of the mark, a wide character that would pass it
    # dropped); a group name is the text, since a project file reads no
    # remap. The two entries of <leader>x sit side by side, the second
    # column's 12 cells after its start at 25, so the widest row is 37
    # cells whatever the first entry's text. Rows are [label, the group
    # name of <leader>xy, [the widest row's cells, the float's width,
    # floats]].
    t.table([
      ["a group name of fifty wide characters", "あ" * 50, [37, 74, 1]],
      ["a group name of wide characters with combining marks", "あ\u0301" * 50, [37, 74, 1]],
      ["a group name of letters with combining marks is cut to its column", "e\u0301" * 30, [37, 74, 1]]
    ]) do |name|
      h = session("keymap.normal <leader>xya cursor.up\nkeymap.normal <leader>xb cursor.down\nkeymap.group <leader>xy " + name.to_s, 24, "<Space>x", 1)
      [widest(h), h.state.tab.floats.count == 0 ? 0 : h.state.tab.floats.at(0).window.width, h.state.tab.floats.count]
    end

    # Scenario "The key hints use the border columns without an edge": on
    # a 38 by 8 screen the hints have 3 rows of room (the screen less the
    # message row, the margin, and the border) and 32 columns of text
    # under rounded, 34 under none (the screen less the margin and the
    # frame), so nine eleven-cell entries fit 2 columns in both (slots of
    # 17 and 18 cells, the second column at cell 17 or 18, 6 entries
    # shown, three columns of 11 and 12 cells being under 16), the float as
    # wide as the text, and a long group name is cut to its column (a
    # label of 12 or 13 cells ending in the mark).
    # On a 6-column screen rounded leaves no text column (6 less the
    # margin and the frame), so no float opens, and none leaves 2.
    # Rows are [label, [border, project lines, screen columns], [the
    # float's width, the widest row's cells, entries shown]].
    long = "keymap.normal <leader>xya cursor.up\nkeymap.normal <leader>xbz cursor.up\nkeymap.group <leader>xy " + "あ" * 50 + "\nkeymap.group <leader>xb group-b\n"
    t.cases([
      ["rounded fits two columns of eleven-cell hints", ["rounded", nine_groups, "38"], [32, 28, 6]],
      ["none fits two columns of eleven-cell hints", ["none", nine_groups, "38"], [34, 29, 6]],
      ["rounded cuts a long hint to its column", ["rounded", long, "38"], [32, 28, 1]],
      ["none cuts a long hint to its column", ["none", long, "38"], [34, 29, 1]],
      ["rounded opens no hints without a text column", ["rounded", nine_groups, "6"], [0, 0, 0]],
      ["none cuts the hints to one column of a six-column screen", ["none", nine_groups, "6"], [2, 4, 0]]
    ]) do |row|
      h = sized_session("option.winborder " + row[0].to_s + "\n" + row[1].to_s, 8, row[2].to_s.to_i, "<Space>x")
      floats = h.state.tab.floats
      [floats.count == 0 ? 0 : floats.at(0).window.width, widest(h), shown(h, "group-")]
    end

    # Scenario "Four columns with the prefixes in sapphire".
    # Scenario "The footer names the keys that leave".
    # Scenario "The leader is drawn as a space mark".
    # The hints are columns across the dock (three under 100 columns, of
    # 25 cells at 80), the entries running down each column, a prefix's
    # text in PmenuMatch (sapphire) and an action plain, the keys that
    # leave in the border, and the pending keys dim at the right of the
    # command line. Nine entries of eleven cells on 80 columns make 3
    # rows of 3 columns, the entries starting at cells 0, 25, and 50.
    h = sized_session(nine_groups, 24, 80, "<Space>x")
    float = h.state.tab.floats.at(0)
    line = hint_lines(h)[0].to_s
    m = Carat::Domain::Highlight::POPUP_MENU_MATCH
    pad = " " * 14
    t.assert_equal([["a  +group-a" + pad + "d  +group-d" + pad + "g  +group-g", "b  +group-b" + pad + "e  +group-e" + pad + "h  +group-h", "c  +group-c" + pad + "f  +group-f" + pad + "i  +group-i"], [3, 8, m, 28, 8, m, 53, 8, m], "⌫ back  Esc close", 74], [hint_lines(h), float.window.buffer.style_at(0, line).tokens, float.footer, float.window.width], "The hints are three columns at 80 with the prefixes in sapphire and the keys that leave in the border")
    t.assert_equal([true, true, true], [h.row(17).include?("╭ ␣x "), h.row(18).include?("a  +group-a" + pad + "d  +group-d"), h.row(21).include?("⌫ back  Esc close")], "The hints draw above the status bar with the title and the footer in the border")
    t.assert_equal(["␣x", Carat::Domain::Highlight::MESSAGE_DIM, Carat::Domain::Highlight::MESSAGE_DIM], [h.message_row.strip, h.frame.cell(23, 77).hl, h.frame.cell(23, 78).hl], "The pending keys are dim at the right of the command line")
    t.assert_equal(["␣", "x", " "], [h.frame.cell(23, 77).char, h.frame.cell(23, 78).char, h.frame.cell(23, 79).char], "The pending keys end at the last text column, cols - 2, with the last column free")

    h = session("", 24, "<Space>w", 1)
    float = h.state.tab.floats.at(0)
    tokens = 0
    i = 0
    while i < float.window.buffer.line_count
      line = float.window.buffer.line(i)
      list = float.window.buffer.style_at(i, line).tokens
      k = 2
      while k < list.length
        tokens += 1 if list[k] == Carat::Domain::Highlight::POPUP_MENU_MATCH
        k += 3
      end
      i += 1
    end
    t.assert_equal(0, tokens, "A group of actions only has no sapphire")

    # Scenario "Backspace goes back": the last pending key is dropped and
    # the hints of the level above show after the delay; the key that
    # empties the keys ends them and moves nothing.
    h = session("", 24, "<Space>w", 1)
    h.type("<BS>")
    t.assert_equal([[32], 0], [h.assembly.input.pending_keys, h.state.tab.floats.count], "Backspace drops the last pending key and closes the hints at once")
    h.wait
    t.assert_equal([1, "␣ leader"], [h.state.tab.floats.count, title(h)], "The level above shows after the delay")
    h.type("<BS>")
    t.assert_equal([[], 0, [0, 0], :normal], [h.assembly.input.pending_keys, h.state.tab.floats.count, h.cursor, h.mode], "Backspace over the one pending key ends the keys")

    h = session("keymap.normal <leader>x cursor.down\nkeymap.normal <leader>xa cursor.up", 24, "<Space>x", 1)
    t.assert_equal([0, 1], [h.state.tab.floats.count, h.state.window.cursor.row], "a prefix that is also bound shows no hints and timeoutlen resolves it")

    h = session("option.keyhints.delay 20000", 24, "", 0)
    t.assert_equal(".caratrc:1: option.keyhints.delay takes a number from 0 to 10000", h.assembly.config_errors[0].to_s, "a delay out of range is reported")
    t.assert_equal(300, h.state.options.keyhints_delay, "the delay stays the default")

    h = session("keymap.group <leader>w", 24, "", 0)
    t.assert_equal(".caratrc:1: keymap.group takes keys and a name", h.assembly.config_errors[0].to_s, "a group line without a name is reported")

    # Scenario "A disabled plugin's group name is gone".
    # A group name a plugin gave goes with the plugin: remove_owner drops
    # it, a name the configuration gave stays, and a prefix both named
    # keeps the configuration's.
    plugin_groups = Carat::Domain::Keymap.new
    plugin_groups.add_lines(["keymap.group <leader>x extras", "keymap.group <leader>y more", "keymap.normal <leader>xa plugin.probe.go"], " ", "probe")
    plugin_groups.add_lines(["keymap.group <leader>y mine"], " ", "")
    prefix_x = Carat::Domain::KeyNotation.parse("<leader>x", " ").codes
    prefix_y = Carat::Domain::KeyNotation.parse("<leader>y", " ").codes
    before = [plugin_groups.group_of(:normal, prefix_x), plugin_groups.group_of(:normal, prefix_y)]
    plugin_groups.remove_owner("probe")
    t.assert_equal([["extras", "mine"], ["", "mine"]], [before, [plugin_groups.group_of(:normal, prefix_x), plugin_groups.group_of(:normal, prefix_y)]], "removing a plugin drops the group names it gave and keeps the configuration's")

    # The action that opens the dock over the window's own keys is the
    # HintsHandler nested in the palette's handler, the other discovery
    # handler, so no file is new.
    h = session("", 24, "", 0)
    t.assert_equal(true, h.assembly.actions.find("hints.window").is_a?(Carat::UseCases::PaletteHandler::HintsHandler), "hints.window is the HintsHandler nested in PaletteHandler")

    t.finish
  end
end

EditorKeyHintsTest.main if __FILE__ == $0
