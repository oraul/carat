require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# What the count of a search costs on a container's log page of 10000
# source lines, 2000 of them holding ERROR (containers, requirement "The
# match count shows in the log view"; the `logs` scenario of the key
# benchmark): the count walks every row of the page, and a match found
# there is a position, not a record, so the search key, the n that follows
# it, and the N back each allocate little, measured by the bytes the heap
# grows by while no collection runs.
module EditorContainersLogTallyTest
  ID = "0123456789ab"
  # The most bytes one search key may allocate on the page, count
  # included: about twice the 20666 the dearest key took when the budget
  # was set (Spinel 26bc71e3, through the harness).
  BYTES_PER_SEARCH = 40_000

  # An editor at 60x200 over plugin.rb with the containers plugin and one
  # container whose logs are open in a tab and hold the page's 10000 source
  # lines.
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

  # The bytes the heap grew by typing the keys, from a run during which no
  # collection ran; -1 when none of five runs was free of one.
  #: (Carat::Doubles::EditorHarness, String) -> Integer
  def self.grown(h, keys)
    GC.start
    cycles = GC.stat("cycle")
    before = GC.stat("bytes")
    h.type(keys)
    spent = GC.stat("bytes") - before
    GC.stat("cycle") == cycles ? spent : -1
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_tally")

    # Scenario "The count of a search allocates little": the search key, n,
    # and N on the page of 2000 matches each allocate under the budget, and
    # the count stands at the right of the command line.
    h = page
    h.type("gg/ERROR")
    first = grown(h, "<CR>")
    t.assert_equal(true, h.message_row.end_with?("[1/2000]"), "the first match of the page shows [1/2000]")
    onward = grown(h, "n")
    t.assert_equal(true, h.message_row.end_with?("[2/2000]"), "n shows [2/2000]")
    back = grown(h, "N")
    t.assert_equal(true, h.message_row.end_with?("[1/2000]"), "N shows [1/2000]")
    t.assert_equal([true, true, true], [first >= 0 && first < BYTES_PER_SEARCH, onward >= 0 && onward < BYTES_PER_SEARCH, back >= 0 && back < BYTES_PER_SEARCH], "a search, n, and N on the page each allocate under 40000 bytes")

    t.finish
  end
end

EditorContainersLogTallyTest.main if __FILE__ == $0
