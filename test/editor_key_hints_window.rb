require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The core action hints.window (key-hints, requirement "A window's own keys
# show in the dock on question mark"): it opens the key hints dock, docked at
# the bottom with its bottom border on rows - 3, over the root of the focused
# buffer's own keymap in normal mode, titled on the left with the surface
# (the panel's `containers`, the log tab's container name), with `Esc close`
# in its border and no back; each key is right-aligned in the widest key of
# its column, the columns floor((cols - 4) / n) cells from col 3 (n = 4, 3
# under 100 columns); the next key closes the dock and runs; a buffer with
# no keymap of its own opens none. A user binds it here with a line of the
# user file, since a project file may not bind it; the panel's and the log
# tab's own `?` are the next task's.
module EditorKeyHintsWindowTest
  ID = "0123456789ab"
  BIND = "keymap.normal <leader>? hints.window\n"

  # An editor of rows by cols over plugin.rb with the containers plugin and
  # two containers, the panel open when the surface is "panel", else the first
  # container's logs open in their tab with three lines.
  #: (Integer, Integer, String) -> Carat::Doubles::EditorHarness
  def self.opened(rows, cols, surface)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    config = Carat::Doubles::FixedConfig.with_user(BIND)
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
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

  # Whether a dock shows.
  #: (Carat::Doubles::EditorHarness) -> bool
  def self.showing?(h)
    h.state.tab.floats.count > 0
  end

  # A part of the topmost float: its title when part is "title", its footer
  # when "footer", else its lines joined by a newline; "" when none shows.
  #: (Carat::Doubles::EditorHarness, String) -> String
  def self.dock(h, part)
    floats = h.state.tab.floats
    return "" if floats.count == 0
    float = floats.at(floats.count - 1)
    return float.spec.title.to_s if part == "title"
    return float.footer.to_s if part == "footer"
    float.window.buffer.lines.join("\n")
  end

  # The lines of the topmost float, none when none shows.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.lines_of(h)
    dock(h, "lines").split("\n")
  end

  # The screen row of the dock's top border, -1 when no row holds one.
  #: (Carat::Doubles::EditorHarness, Integer) -> Integer
  def self.top_row(h, rows)
    r = rows - 4
    while r > 0
      return r if h.row(r)[1].to_s == "╭"
      r -= 1
    end
    -1
  end

  # The cell of a dock line at column c of slot cells.
  #: (String, Integer, Integer) -> String
  def self.cell(line, slot, c)
    line[c * slot, slot].to_s
  end

  # The screen columns of the first key of each column of the dock, from
  # the leftmost cell any row has in it, joined by a comma.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> String
  def self.starts(h, slot, count)
    lines = lines_of(h)
    out = ""
    c = 0
    while c < count
      least = 9999
      r = 0
      while r < lines.length
        text = cell(lines[r], slot, c)
        if !text.strip.empty?
          at = text.length - text.lstrip.length
          least = at if at < least
        end
        r += 1
      end
      unless least == 9999
        out += "," unless out.empty?
        out += (3 + c * slot + least).to_s
      end
      c += 1
    end
    out
  end

  # Whether every key of each column ends at the same column, the widest
  # key's: the first word of each cell, right-aligned.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> bool
  def self.aligned?(h, slot, count)
    lines = lines_of(h)
    c = 0
    while c < count
      seen = -1
      r = 0
      while r < lines.length
        text = cell(lines[r], slot, c)
        if !text.strip.empty?
          word = text.strip.split(" ")[0].to_s
          stop = text.index(word).to_i + word.length
          seen = stop if seen < 0
          return false if stop != seen
        end
        r += 1
      end
      c += 1
    end
    true
  end

  # How many entries the dock lists: its non-blank cells.
  #: (Carat::Doubles::EditorHarness, Integer, Integer) -> Integer
  def self.entries(h, slot, count)
    lines = lines_of(h)
    total = 0
    r = 0
    while r < lines.length
      c = 0
      while c < count
        total += 1 unless cell(lines[r], slot, c).strip.empty?
        c += 1
      end
      r += 1
    end
    total
  end

  # The shape of the dock opened by ` ?` in the surface at rows by cols:
  # its title, its footer, its top and bottom border rows, the columns
  # where its keys start, whether they are aligned, and its entries.
  #: (Integer, Integer, String) -> String
  def self.shape(rows, cols, surface)
    h = opened(rows, cols, surface)
    h.type(" ?")
    count = cols < 100 ? 3 : 4
    slot = (cols - 4) / count
    bottom = h.row(rows - 3)
    "#{dock(h, "title")}|#{dock(h, "footer")}|#{top_row(h, rows)}-#{rows - 3}|#{bottom[1]}#{bottom[cols - 2]}|#{starts(h, slot, count)}|#{aligned?(h, slot, count)}|#{entries(h, slot, count)}"
  end

  # One row of the table of shapes: the label, the surface, the size, and
  # the shape the dock has there.
  #: (Carat::Testing, String, String, Integer, Integer, String) -> void
  def self.check(t, label, surface, rows, cols, want)
    t.assert_equal(want, shape(rows, cols, surface), label)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_key_hints_window")

    # Scenario "The panel's keys show in the dock": ` ?` over the panel opens
    # the dock titled containers, its bottom border on rows - 3 from col 1 to
    # cols - 2, `Esc close` in it, the keys right-aligned in their columns,
    # which start at 3, 32, 61, 90 at 120x36 (3, 28, 53 under 100 columns).
    # Scenario "The log tab's keys show in the dock": the same over the log
    # tab, titled with the container's name. Each input is the surface, the
    # rows, and the columns.
    check(t, "the panel at 80x24", "panel", 24, 80, "containers|Esc close|17-21|╰╯|3,28,53|true|8")
    check(t, "the panel at 120x36", "panel", 36, 120, "containers|Esc close|30-33|╰╯|3,32,61,90|true|8")
    check(t, "the panel at 160x48", "panel", 48, 160, "containers|Esc close|42-45|╰╯|3,42,81,120|true|8")
    check(t, "the log tab at 80x24", "logs", 24, 80, "shop-api-1|Esc close|15-21|╰╯|3,28,53|true|13")
    check(t, "the log tab at 120x36", "logs", 36, 120, "shop-api-1|Esc close|28-33|╰╯|3,32,61,90|true|13")
    check(t, "the log tab at 160x48", "logs", 48, 160, "shop-api-1|Esc close|40-45|╰╯|3,42,81,120|true|13")

    # The dock has no back in its border, and its top border carries the
    # surface's name on the left.
    h = opened(36, 120, "logs")
    h.type(" ?")
    t.assert_equal(true, h.row(top_row(h, 36)).include?("╭ shop-api-1 "), "the top border names the log tab")
    t.assert_equal(false, h.row(33).include?("back"), "the bottom border has no back at the root")

    # The next key closes the dock and runs: G goes to the last row of the
    # log, ` ?` then Esc closes it with nothing else done.
    h = opened(36, 120, "logs")
    h.type("gg")
    h.type(" ?")
    t.assert_equal(true, showing?(h), "the dock shows before the next key")
    h.type("G")
    t.assert_equal(false, showing?(h), "G closes the dock")
    t.assert_equal(2, h.cursor[0], "G runs, on the last row")
    h.type("gg")
    h.type(" ?")
    h.type("<Esc>")
    t.assert_equal(false, showing?(h), "Esc closes the dock")
    t.assert_equal(0, h.cursor[0], "Esc does nothing else")

    # In the panel the next key runs as well: s starts the container of the
    # cursor's row.
    h = opened(36, 120, "panel")
    h.type(" ?")
    h.type("s")
    h.wait
    t.assert_equal(false, showing?(h), "s closes the dock")
    t.assert_equal(true, h.containers.calls.include?("start #{ID}"), "s starts the container of the cursor's row")

    # A buffer with no keymap of its own has no keys to list: no dock, and
    # the message says so.
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.with_user(BIND), rows: 36, cols: 120, plugins: [])
    h.open("plugin.rb")
    h.type(" ?")
    t.assert_equal(false, showing?(h), "a file buffer opens no dock")
    t.assert_equal("No keys of its own here", h.message, "the message says it has no keys")

    # The action's handler is HintsHandler, nested in the palette's handler,
    # the other discovery handler, so no file is new.
    t.assert_equal(true, h.assembly.actions.find("hints.window").is_a?(Carat::UseCases::PaletteHandler::HintsHandler), "hints.window is the HintsHandler nested in PaletteHandler")

    t.finish
  end
end

EditorKeyHintsWindowTest.main if __FILE__ == $0
