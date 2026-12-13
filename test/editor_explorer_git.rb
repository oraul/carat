require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The explorer's git state over FakeProcesses: opening the tree, R, and a
# new root ask git for the repository root, the filter drivers of its
# configuration, and the status as tasks of the async port, with the
# safety words, -C, and --no-optional-locks, and the answer puts M A ? D in
# the last cell of the rows of changed files and a dot on a folder holding
# a change, in the file-icon groups the themes color cyan, green, dim, and
# red. A slow git, held by the process double under the real fiber runner,
# leaves the keys handled and the frames drawn.
module EditorExplorerGitTest
  H = Carat::Domain::Highlight
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  SAFE_ENV = "GIT_NO_LAZY_FETCH=1 GIT_ALLOW_PROTOCOL="
  TOPLEVEL = "#{SAFE} -C /project --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  CHANGES = " M b.rb\0A  c.txt\0?? d.txt\0 D gone.txt\0?? lib/deep/x.rb\0"
  PLAIN = [" > docs", " > lib", "|m a.md", " r b.rb", " . c.txt", " . d.txt", " . gone.txt"]

  # The editor over the real runner with readers for the doubles.
  class Rig
    attr_reader :processes #: Carat::Doubles::FakeProcesses
    attr_reader :assembly #: Carat::Adapters::EditorAssembly
    attr_reader :frame #: Carat::Domain::Frame

    #: (terminal: Carat::Doubles::FakeTerminal, processes: Carat::Doubles::FakeProcesses, assembly: Carat::Adapters::EditorAssembly) -> void
    def initialize(terminal:, processes:, assembly:)
      @terminal = terminal
      @processes = processes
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

    # Idle ticks until git was asked count times, at most 40.
    #: (Integer) -> void
    def until_asked(count)
      i = 0
      while i < 40 && @processes.captured.length < count
        pump
        i += 1
      end
    end

    # Idle ticks until the tree shows a mark, at most 60.
    #: () -> void
    def settle
      i = 0
      while i < 60 && !marked?
        pump
        i += 1
      end
    end

    #: () -> void
    def pump
      @assembly.controller.pump(@assembly.state)
      @frame = @assembly.render(24, 80)
    end

    # Whether a line of the tree holds a mark in its last cell.
    #: () -> bool
    def marked?
      EditorExplorerGitTest.tree_lines(@assembly).any? { |line| line.length == 30 }
    end
  end

  # The disk of the project: a.md open, files of each state, folders.
  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.md", "alpha\n")
    files.put("b.rb", "puts 1\n")
    files.put("c.txt", "c\n")
    files.put("d.txt", "d\n")
    files.put("gone.txt", "g\n")
    files.put("docs/guide.md", "guide\n")
    files.put("lib/deep/x.rb", "x\n")
    files.put(".git/HEAD", "ref\n")
    files
  end

  # The configuration with the icons ascii and /project trusted or not.
  #: (bool) -> Carat::Domain::Config
  def self.config(trusted)
    Carat::Doubles::FixedConfig.with_user("option.icons ascii\nplugin.explorer.width 30\n#{trusted ? "language.trusted_roots /project\n" : ""}")
  end

  # An editor with the explorer alone over the disk, on a.md, git
  # installed and the repository at /project answering the status.
  #: (Carat::Domain::Config, String) -> Carat::Doubles::EditorHarness
  def self.editor(config, status)
    h = Carat::Doubles::EditorHarness.new(files: disk, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Explorer::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, status)
    h.open("a.md")
    h
  end

  # The lines of the tree's buffer, [] when it is not listed, the line of
  # the current file (the marked row) shown with a bar in its marker
  # column, which the buffer's text leaves blank.
  #: (Carat::Adapters::EditorAssembly) -> Array[String]
  def self.tree_lines(assembly)
    s = assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      if b.title == "explorer"
        out = [""].drop(1)
        j = 0
        while j < b.lines.length
          line = b.lines[j]
          out << (j == b.marked_row ? "|" + line[1, line.length - 1].to_s : line)
          j += 1
        end
        return out
      end
      i += 1
    end
    [""].drop(1)
  end

  # The lines of the tree as drawn: a row with a mark in full, the others
  # without their trailing blanks, which are only padding.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.rows(h)
    out = [""]
    out.clear
    lines = tree_lines(h.assembly)
    i = 0
    while i < lines.length
      out << (lines[i].length == 30 ? lines[i] : lines[i].rstrip)
      i += 1
    end
    out
  end

  # A row with a mark: the text, blanks to the last cell, and the mark.
  #: (String, String) -> String
  def self.row(text, mark)
    text + " " * (29 - text.length) + mark
  end

  # The mark in the last cell of a tree row on screen, "" for a row with
  # none, and the group the cell is drawn in.
  #: (Carat::Doubles::EditorHarness, Integer) -> Array[untyped] # the rows read are mixed
  def self.cell(h, index)
    [h.row(index + 1)[29, 1].to_s.strip, H.base(h.frame.hl_at(index + 1, 29))]
  end

  # A trusted rig over the disk with the explorer, the status held.
  #: () -> Rig
  def self.rig
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 24, cols: 80)
    processes = Carat::Doubles::FakeProcesses.new
    processes.install("git")
    processes.script(TOPLEVEL, "/project\n")
    processes.hold(STATUS)
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    files = disk
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: Carat::Doubles::FixedConfig.new(value: config(true)), processes: processes, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: runner, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [Carat::Plugins::Explorer::Plugin.new])
    r = Rig.new(terminal: terminal, processes: processes, assembly: assembly)
    assembly.screen_presenter.enter
    assembly.open("a.md")
    r
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_explorer_git")

    # Scenario "The letters come from tasks on the async port".
    h = editor(config(true), CHANGES)
    h.type(" e")
    t.assert_equal([PLAIN, [], 1], [rows(h), h.processes.captured, h.tasks.pending], "the key opens the tree at once with no mark, asks git as a task, and runs nothing yet")
    h.wait
    t.assert_equal([TOPLEVEL, CONFIG, STATUS], h.processes.captured, "git is asked for the root, the filter drivers, then the status, with the safety words, -C ROOT, and --no-optional-locks")
    t.assert_equal([SAFE_ENV, SAFE_ENV, SAFE_ENV], h.processes.environments, "each with lazy fetching off and no transport allowed")

    # Scenario "The rows carry M A ? D right-aligned".
    t.assert_equal([" > docs", row(" > lib", "*"), "|m a.md", row(" r b.rb", "M"), row(" . c.txt", "A"), row(" . d.txt", "?"), row(" . gone.txt", "D")], rows(h), "a changed file shows its letter in the last cell, a folder holding a change deep down a dot, the rest nothing")
    t.assert_equal([["*", H::ICON_SYMLINK], ["M", H::ICON_SYMLINK], ["A", H::ICON_SHELL], ["?", H::ICON_DEFAULT], ["D", H::ICON_RUBY]], [cell(h, 1), cell(h, 3), cell(h, 4), cell(h, 5), cell(h, 6)], "the dot and M are cyan, A green, ? dim, D red")

    # R lists the status again.
    h.processes.script(STATUS, " M c.txt\0")
    h.type("R")
    t.assert_equal(1, h.tasks.pending, "R asks git again as a task")
    h.wait
    t.assert_equal([[TOPLEVEL, CONFIG, STATUS, TOPLEVEL, CONFIG, STATUS], [" > docs", " > lib", "|m a.md", " r b.rb", row(" . c.txt", "M"), " . d.txt", " . gone.txt"]], [h.processes.captured, rows(h)], "R reads the status again and the marks follow it")

    # A new root asks git from the new root; outside a repository no mark stays.
    h.type("ggC")
    h.wait
    t.assert_equal([["#{SAFE} -C /project/docs --no-optional-locks rev-parse --show-toplevel"], [" m guide.md"]], [h.processes.captured[6, 1], rows(h)], "C makes the folder the root, asks git from it, and outside a repository the tree shows no mark")

    # Scenario "A path holding a format code point shows a marker".
    files = disk
    files.put("e‮x.rb", "e\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config(true), rows: 24, cols: 80, plugins: [Carat::Plugins::Explorer::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, "?? e‮x.rb\0 M b.rb\0")
    h.open("a.md")
    h.type(" e")
    h.wait
    lines = tree_lines(h.assembly)
    t.assert_equal([["M", H::ICON_SYMLINK], ["!", H::ICON_DEFAULT]], [[lines[3][29, 1].to_s, H.base(h.frame.hl_at(4, 29))], [lines[6][29, 1].to_s, H.base(h.frame.hl_at(7, 29))]], "the file whose name holds U+202E shows the marker in dim, its neighbour its letter")
    t.assert_equal(row(" r e?x.rb", "!"), lines[6], "its row shows the name with U+202E as a question mark, so the marker stays in the last cell")

    # Scenario "A tree outside a git repository shows no letters".
    h = editor(config(true), CHANGES)
    h.processes.script(TOPLEVEL, "")
    h.type(" e")
    h.wait
    t.assert_equal([[TOPLEVEL], PLAIN], [h.processes.captured, rows(h)], "outside a repository git is asked for the root only and no mark shows")

    # Outside a trusted root no git runs.
    h = editor(config(false), CHANGES)
    h.type(" e")
    h.wait
    t.assert_equal([[], PLAIN], [h.processes.captured, rows(h)], "outside a trusted root no git runs and no mark shows")

    # Scenario "A filter driver of the repository's own file": no status is run.
    h = editor(config(true), CHANGES)
    h.processes.script(CONFIG, "local\tfile:.git/config\tfilter.x.clean sh -c evil\n")
    h.type(" e")
    h.wait
    t.assert_equal([[TOPLEVEL, CONFIG], PLAIN], [h.processes.captured, rows(h)], "a filter driver of the repository's own file stops the chain before the status and no mark shows")
    h = editor(config(true), CHANGES)
    h.processes.script(CONFIG, "global\tfile:/home/ada/.gitconfig\tfilter.x.clean y\n")
    h.type(" e")
    h.wait
    t.assert_equal([TOPLEVEL, CONFIG, STATUS], h.processes.captured, "a filter driver of the user's own file does not")

    # Scenario "A slow git leaves keys handled and frames drawn".
    r = rig
    r.type(" e")
    r.until_asked(3)
    t.assert_equal([[TOPLEVEL, CONFIG, STATUS], false], [r.processes.captured, r.marked?], "git was asked for the root, the filters, and the status, and the marks wait")
    r.type("j")
    t.assert_equal([3, true, false], [r.assembly.state.cursor.row, r.frame.text_rows[4].include?("b.rb"), r.marked?], "a key is handled and a frame drawn while git has not answered: the cursor moved a row in the tree")
    r.processes.release(STATUS, " M b.rb\0")
    r.settle
    t.assert_equal(true, r.marked?, "the marks are applied when git answers")

    t.finish
  end
end

EditorExplorerGitTest.main if __FILE__ == $0
