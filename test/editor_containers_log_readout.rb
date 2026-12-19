require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The filter readout of a container's log tab (containers, requirement "The
# head row shows the filter"): after the state, `&` dim, the text, two cells,
# the lines shown over the lines kept dim, then the follow state; the keys
# at the right are `Esc clear  n N match  ⏎ open  ? keys` while a filter is on and
# `& filter  / search  ]e error  ⏎ open  ? keys` while none is, the hints that do not fit
# dropping from the left, `? keys` last.
module EditorContainersLogReadoutTest
  ID = "0123456789ab"
  REQUEST_ID = "0b7e4d19-3a2c"

  # An editor of the size over the containers plugin with the logs of one
  # container open in a tab and 35 lines, 11 of them (the multiples of 3
  # below 33) holding the request id.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.opened(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    i = 0
    while i < 35
      h.containers.push_line(ID, i % 3 == 0 && i < 33 ? "INFO #{REQUEST_ID} request #{i}" : "INFO request #{i}")
      i += 1
    end
    h.wait
    h
  end

  # The same, filtered by the request id's first eight digits, the cursor
  # moved up a row so the follow is paused, and three lines more arrived.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.filtered(rows, cols)
    h = opened(rows, cols)
    h.type("&0b7e4d19<CR>")
    h.wait
    h.type("k")
    i = 0
    while i < 3
      h.containers.push_line(ID, "INFO later #{i}")
      i += 1
    end
    h.wait
    h
  end

  # The text of row 1 with its keys right-aligned to cols - 2, the free
  # last column trimmed.
  #: (String, String, Integer) -> String
  def self.head_text(left, keys, cols)
    left + " " * (cols - 1 - left.length - keys.length) + keys
  end

  # The highlight of the cell of row 1 at the column, less the Sidebar
  # layer the head lifts every cell by.
  #: (Carat::Doubles::EditorHarness, Integer) -> Integer
  def self.tone(h, col)
    h.frame.cell(1, col).hl - Carat::Domain::Highlight::SIDEBAR_LAYER
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_readout")
    hl = Carat::Domain::Highlight
    left = " shop-api-1  running  & 0b7e4d19  11/38  paused · 3 new"

    # Scenario "The head row shows the filter": the readout after the state,
    # then the follow state, and the keys of a filter at the right, at every
    # size, the hints dropping from the left where the row is short.
    t.table([
      ["80x24 drops the first two hints", [24, 80], head_text(left, "⏎ open  ? keys", 80)],
      ["120x36 holds the four hints", [36, 120], head_text(left, "Esc clear  n N match  ⏎ open  ? keys", 120)],
      ["160x48 holds the four hints", [48, 160], head_text(left, "Esc clear  n N match  ⏎ open  ? keys", 160)]
    ]) do |size|
      filtered(size[0].to_i, size[1].to_i).row(1)
    end

    # The tones at 120x36: `&` dim at col 22, the text in the text colour on
    # cols 24 to 31, the counts dim on cols 34 to 38, the follow state dim at
    # col 41, and the keys of the filter.
    h = filtered(36, 120)
    t.assert_equal(["&", "0", "1", "p", "E", "n"], [h.frame.cell(1, 22).char, h.frame.cell(1, 24).char, h.frame.cell(1, 34).char, h.frame.cell(1, 41).char, h.frame.cell(1, 83).char, h.frame.cell(1, 94).char], "the readout stands at cols 22, 24, and 34, the follow state at 41, and the keys at 83")
    t.assert_equal([hl::SIDEBAR_BRANCH, hl::SIDEBAR_PROJECT, hl::SIDEBAR_PROJECT, hl::SIDEBAR_BRANCH, hl::SIDEBAR_BRANCH, hl::SIDEBAR_BRANCH], [tone(h, 22), tone(h, 24), tone(h, 31), tone(h, 34), tone(h, 38), tone(h, 41)], "the & is dim, the text in the text colour, the counts dim")
    t.assert_equal([hl::SIDEBAR_PROJECT, hl::SIDEBAR_BRANCH, hl::SIDEBAR_PROJECT, hl::SIDEBAR_BRANCH, hl::SIDEBAR_PROJECT, hl::SIDEBAR_BRANCH, hl::SIDEBAR_PROJECT, hl::SIDEBAR_BRANCH], [tone(h, 83), tone(h, 87), tone(h, 94), tone(h, 98), tone(h, 105), tone(h, 107), tone(h, 113), tone(h, 115)], "a key of the filter is in the text colour and its label dim")

    # Scenario "The head row shows the filter": the counts follow a line that
    # arrives, shown or hidden.
    h.containers.push_line(ID, "INFO #{REQUEST_ID} again")
    h.containers.push_line(ID, "INFO another")
    h.wait
    t.assert_equal(true, h.row(1).start_with?(" shop-api-1  running  & 0b7e4d19  12/40  paused · 5 new"), "a line shown and a line hidden are counted")

    # Without a filter the head holds no readout and the keys name the filter
    # first, at every size.
    t.table([
      ["80x24", [24, 80], head_text(" shop-api-1  running  following", "& filter  / search  ]e error  ⏎ open  ? keys", 80)],
      ["120x36", [36, 120], head_text(" shop-api-1  running  following", "& filter  / search  ]e error  ⏎ open  ? keys", 120)],
      ["160x48", [48, 160], head_text(" shop-api-1  running  following", "& filter  / search  ]e error  ⏎ open  ? keys", 160)]
    ]) do |size|
      opened(size[0].to_i, size[1].to_i).row(1)
    end

    t.finish
  end
end

EditorContainersLogReadoutTest.main if __FILE__ == $0
