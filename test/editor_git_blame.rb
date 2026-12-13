require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A command (:GitBlame) and its key (<leader>gb) show the blame of the
# cursor's line in a float, with its commit, author, date, and summary,
# read from `git blame --porcelain --no-textconv -L LINE,LINE -- PATH` with
# the safety words, after the tracked check, the filter check, HEAD, and
# `cat-file -t HEAD:./PATH`, each a task of the async port. The author and
# the summary are git's text, shown as safe text; a line not committed yet
# is shown so, with no commit, author, or date. The run is from the working
# directory, a subdirectory too, and a slow git leaves the keys handled and
# the frames drawn. The installed git is run for real with the argv the
# plugin built, a textconv driver set for the file, which must not run.
module EditorGitBlameTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  SHA = "1a2b3c4d5e6f708192a3b4c5d6e7f80910111213"
  NONE = "0000000000000000000000000000000000000000"
  WHOLE = "#{SHA} 2 2 1\nauthor Ann \e[31mLee\nauthor-mail <ann>\nauthor-time 1764630000\nauthor-tz +0200\ncommitter Ann Lee\ncommitter-mail <ann>\ncommitter-time 1764630000\ncommitter-tz +0200\nsummary fix \e]0;x\atitle\nfilename a.txt\n\ttwo\n"
  UNSAVED = "#{NONE} 2 2 1\nauthor Not Committed Yet\nauthor-mail <not.committed.yet>\nauthor-time 1764630000\nauthor-tz +0000\ncommitter Not Committed Yet\ncommitter-mail <not.committed.yet>\ncommitter-time 1764630000\ncommitter-tz +0000\nsummary Version of a.txt from a.txt\nfilename a.txt\n\ttwo\n"
  FLOAT = ["commit   1a2b3c4d", "author   Ann  [31mLee", "date     2025-12-02", "summary  fix  ]0;x title"]
  DIR = "build/test-files/gitblame"
  ROOT = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"

  # The tracked check of the path from the root.
  #: (String, String) -> String
  def self.tracked(root, path)
    "#{SAFE} --literal-pathspecs -C #{root} --no-optional-locks ls-files --error-unmatch -z -- #{path}"
  end

  # The filter check from the root.
  #: (String) -> String
  def self.config(root)
    "#{SAFE} -C #{root} --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  end

  # The question whether HEAD resolves.
  #: (String) -> String
  def self.head(root)
    "#{SAFE} -C #{root} --no-optional-locks rev-parse --verify --quiet HEAD"
  end

  # The question whether HEAD holds the path.
  #: (String, String) -> String
  def self.holds(root, path)
    "#{SAFE} -C #{root} --no-optional-locks cat-file -t HEAD:./#{path}"
  end

  # The blame of one line of the path.
  #: (String, Integer, String) -> String
  def self.blame(root, line, path)
    "#{SAFE} -C #{root} --no-optional-locks blame --porcelain --no-textconv -L #{line},#{line} -- #{path}"
  end

  # The commands one blame of the path runs, in order.
  #: (String, Integer, String) -> Array[String]
  def self.chain(root, line, path)
    [ROOT, tracked(root, path), config(root), head(root), holds(root, path), blame(root, line, path)]
  end

  # A trusted editor over the path of the directory, which holds the
  # project's files, git answering what a blame of line 2 needs.
  #: (String, String, String) -> Carat::Doubles::EditorHarness
  def self.editor(cwd, path, answer)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(cwd)
    files.put("#{cwd}/#{path}", "one\ntwo\n")
    rel = cwd == "/project" ? path : "sub/#{path}"
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 100, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(ROOT, "/project\n")
    h.processes.script(tracked("/project", rel), "#{rel}\0")
    h.processes.script(config("/project"), "")
    h.processes.script(head("/project"), "0123456789abcdef\n")
    h.processes.script(holds("/project", rel), "blob\n")
    h.processes.script(blame("/project", 2, rel), answer)
    h.open(path)
    h
  end

  # Each float of the current tab page as its lines.
  #: (Carat::Doubles::EditorHarness) -> Array[Array[String]]
  def self.floats(h)
    layer = h.state.tab.floats
    out = [[""]]
    out.clear
    i = 0
    while i < layer.count
      out << layer.at(i).window.buffer.lines
      i += 1
    end
    out
  end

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
      @frame = assembly.render(24, 100)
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

    # Idle ticks until a float is open, at most 60.
    #: () -> void
    def settle
      i = 0
      while i < 60 && @assembly.state.tab.floats.count == 0
        pump
        i += 1
      end
    end

    #: () -> void
    def pump
      @assembly.controller.pump(@assembly.state)
      @frame = @assembly.render(24, 100)
    end
  end

  # The editor over a.txt with the real runner on a manual clock, the blame
  # held.
  #: () -> Rig
  def self.rig
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 24, cols: 100)
    processes = Carat::Doubles::FakeProcesses.new
    processes.install("git")
    processes.script(ROOT, "/project\n")
    processes.script(tracked("/project", "a.txt"), "a.txt\0")
    processes.script(config("/project"), "")
    processes.script(head("/project"), "0123456789abcdef\n")
    processes.script(holds("/project", "a.txt"), "blob\n")
    processes.hold(blame("/project", 2, "a.txt"))
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    settings = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n"))
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: settings, processes: processes, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: runner, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [Carat::Plugins::Git::Plugin.new])
    r = Rig.new(terminal: terminal, processes: processes, assembly: assembly)
    assembly.screen_presenter.enter
    assembly.open("a.txt")
    r
  end

  # Makes a directory and those above it.
  #: (String) -> void
  def self.make_dirs(path)
    return if File.directory?(path)
    make_dirs(File.dirname(path))
    Dir.mkdir(path)
  end

  # Runs git for real in the directory with the words, answering its
  # output, "" when it could not run.
  #: (Carat::Drivers::ProcessRunner, String, Array[String]) -> String
  def self.git(runner, root, words)
    argv = ["git", "-C", root, "-c", "user.name=a", "-c", "user.email=a", "-c", "commit.gpgsign=false"]
    words.each { |word| argv << word }
    runner.capture(argv, {}).to_s
  end

  # The words of a captured command from the first word after its root, as
  # real git is given them in the real repository.
  #: (String, String) -> Array[String]
  def self.words_after(command, root)
    parts = command.split(" ")
    at = parts.index(root).to_i + 1
    parts.drop(at)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_blame")

    # Scenario "A key shows the blame of the cursor's line in a float".
    h = editor("/project", "a.txt", WHOLE)
    h.type("j gb")
    t.assert_equal([[], 1], [h.processes.captured, h.tasks.pending], "the key asks git as a task and returns: nothing ran yet")
    h.wait
    t.assert_equal(chain("/project", 2, "a.txt"), h.processes.captured, "git ran the root, the tracked check, the filter check, HEAD, whether HEAD holds the file, then the blame of line 2 alone, and no other command")
    t.assert_equal("GIT_NO_LAZY_FETCH=1 GIT_ALLOW_PROTOCOL=", h.processes.environments[5], "the blame runs with lazy fetching off and no transport allowed")
    t.assert_equal([FLOAT], floats(h), "the float holds the commit, the author, the date in the author's zone, and the summary, git's text as safe text")
    built = h.processes.captured.last.to_s
    h.type("<Esc>")
    t.assert_equal([], floats(h), "Esc closes the float")

    # The command shows it too.
    h = editor("/project", "a.txt", WHOLE)
    h.type("j:GitBlame<CR>")
    h.wait
    t.assert_equal([chain("/project", 2, "a.txt"), [FLOAT]], [h.processes.captured, floats(h)], "the command :GitBlame runs the same commands and shows the same float")

    # Scenario "A line not committed yet is shown so".
    h = editor("/project", "a.txt", UNSAVED)
    h.type("j gb")
    h.wait
    t.assert_equal([["Not committed yet"]], floats(h), "a line of the zero commit is shown as not committed yet, with no commit, author, or date")

    # Scenario "A blame from a subdirectory runs from the root".
    h = editor("/project/sub", "x.txt", WHOLE)
    h.type("j gb")
    h.wait
    t.assert_equal([chain("/project", 2, "sub/x.txt"), [FLOAT]], [h.processes.captured, floats(h)], "from /project/sub every command is -C the root /project, the path relative to it")

    # Scenario "A modified buffer is told the blame is of the saved file".
    h = editor("/project", "a.txt", WHOLE)
    h.type("jix<Esc>")
    h.type(" gb")
    h.wait
    t.assert_equal([true, [FLOAT]], [h.message.include?("saved file"), floats(h)], "the note says the blame is of the saved file, which is blamed")

    # A blame git cannot make for the line says so.
    h = editor("/project", "a.txt", "")
    h.type("j gb")
    h.wait
    t.assert_equal([[], true], [floats(h), h.message.include?("No blame for line 2")], "an empty answer opens no float and names the line")

    # Scenario "A slow git leaves keys handled while the blame waits".
    r = rig
    r.type("j gb")
    r.until_asked(6)
    t.assert_equal(chain("/project", 2, "a.txt"), r.processes.captured, "git was asked the six commands, the blame the last, which waits")
    r.type("k")
    t.assert_equal([0, true, 0], [r.assembly.state.cursor.row, r.frame.text_rows[0].include?("one"), r.assembly.state.tab.floats.count], "a key is handled and a frame drawn while git has not answered")
    r.processes.release(blame("/project", 2, "a.txt"), WHOLE)
    r.settle
    t.assert_equal(1, r.assembly.state.tab.floats.count, "the float opens when git answers")

    # Scenario "The installed git accepts --no-textconv and runs no driver".
    root = "#{Dir.pwd}/#{DIR}"
    make_dirs(DIR)
    runner = Carat::Drivers::ProcessRunner.new(messages: Carat::Drivers::RuntimeQueue.new)
    git(runner, root, ["init", "-q"])
    File.write("#{root}/a.txt", "one\ntwo\n")
    File.write("#{root}/.gitattributes", "a.txt diff=stub\n")
    File.write("#{root}/textconv.sh", "touch #{root}/ran\ncat \"$1\"\n")
    git(runner, root, ["config", "diff.stub.textconv", "sh #{root}/textconv.sh"])
    git(runner, root, ["add", "a.txt", ".gitattributes", "textconv.sh"])
    git(runner, root, ["commit", "-q", "-m", "one"])
    File.delete("#{root}/ran") if File.exist?("#{root}/ran")
    ran = git(runner, root, ["blame", "--porcelain", "-L", "2,2", "--", "a.txt"])
    t.assert_equal([true, true], [ran.length > 40, File.exist?("#{root}/ran")], "without the option the driver of the repository runs under a blame")
    File.delete("#{root}/ran") if File.exist?("#{root}/ran")
    answer = git(runner, root, words_after(built, "/project"))
    t.assert_equal([true, true, false], [built == blame("/project", 2, "a.txt"), answer.length > 40 && answer.getbyte(40).to_i == 32, File.exist?("#{root}/ran")], "the argv the plugin built is accepted by the installed git, which runs no textconv driver")

    t.finish
  end
end

EditorGitBlameTest.main if __FILE__ == $0
