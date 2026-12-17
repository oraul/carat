require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The rebuild of the reading view over the real fiber runner, which
# ManualAsync cannot stand in for (it never stops a run partway)
# (markdown-reading, requirement "The reading view rebuilds on write and on
# resize without waiting for a key"): a source of READING_RAW_LIMIT bytes
# rebuilt in slices, a key handled between two slices, the longest step of
# every tick under the runner's limit, the debounce waited in a task at the
# port's sleep, and a rebuild cancelled on leave.
module DriversReadingRebuildTest
  LABEL = "rebuild reading view"

  # A source of READING_RAW_LIMIT bytes and more, paragraphs of 61 bytes.
  #: () -> String
  def self.big_source
    out = []
    size = 0
    i = 0
    while size < Carat::Domain::MarkdownText::READING_RAW_LIMIT + 1000
      line = "Paragraph #{i} of a long document with a few more words in it."
      out << line
      out << ""
      size += line.bytesize + 2
      i += 1
    end
    out.join("\n") + "\n"
  end

  # An editor over the runner given, on notes.md holding text, its reading
  # view shown in a window of 80 columns.
  #: (String, Carat::Drivers::FiberRunner) -> Carat::Adapters::EditorAssembly
  def self.session(text, runner)
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", text)
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 24, cols: 80)
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.defaults)
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: config, processes: Carat::Doubles::FakeProcesses.new, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: runner, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [])
    assembly.screen_presenter.enter
    assembly.open("notes.md")
    assembly.render(24, 80)
    assembly.toggle_reading.call(assembly.state)
    assembly.render(24, 80)
    assembly
  end

  # Whether the runner holds a rebuild of the reading view.
  #: (Carat::Drivers::FiberRunner) -> bool
  def self.rebuilding?(runner)
    list = runner.running
    i = 0
    while i < list.length
      return true if list[i].task_label == LABEL
      i += 1
    end
    false
  end

  # The source buffer of notes.md, not its reading view.
  #: (Carat::Adapters::EditorAssembly) -> Carat::Domain::Buffer
  def self.source_of(assembly)
    list = assembly.buffers
    i = 0
    while i < list.count
      b = list.buffer_at(i)
      return b if !b.reading? && b.path.to_s == "notes.md"
      i += 1
    end
    assembly.state.buffer
  end

  # Edits the first line of the source and writes it, so the next frame
  # starts a rebuild.
  #: (Carat::Adapters::EditorAssembly) -> Carat::UseCases::Outcome
  def self.write_source(assembly)
    source = source_of(assembly)
    source.set_lines(0, 1, ["# Changed"])
    assembly.save_file.call(source, "")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_reading_rebuild")
    j = Carat::Domain::KeyNotation.parse("j", "").codes[0]

    # A write of a source of READING_RAW_LIMIT bytes: the task formats in
    # slices, a key is handled between two of them with the task still in
    # flight and the old rows on screen, no step of any tick runs past the
    # runner's limit, and the new rows are applied at the end.
    # markdown-reading, scenario "A large source is formatted in slices".
    real = Carat::Drivers::MonotonicClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: real)
    assembly = session(big_source, runner)
    state = assembly.state
    old = state.buffer.lines[0]
    write_source(assembly)
    assembly.render(24, 80)
    ticks = 0
    worst = 0.0
    handled = false
    flying = false
    while rebuilding?(runner) && ticks < 5000
      runner.tick(0.0)
      worst = runner.overrun if runner.overrun > worst
      ticks += 1
      if ticks == 8 && rebuilding?(runner)
        assembly.handle_key.call(state, j)
        flying = rebuilding?(runner)
        handled = state.cursor.row > 0 && state.buffer.lines[0] == old
      end
    end
    t.assert_equal([true, true], [handled, flying], "a key is handled between two slices, the task in flight and the old rows shown")
    t.assert_equal(true, ticks > 20, "a source of the raw limit takes many slices")
    t.assert_equal(0.0, worst, "no step of any tick runs past the runner's limit")
    t.assert_equal(true, state.buffer.lines.join("|").include?("Changed"), "the new rows are applied")

    # The debounce waits in a task at the port's sleep, on the runner's
    # clock: the old rows stand until the pause has passed, then the view
    # is wrapped at the new width.
    # markdown-reading, scenario "A resize is debounced and a newer one wins".
    pace = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: pace)
    assembly = session("# Notes\n\nA paragraph that is long enough to wrap at sixty columns wide.\n", runner)
    state = assembly.state
    before = state.buffer.lines.length
    assembly.render(24, 60)
    runner.tick(0.0)
    t.assert_equal([true, before], [rebuilding?(runner), state.buffer.lines.length], "the task waits at sleep and the old rows stand")
    pace.advance(0.1)
    runner.tick(0.0)
    t.assert_equal(true, rebuilding?(runner), "it still waits before the pause is over")
    pace.advance(0.06)
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal([false, true], [rebuilding?(runner), state.buffer.lines.length > before], "after the pause the view is rebuilt at the new width")

    # Leaving the view cancels the task through the port, midway through
    # its slices, and nothing is applied.
    # markdown-reading, scenario "Leaving cancels".
    runner = Carat::Drivers::FiberRunner.new(clock: real)
    assembly = session(big_source, runner)
    state = assembly.state
    write_source(assembly)
    assembly.render(24, 80)
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal(true, rebuilding?(runner), "the rebuild is midway")
    assembly.toggle_reading.call(state)
    assembly.render(24, 80)
    t.assert_equal(false, rebuilding?(runner), "leaving the view cancels it")
    runner.take_applied
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal([false, "notes.md"], [runner.take_applied, state.buffer.path.to_s], "and nothing is applied")

    # The task goes to the port as its own kind: the private submit that
    # handed it over as the base task is gone at the pinned Spinel.
    t.assert_equal(false, Carat::Adapters::ReadingRebuild.private_method_defined?(:submit), "no private submit hands the task to the port as its base")

    t.finish
  end
end

DriversReadingRebuildTest.main if __FILE__ == $0
