require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# What a key costs on a container's log page of 10000 source lines that a
# filter holds (containers, requirement "The record filter keeps whole
# records of the log"; the `logs` scenario of the key benchmark, whose setup
# keys filter the page and which then types j, k, a search, n, & and Esc):
# the keys do none of the page's work again, no rebuild, no change of the
# buffer, no new row array, no task, and allocate little, measured by the
# bytes the heap grows by while no collection runs.
module EditorContainersLogFilterAllocTest
  ID = "0123456789ab"
  KEYS = ["j", "k", "/", "E", "R", "R", "O", "R", "<CR>", "n", "&", "<Esc>"]
  # The most bytes one key may allocate on the page, through the harness,
  # which parses each key's notation and draws a frame of 60 by 200 cells:
  # about 1.7 times the 22000 a key took when the budget was set.
  BYTES_PER_KEY = 38_000

  # An editor at 60x200, the size of the benchmark, over plugin.rb with the
  # containers plugin and one container whose logs are open in a tab and
  # hold the page's 10000 source lines, filtered by ERROR.
  #: () -> Carat::Doubles::EditorHarness
  def self.page
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 60, cols: 200, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    i = 0
    while i < 10_000
      h.containers.push_line(ID, Carat::Doubles::FakeContainers::LogLines.line(i))
      i += 1
    end
    h.wait
    h.type("&ERROR<CR>")
    h.wait
    h
  end

  # The bytes one key allocated on average over typing every key of KEYS
  # again and again for count keys, from a run during which no collection
  # ran, each run started on a heap just collected; -1 when none of five
  # runs was free of one.
  #: (Carat::Doubles::EditorHarness, Integer) -> Integer
  def self.bytes_per_key(h, count)
    tries = 0
    while tries < 5
      GC.start
      cycles = GC.stat("cycle")
      before = GC.stat("bytes")
      done = 0
      while done < count
        h.type(KEYS[done % KEYS.length])
        done += 1
      end
      grown = GC.stat("bytes") - before
      return grown / count if GC.stat("cycle") == cycles
      tries += 1
    end
    -1
  end

  # The line of the file that holds the needle, "" for none.
  #: (String, String) -> String
  def self.line_with(path, needle)
    File.read(path).split("\n").each do |line|
      return line if line.include?(needle)
    end
    ""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_filter_alloc")

    # Scenario "A key on the filtered page does none of the page's work":
    # the keys of KEYS on the page of 10000 source lines held by the filter
    # allocate little and leave the buffer and its rows as they were.
    h = page
    buffer = h.buffer
    lines = buffer.lines
    rows = lines.length
    page = h.assembly.logs.page_of(buffer.id)
    t.assert_equal([10_000, "ERROR", true], [page.source_count, page.filter, rows > 0 && rows < 10_000], "the page holds 10000 source lines and shows the records of ERROR")
    changes = buffer.changes
    sent = h.tasks.submitted
    spent = bytes_per_key(h, 220)
    t.assert_equal([true, true], [spent >= 0, spent < BYTES_PER_KEY], "a key on the filtered page allocates under 38000 bytes")
    t.assert_equal([changes, sent, true, rows], [h.buffer.changes, h.tasks.submitted, h.buffer.lines.equal?(lines), h.buffer.lines.length], "the keys change no buffer, submit no task, and rebuild no rows")

    # Scenario "The logs scenario holds the filter keys": the benchmark's
    # logs row filters the page in its setup keys and types & and Esc.
    row = line_with("bench/keys.rb", "[\"logs\", ")
    t.assert_equal([true, true], [row.include?("&<Esc>"), row.include?("\"&ERROR<CR>\"")], "the logs scenario of the benchmark filters the page and types & and Esc")
    t.finish
  end
end

EditorContainersLogFilterAllocTest.main if __FILE__ == $0
