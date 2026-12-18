require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/fake_processes"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/doubles/manual_clock"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/drivers/fiber_runner"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A plugin submits the task kind "program" through the host and is told
# what run_program would have answered: the output, at most 64 KiB, a
# program killed at its deadline named with "ran past 2 seconds", one that
# cannot start, bytes that are not UTF-8 refused, and only under a trusted
# root. The editor half runs over FakeProcesses and ManualAsync; the read's
# limit and deadline run on the real fiber runner over a manual clock.
module PluginsProgramTaskTest
  DIR = "build/test-files/program"

  # A test plugin that submits a program as a task from key bindings and
  # reports every response and every result in the message row.
  class Runner < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?

    #: () -> void
    def initialize
      @host = nil
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "runner", version: "1.0.0", api_version: "2.18",
        actions: {
          "plugin.runner.log" => "Run git log",
          "plugin.runner.fetch" => "Run git fetch",
          "plugin.runner.svn" => "Run svn info",
          "plugin.runner.blob" => "Run git blob",
          "plugin.runner.path" => "Run a program by a path",
          "plugin.runner.none" => "Run no program"
        },
        commands: {},
        bindings: ["keymap.normal <leader>pl plugin.runner.log", "keymap.normal <leader>pf plugin.runner.fetch", "keymap.normal <leader>ps plugin.runner.svn", "keymap.normal <leader>pb plugin.runner.blob", "keymap.normal <leader>pp plugin.runner.path", "keymap.normal <leader>pn plugin.runner.none"],
        events: [], options: [], option_types: {}, filetypes: []
      )
    end

    #: (Carat::PluginApi::Host) -> void
    def activate(host)
      @host = host
    end

    #: (String, Carat::PluginApi::Context) -> void
    def on_action(name, context)
      host = @host
      return if host.nil?
      case name
      when "plugin.runner.log" then report(host.submit_task("program", ["git", "log"], "test task"))
      when "plugin.runner.fetch" then report(host.submit_task("program", ["git", "fetch"], "test task"))
      when "plugin.runner.svn" then report(host.submit_task("program", ["svn", "info"], "test task"))
      when "plugin.runner.blob" then report(host.submit_task("program", ["git", "blob"], "test task"))
      when "plugin.runner.path" then report(host.submit_task("program", ["./git", "log"], "test task"))
      when "plugin.runner.none" then report(host.submit_task("program", [], "test task"))
      end
      nil
    end

    #: (Carat::PluginApi::TaskResult) -> void
    def on_task(result)
      host = @host
      return if host.nil?
      host.message("task #{result.id} #{result.ok ? "ok #{result.text.inspect}" : "failed #{result.message}"}", !result.ok)
      nil
    end

    private

    #: (Carat::PluginApi::Response) -> void
    def report(response)
      host = @host
      return if host.nil?
      host.message("#{response.ok ? "submitted" : "failed"} #{response.ok ? response.number : response.message}", !response.ok)
      nil
    end
  end

  # An editor over a.txt with the plugin, git installed, under the
  # configuration.
  #: (Carat::Domain::Config) -> Carat::Doubles::EditorHarness
  def self.editor(config)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Runner.new])
    h.open("a.txt")
    h.processes.install("git")
    h
  end

  # A process port whose child answers a file's text at once, for a read
  # larger than the pipe the double holds.
  class Spill < Carat::Ports::ProcessPort
    # @rbs @text: String
    # @rbs @reaped: Array[bool]

    # Not named killed, as the double of the process port is: that reader
    # widened to untyped in the compile of this test beside it.
    attr_reader :reaped #: Array[bool]

    #: (String) -> void
    def initialize(text)
      @text = text
      @reaped = []
    end

    #: (Array[String], Hash[String, String]) -> IO?
    def begin_capture(argv, environment)
      path = "#{DIR}/spill.txt"
      File.write(path, @text)
      File.open(path, "r")
    end

    #: (IO, bool) -> void
    def end_capture(output, kill)
      output.close
      @reaped << kill
      nil
    end
  end

  # A task that reads one program and keeps what it answered and why not.
  class Reading < Carat::Domain::AsyncTask
    # @rbs @read: Carat::UseCases::ProgramRead
    # @rbs @argv: Array[String]
    # @rbs @environment: Hash[String, String]
    # @rbs @answers: Array[String]
    # @rbs @failure: String

    attr_reader :answers #: Array[String]
    # Why the last read failed, "" before it ends and when it went well.
    attr_reader :failure #: String

    #: (Carat::UseCases::ProgramRead, Array[String]) -> void
    def initialize(read, argv)
      @read = read
      @argv = argv
      @environment = {}
      @answers = []
      @failure = ""
    end

    #: () -> String
    def run
      answer = @read.read(@argv, @environment)
      @failure = answer.failure
      answer.text
    end

    #: (String) -> void
    def apply(result)
      @answers << result
    end
  end

  # Makes a directory and those above it.
  #: (String) -> Integer
  def self.make_dirs(path)
    return if File.directory?(path)
    make_dirs(File.dirname(path))
    Dir.mkdir(path)
  end

  # Reads the text through the real runner and the Spill port, and answers
  # what the read answered.
  #: (String) -> String
  def self.spilled(text)
    read_spill(Spill.new(text))
  end

  # Whether the child of the read of the text was killed when it ended.
  #: (String) -> bool
  def self.killed_by(text)
    spill = Spill.new(text)
    read_spill(spill)
    spill.reaped.length == 1 && spill.reaped[0]
  end

  # Reads through the real runner and the given Spill port.
  #: (Spill) -> String
  def self.read_spill(spill)
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    read = Carat::UseCases::ProgramRead.new(processes: spill, tasks: runner)
    job = Reading.new(read, ["git", "log"])
    runner.submit(as_task(job))
    i = 0
    while runner.running.length > 0 && i < 100
      runner.tick(0.0)
      i += 1
    end
    job.answers.empty? ? "none" : job.answers[0]
  end

  # The task as the port takes it, typed as the base class: a subclass
  # handed whole to submit meets the other kinds of task and widens the
  # parameter of every submit (docs/spinel-notes.md).
  #: (Carat::Domain::AsyncTask) -> Carat::Domain::AsyncTask
  def self.as_task(job)
    job
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_program_task")
    make_dirs(DIR)
    trusted = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")

    # Scenario "A program task answers the program's output": the task waits
    # for a tick, then the plugin is told the output, once.
    h = editor(trusted)
    h.processes.script("git log", "one commit\n")
    h.type(" pl")
    submitted = h.message
    id = submitted.sub("submitted ", "")
    t.assert_equal([true, 1, []], [submitted.start_with?("submitted "), h.tasks.pending, h.processes.captured], "a program submitted as a task starts at a tick, not during the request")
    h.wait
    t.assert_equal(["task #{id} ok \"one commit\\n\"", ["git log"], ["GIT_NO_LAZY_FETCH=1 GIT_ALLOW_PROTOCOL="], [false]], [h.message, h.processes.captured, h.processes.environments, h.processes.killed], "the result is the program's output, started with run_program's environment, its child not killed")

    # A program past its deadline is killed and named.
    h = editor(trusted)
    h.processes.time_out("git fetch")
    h.type(" pf")
    id = h.message.sub("submitted ", "")
    h.wait
    t.assert_equal(["task #{id} failed git ran past 2 seconds", [true]], [h.message, h.processes.killed], "a program past 2 seconds is killed and named, as run_program names it")

    # A program that cannot start is told apart from a slow one.
    h = editor(trusted)
    h.type(" ps")
    id = h.message.sub("submitted ", "")
    h.wait
    t.assert_equal("task #{id} failed cannot run svn", h.message, "a program that cannot start fails with cannot run")

    # Output that is not UTF-8 is refused.
    h = editor(trusted)
    h.processes.script("git blob", "\xff")
    h.type(" pb")
    id = h.message.sub("submitted ", "")
    h.wait
    t.assert_equal("task #{id} failed git answered bytes that are not UTF-8", h.message, "bytes that are not UTF-8 are refused")

    # The checks of run_program hold before the task starts.
    h = editor(trusted)
    h.type(" pp")
    t.assert_equal(["failed ./git: the program must be a name on the PATH", 0], [h.message, h.tasks.pending], "a program given by a path is refused")
    h.type(" pn")
    t.assert_equal(["failed no program to run", 0], [h.message, h.tasks.pending], "no program is refused")

    # Only under a root of language.trusted_roots.
    h = editor(Carat::Doubles::FixedConfig.defaults)
    h.type(" pl")
    t.assert_equal(["failed a program runs only under a root of language.trusted_roots", 0, []], [h.message, h.tasks.pending, h.processes.captured], "a program runs only under a trusted root")

    # At most 64 KiB, cut before a character, on the real runner.
    big = "a" * 70000
    t.assert_equal([65536, true], [spilled(big).bytesize, spilled(big).valid_encoding?], "output past 64 KiB is cut at the limit")
    wide = "x" + "é" * 40000
    cut = spilled(wide)
    t.assert_equal([65535, true], [cut.bytesize, cut.valid_encoding?], "a cut that would split a character stops before it")
    t.assert_equal("short\n", spilled("short\n"), "output under the limit is whole")
    t.assert_equal([true, false], [killed_by(big), killed_by("short\n")], "a read cut at the limit ends its child as killed, a whole one does not")

    # The deadline on the real runner over a manual clock: a child that
    # stays silent is killed at 2 seconds, not before.
    clock = Carat::Doubles::ManualClock.new
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    processes = Carat::Doubles::FakeProcesses.new
    processes.install("git")
    processes.time_out("git fetch")
    read = Carat::UseCases::ProgramRead.new(processes: processes, tasks: runner)
    job = Reading.new(read, ["git", "fetch"])
    runner.submit(as_task(job))
    runner.tick(0.0)
    clock.advance(1.9)
    runner.tick(0.0)
    t.assert_equal([1, [], ""], [runner.running.length, processes.killed, job.failure], "a silent child is waited for until the deadline")
    clock.advance(0.2)
    runner.tick(0.0)
    runner.tick(0.0)
    t.assert_equal([0, [true], "git ran past 2 seconds", [""]], [runner.running.length, processes.killed, job.failure, job.answers], "a silent child is killed at the deadline and the task ends")

    t.finish
  end
end

PluginsProgramTaskTest.main if __FILE__ == $0
