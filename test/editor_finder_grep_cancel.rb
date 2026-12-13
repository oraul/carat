require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A key typed while the grep picker's files are still being read filters
# what has arrived, and closing the picker, by Esc, a pick, or the switch
# key, cancels the load: its task is cancelled on the port and no further
# file is read. A picker that closes after its load ended cancels nothing.
module EditorFinderGrepCancelTest
  ROOT = "/p"
  FILES = 400
  LINES = 20
  STORED = FILES * LINES + 1

  # A file store that counts the reads of its files.
  class CountingFiles < Carat::Doubles::MemoryFiles
    attr_reader :reads #: Integer

    #: () -> void
    def initialize
      super()
      @reads = 0
    end

    # @rbs path: String
    # @rbs limit: Integer
    def read(path, limit)
      @reads += 1
      super(path, limit)
    end
  end

  # The real runner that notes the plugins' tasks cancelled on it (the
  # editor's own idle task is cancelled and submitted again at every key).
  class WatchedRunner < Carat::Drivers::FiberRunner
    attr_reader :cancelled #: Array[Integer]

    # @rbs @cancelled: Array[Integer]
    # @rbs @plugin_tasks: Array[Integer]

    #: (clock: Carat::Ports::ClockPort) -> void
    def initialize(clock:)
      super(clock: clock)
      @cancelled = []
      @plugin_tasks = []
    end

    #: (Carat::Domain::AsyncTask) -> Integer
    def submit(job)
      id = super(job)
      @plugin_tasks << id if job.is_a?(Carat::UseCases::PluginTask)
      id
    end

    #: (Integer) -> void
    def cancel(id)
      @cancelled << id if @plugin_tasks.include?(id)
      super(id)
    end
  end

  # guide.md and FILES files of LINES lines each, the first a needle.
  #: () -> CountingFiles
  def self.disk
    files = CountingFiles.new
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

  # The editor over the watched runner on a manual clock.
  class Rig
    attr_reader :assembly #: Carat::Adapters::EditorAssembly
    attr_reader :runner #: WatchedRunner
    attr_reader :files #: CountingFiles

    #: (terminal: Carat::Doubles::FakeTerminal, clock: Carat::Doubles::ManualClock, assembly: Carat::Adapters::EditorAssembly, runner: WatchedRunner, files: CountingFiles) -> void
    def initialize(terminal:, clock:, assembly:, runner:, files:)
      @terminal = terminal
      @clock = clock
      @assembly = assembly
      @runner = runner
      @files = files
      assembly.render(24, 80)
    end

    # Types keys in Vim notation, one read per key.
    #: (String) -> void
    def type(notation)
      codes = Carat::Domain::KeyNotation.parse(notation, "").codes
      i = 0
      while i < codes.length
        @terminal.push(Carat::Adapters::KeyDecoder.encode(codes[i]))
        pump
        # A byte that may start a sequence waits ESCAPE_TIMEOUT: while the
        # load keeps a task ready the ticks wait for nothing, so time passes
        # here, as it does on a real clock.
        while @assembly.controller.decoder.pending?
          before = @clock.now
          pump
          @clock.advance(0.01) if @clock.now == before
        end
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
      @assembly.render(24, 80)
    end

    # Ticks until some lines were stored, at most 100.
    #: () -> void
    def arrive
      i = 0
      while i < 100 && EditorFinderGrepCancelTest.stored(title) <= 0
        pump
        i += 1
      end
    end

    # The title of the picker's list float, "" when none is open.
    #: () -> String
    def title
      layer = @assembly.state.tab.floats
      layer.count > 0 ? layer.at(0).spec.title.to_s : ""
    end

    # The file the editing window shows.
    #: () -> String
    def path
      @assembly.state.buffer.path.to_s
    end
  end

  # The editor over the watched runner.
  #: () -> Rig
  def self.rig
    files = disk
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 24, cols: 80)
    runner = WatchedRunner.new(clock: clock)
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.defaults)
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: config, processes: Carat::Doubles::FakeProcesses.new, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: runner, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [Carat::Plugins::Finder::Plugin.new])
    r = Rig.new(terminal: terminal, clock: clock, assembly: assembly, runner: runner, files: files)
    assembly.screen_presenter.enter
    assembly.open("docs/guide.md")
    r
  end

  # The count of stored lines in a grep title, "Grep L/N" with a mark
  # after N while the load runs.
  #: (String) -> Integer
  def self.stored(title)
    parts = title.split("/")
    parts.length < 2 ? -1 : parts[1].to_s.to_i
  end

  # The count of matching lines in a grep title (L), which one line of
  # each file makes the count of files with a match.
  #: (String) -> Integer
  def self.matched(title)
    words = title.split("/")[0].to_s.split(" ")
    words.length < 2 ? -1 : words[1].to_s.to_i
  end

  # Ticks count times and answers the reads the files saw before and
  # after, as [before, after].
  #: (Rig, Integer) -> Array[Integer]
  def self.idle(r, count)
    before = r.files.reads
    i = 0
    while i < count
      r.wait
      i += 1
    end
    [before, r.files.reads]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_finder_grep_cancel")

    # Scenario "A key during the load filters what has arrived".
    r = rig
    r.type("<Space>fg")
    r.arrive
    r.type("needle")
    arrived = stored(r.title)
    t.assert_equal(true, r.title.include?("…") && arrived > 0 && arrived < STORED, "the load is still running when the query is typed, some of the lines stored")
    t.assert_equal(true, matched(r.title) > 0 && matched(r.title) < FILES, "the rows hold the matches of what has arrived, not of every file")
    r.type("<BS>")
    t.assert_equal(true, r.title.include?("…") && matched(r.title) > 0, "another key during the load filters again")
    i = 0
    while i < 400 && r.title.include?("…")
      r.wait
      i += 1
    end
    t.assert_equal("Grep #{FILES}/#{STORED}", r.title, "the rows hold every file when the load ends")
    t.assert_equal([], r.runner.cancelled, "a load that ended is not cancelled")

    # Scenario: Closing cancels the load
    # Scenario "Closing the picker cancels the load": Esc.
    r = rig
    r.type("<Space>fg")
    r.arrive
    r.type("needle")
    r.type("<Esc>")
    t.assert_equal([0, 1], [r.assembly.state.tab.floats.count, r.runner.cancelled.length], "Esc during the load closes the picker and cancels its task")
    seen = idle(r, 40)
    t.assert_equal(seen[0], seen[1], "no file is read after the picker closes")
    t.assert_equal(true, seen[0] < FILES + 1, "and not every file was read before")

    # Scenario "A pick cancels the load".
    r = rig
    r.type("<Space>fg")
    r.arrive
    r.type("needle<CR>")
    t.assert_equal([0, 1, true], [r.assembly.state.tab.floats.count, r.runner.cancelled.length, r.path.end_with?(".txt")], "Enter during the load opens the row's file and cancels the task")
    seen = idle(r, 40)
    t.assert_equal(seen[0], seen[1], "no file is read after the pick")

    # Scenario "The switch key cancels the load".
    r = rig
    r.type("<Space>fg")
    r.arrive
    r.type("needle<C-g>")
    t.assert_equal([1, true], [r.runner.cancelled.length, r.title.start_with?("Files ")], "the switch key during the load cancels it and opens the file picker")
    seen = idle(r, 40)
    t.assert_equal(seen[0], seen[1], "no file is read after the switch")

    # Scenario "A load that ended is not cancelled".
    r = rig
    r.type("<Space>fg")
    i = 0
    while i < 400 && r.title.include?("…")
      r.wait
      i += 1
    end
    r.type("<Esc>")
    t.assert_equal([0, 0], [r.assembly.state.tab.floats.count, r.runner.cancelled.length], "Esc after the load ended cancels nothing")
    t.finish
  end
end

EditorFinderGrepCancelTest.main if __FILE__ == $0
