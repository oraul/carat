require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The grep picker draws its first frame before its files are read and
# reads them as a task of the async port, a slice of files at a time, its
# rows growing as files arrive and a mark after the count of lines while
# the load runs. Over the real fiber runner each tick that reaches a slice
# is seen; over the manual port one tick reads everything.
module EditorFinderGrepStreamTest
  ROOT = "/p"
  FILES = 400
  LINES = 20
  STORED = FILES * LINES + 1
  HINT = "Type to search the files' lines"

  # guide.md and FILES files of LINES lines each, the first a needle.
  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("docs/guide.md", "guide\n")
    i = 0
    while i < FILES
      text = +"needle #{i}\n"
      j = 1
      while j < LINES
        text << "filler #{i} #{j}\n"
        j += 1
      end
      files.put("d#{i / 100}/f#{i}.txt", text)
      i += 1
    end
    files
  end

  # The editor over the real runner on a manual clock.
  class Rig
    attr_reader :assembly #: Carat::Adapters::EditorAssembly
    attr_reader :frame #: Carat::Domain::Frame

    #: (terminal: Carat::Doubles::FakeTerminal, assembly: Carat::Adapters::EditorAssembly) -> void
    def initialize(terminal:, assembly:)
      @terminal = terminal
      @assembly = assembly
      @frame = assembly.render(24, 80)
    end

    # Types keys in Vim notation, one read per key.
    #: (String) -> void
    def type(notation)
      codes = Carat::Domain::KeyNotation.parse(notation, "").codes
      i = 0
      while i < codes.length
        @terminal.push(Carat::Adapters::KeyDecoder.encode(codes[i]))
        pump
        pump while @assembly.controller.decoder.pending?
        i += 1
      end
    end

    # One read with no key: a tick.
    #: () -> void
    def wait
      pump
    end

    #: () -> void
    def pump
      @assembly.controller.pump(@assembly.state)
      @frame = @assembly.render(24, 80)
    end

    # The title of the picker's list float, "" when none is open.
    #: () -> String
    def title
      layer = @assembly.state.tab.floats
      layer.count > 0 ? layer.at(0).spec.title.to_s : ""
    end

    # The list float's rows below its query row, joined.
    #: () -> String
    def rows
      layer = @assembly.state.tab.floats
      return "" if layer.count == 0
      lines = layer.at(0).window.buffer.lines
      lines[1, lines.length - 1].to_a.join("\n")
    end
  end

  # The editor over the real runner.
  #: (Carat::Doubles::MemoryFiles) -> Rig
  def self.rig(files)
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 24, cols: 80)
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.defaults)
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: config, processes: Carat::Doubles::FakeProcesses.new, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: runner, plugin_list: [Carat::Plugins::Finder::Plugin.new])
    r = Rig.new(terminal: terminal, assembly: assembly)
    assembly.screen_presenter.enter
    assembly.open("docs/guide.md")
    r
  end

  # The count of stored lines in a grep title, "Grep F of M files, L of N
  # lines" with a mark after N while the load runs.
  #: (String) -> Integer
  def self.stored(title)
    after = title.split("files, ")
    return -1 if after.length < 2
    parts = after[1].to_s.split(" of ")
    parts.length < 2 ? -1 : parts[1].to_s.to_i
  end

  # The count of files with a match in a grep title.
  #: (String) -> Integer
  def self.matched(title)
    parts = title.split(" of ")
    parts.length < 2 ? -1 : parts[1].to_s.to_i
  end

  def self.main
    t = Carat::Testing.new("editor_finder_grep_stream")

    # Scenario "The first frame comes before the files": the picker is on
    # the screen with no file read, its count marked.
    r = rig(disk)
    r.type("<Space>fg")
    t.assert_equal(["Grep 0 of 0 files, 0 of 0… lines", HINT], [r.title, r.rows], "the first frame is drawn with no file read, the count of lines marked")

    # Scenario "The rows grow as files arrive": a query typed at once, then
    # idle ticks until the mark is gone; the stored lines and the files with
    # a match only grow, in more than two steps.
    r.type("needle")
    seen = [stored(r.title)]
    files = [matched(r.title)]
    i = 0
    while i < 400 && r.title.include?("…")
      r.wait
      n = stored(r.title)
      m = matched(r.title)
      seen << n if n != seen[seen.length - 1]
      files << m if m != files[files.length - 1]
      i += 1
    end
    t.assert_equal(true, seen.length > 2, "the lines arrive in more than two steps")
    grows = true
    k = 1
    while k < seen.length
      grows = false if seen[k] <= seen[k - 1]
      k += 1
    end
    k = 1
    while k < files.length
      grows = false if files[k] <= files[k - 1]
      k += 1
    end
    t.assert_equal(true, grows, "the stored lines and the files with a match only grow")
    t.assert_equal(true, files[0] < FILES, "the first rows hold what had arrived, not every file")
    t.assert_equal("Grep 200 of #{FILES} files, #{FILES} of #{STORED} lines", r.title, "the mark is gone when the last file is read, the counts whole")

    # Over the manual port the first tick reads every file.
    files = disk
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 24, cols: 80, plugins: [Carat::Plugins::Finder::Plugin.new])
    h.open("docs/guide.md")
    h.type("<Space>fg")
    layer = h.state.tab.floats
    t.assert_equal(["Grep 0 of 0 files, 0 of 0… lines", 1], [layer.at(0).spec.title.to_s, h.tasks.pending], "the manual port holds the load until a tick")
    h.wait
    layer = h.state.tab.floats
    t.assert_equal(["Grep 0 of 0 files, 0 of #{STORED} lines", 0], [layer.at(0).spec.title.to_s, h.tasks.pending], "one tick reads every file and leaves no task")
    t.finish
  end
end

EditorFinderGrepStreamTest.main if __FILE__ == $0
