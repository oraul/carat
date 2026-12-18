require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# What a key costs on a container's log page of 10000 source lines, most of
# them wrapped over several rows (containers, requirement "Every log line
# wraps with the faint wrap mark"; the `logs` scenario of the key
# benchmark): the keys j, k, /, and n do none of the page's work again, no
# rebuild, no change of the buffer, no new row array, and allocate little,
# measured by the bytes the heap grows by while no collection runs.
module EditorContainersLogAllocTest
  ID = "0123456789ab"
  KEYS = ["j", "k", "/", "E", "R", "R", "O", "R", "<CR>", "n"]
  # The most bytes one key may allocate on the page, through the harness,
  # which parses each key's notation and draws a frame of 60 by 200 cells:
  # about 1.7 times the 14100 a key took when the budget was set.
  BYTES_PER_KEY = 24_000

  # An editor at 60x200, the size of the benchmark, over plugin.rb with the
  # containers plugin and one container whose logs are open in a tab and
  # hold the page's 10000 source lines.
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

  # An editor at 60x200 over a.rb of 10000 lines of the same text, the
  # file the same keys are typed in for comparison.
  #: () -> Carat::Doubles::EditorHarness
  def self.file
    files = Carat::Doubles::MemoryFiles.new
    out = []
    i = 0
    while i < 10_000
      out << Carat::Doubles::FakeContainers::LogLines.line(i)
      i += 1
    end
    files.put("a.rb", out.join("\n") + "\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 60, cols: 200, plugins: [])
    h.open("a.rb")
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_alloc")

    # Scenario "A key on the log page does none of the page's work": the
    # keys of KEYS on the page of 10000 source lines allocate little and
    # leave the buffer and its rows as they were.
    plain = bytes_per_key(file, 220)
    h = page
    buffer = h.buffer
    lines = buffer.lines
    rows = lines.length
    t.assert_equal([10_000, true], [h.assembly.logs.page_of(buffer.id).source_count, rows > 10_000], "the page holds 10000 source lines, most of them over several rows")
    changes = buffer.changes
    sent = h.tasks.submitted
    spent = bytes_per_key(h, 220)
    t.assert_equal([true, true], [spent >= 0 && plain >= 0, spent < BYTES_PER_KEY], "a key on the page allocates under 24000 bytes")
    t.assert_equal(true, spent <= plain + plain / 2, "a key on the page allocates no more than a key in a file of the same lines, by half again")
    t.assert_equal([changes, sent, true, rows], [h.buffer.changes, h.tasks.submitted, h.buffer.lines.equal?(lines), h.buffer.lines.length], "the keys change no buffer, submit no task, and rebuild no rows")
    t.finish
  end
end

EditorContainersLogAllocTest.main if __FILE__ == $0
