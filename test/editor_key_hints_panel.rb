require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/shard_2.rb runs it by name
# with every other test of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The question mark of the panel and of the log tab (key-hints, requirement
# "A window's own keys show in the dock on question mark"): `?` binds
# hints.window in the containers panel's keymap and in the log tab's keys
# (keymap.logs), so the dock opens with no line of the user's, titled with
# the surface, listing the keys of the window with short labels none of
# which a column cuts at 80, 120, or 160 columns; elsewhere `?` stays
# search.backward, and in the log tab `/` then `N` still searches up.
module EditorKeyHintsPanelTest
  ID = "0123456789ab"

  # An editor of rows by cols over plugin.rb with the containers plugin and
  # two containers on the default configuration, the panel open when the
  # surface is "panel", else the first container's logs open in their tab
  # with three lines.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.opened(rows, cols, surface)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.add("0123456789ac", "shop-worker-1", "registry.local/shop/worker:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    return h if surface == "panel"
    h.type("L")
    h.wait
    h.containers.push_line(ID, "one")
    h.containers.push_line(ID, "two")
    h.containers.push_line(ID, "three")
    h.wait
    h
  end

  # The lines of the topmost float, none when none shows.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.lines_of(h)
    floats = h.state.tab.floats
    return [""] if floats.count == 0
    floats.at(floats.count - 1).window.buffer.lines
  end

  # The title of the topmost float, "" when none shows.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.title_of(h)
    floats = h.state.tab.floats
    return "" if floats.count == 0
    floats.at(floats.count - 1).spec.title.to_s
  end

  # The dock's lines joined by a newline.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.text_of(h)
    lines_of(h).join("\n")
  end

  # The entries of the dock, a key and its label each, joined by a comma, in
  # the order of its columns: the cells of a line are slot cells apart, a key
  # and its label separated by two blanks.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> String
  def self.entries(h, slot, count)
    lines = lines_of(h)
    out = ""
    c = 0
    while c < count
      r = 0
      while r < lines.length
        cell = lines[r][c * slot, slot].to_s.strip
        unless cell.empty?
          out += "," unless out.empty?
          out += cell.sub("  ", " ")
        end
        r += 1
      end
      c += 1
    end
    out
  end

  # The columns of the dock at cols, and the cells each takes.
  #: (Integer) -> Integer
  def self.columns(cols)
    cols < 100 ? 3 : 4
  end

  #: (Integer) -> Integer
  def self.slot(cols)
    (cols - 4) / columns(cols)
  end

  # Whether a label of the dock ends in the cut mark.
  #: (Carat::Doubles::EditorHarness) -> bool
  def self.cut?(h)
    text_of(h).include?("…")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_key_hints_panel")

    # Scenario "The panel's keys show in the dock": `?` over the panel opens
    # the dock titled containers with the panel's keys, the plugin's labels
    # short, none cut at any size, and `?` itself not listed.
    panel = "⏎ Open logs,s Start container,x Stop container,r Restart container,R Refresh the list,^D Half page down,^U Half page up,q Close panel"
    [[24, 80], [36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i, "panel")
      h.type("?")
      t.assert_equal("containers", title_of(h), "the panel's dock is titled containers at #{size[1]} columns")
      t.assert_equal(false, cut?(h), "no label of the panel's dock is cut at #{size[1]} columns")
      t.assert_equal(panel, entries(h, slot(size[1].to_i), columns(size[1].to_i)), "the panel's keys and labels at #{size[1]} columns")
    end

    # The next key closes the dock and runs: s starts the container of the
    # row.
    h = opened(36, 120, "panel")
    h.type("?")
    h.type("s")
    h.wait
    t.assert_equal(0, h.state.tab.floats.count, "s closes the panel's dock")
    t.assert_equal(true, h.containers.calls.include?("start #{ID}"), "s then starts the container of the row")

    # Scenario "The log tab's keys show in the dock": `?` over the log tab
    # opens the dock titled with the container's name, with the log keys and
    # their labels.
    logs = "G Follow,/ Search,n Next match,N Previous match,^D Page down,^U Page up,q Close,& Filter,<Esc> Clear,]e Next error,]w Next warning,[e Previous error,[w Previous warning,⏎ Open file:line,gF Open file:line,* Search token,# Search token back,r Restart container,y Copy record"
    [[24, 80], [36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i, "logs")
      h.type("?")
      t.assert_equal("shop-api-1", title_of(h), "the log tab's dock is titled with the container at #{size[1]} columns")
      t.assert_equal(false, cut?(h), "no label of the log tab's dock is cut at #{size[1]} columns")
      t.assert_equal(logs, entries(h, slot(size[1].to_i), columns(size[1].to_i)), "the log tab's keys and labels at #{size[1]} columns")
    end

    # `/` then `N` still searches up in the log tab: from the last row `/o`
    # goes forward round to the first line, `N` back to the second.
    h = opened(36, 120, "logs")
    h.type("G")
    h.type("/o<CR>")
    t.assert_equal(0, h.cursor[0], "/o finds the first line from the last row")
    h.type("N")
    t.assert_equal(1, h.cursor[0], "N searches up, round to the second line")

    # Elsewhere `?` stays search.backward: in a file it reads a pattern.
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\nputs 2\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 36, cols: 120, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.type("G")
    h.type("?puts 1<CR>")
    t.assert_equal(0, h.cursor[0], "? searches backward in a file")
    t.assert_equal(0, h.state.tab.floats.count, "? opens no dock in a file")

    t.finish
  end
end

EditorKeyHintsPanelTest.main if __FILE__ == $0
