require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A push or a pull started while a pull runs is refused by the plugin
# before it resets anything: the host would refuse its transport request
# too ("A push or pull is already running"), but a plugin that had already
# cleared the running pull's HEAD and root would end that pull with no
# comparison, and the buffers of the files it changed would never be
# marked. The refusal runs no git at all, and the first pull, when it ends,
# marks its buffers as it would have with no second command. The pull job is
# held by the process double and the editor runs over the real runner.
module EditorGitTransportBusyTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  POLICY = "-c core.hooksPath=/dev/null -c core.sshCommand=ssh -o BatchMode=yes -c credential.helper= -c core.askPass= -c push.gpgSign=false -c merge.verifySignatures=false -c gpg.program= -c gpg.ssh.program="
  PULL = "#{SAFE} #{POLICY} pull --ff-only --no-edit"
  ROOT = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  CONFIG = "#{SAFE} -C /project --no-optional-locks config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  BEFORE = "#{SAFE} -C /project --no-optional-locks rev-parse --verify --quiet HEAD"
  AFTER = "#{SAFE} -C /project --no-optional-locks rev-parse HEAD"
  OLD = "1111111111111111111111111111111111111111"
  NEW = "2222222222222222222222222222222222222222"
  DIFF = "#{SAFE} -C /project --no-optional-locks diff --name-only -z --no-renames --no-ext-diff --no-textconv #{OLD} #{NEW} --"
  BUSY = "git: A push or pull is already running"

  # The editor over the real runner with readers for the doubles.
  class Rig
    attr_reader :processes #: Carat::Doubles::FakeProcesses
    attr_reader :assembly #: Carat::Adapters::EditorAssembly

    #: (terminal: Carat::Doubles::FakeTerminal, processes: Carat::Doubles::FakeProcesses, assembly: Carat::Adapters::EditorAssembly) -> void
    def initialize(terminal:, processes:, assembly:)
      @terminal = terminal
      @processes = processes
      @assembly = assembly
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

    # Idle ticks, count of them.
    #: (Integer) -> void
    def idle(count)
      i = 0
      while i < count
        pump
        i += 1
      end
    end

    # Idle ticks until the buffer of a.txt is modified, at most 60.
    #: () -> void
    def settle
      i = 0
      while i < 60 && !marked?
        pump
        i += 1
      end
    end

    # Whether the listed buffer of a.txt is modified.
    #: () -> bool
    def marked?
      list = @assembly.buffers
      i = 0
      while i < list.count
        b = list.buffer_at(i)
        return b.modified? if b.path == "a.txt"
        i += 1
      end
      false
    end

    #: () -> String
    def message
      @assembly.state.message
    end

    #: () -> bool
    def error?
      @assembly.state.message_error
    end

    #: () -> void
    def pump
      @assembly.controller.pump(@assembly.state)
      @assembly.render(24, 80)
    end
  end

  # The editor over a.txt in a trusted repository whose pull job is held,
  # the files a.txt differing between the two HEADs.
  #: () -> Rig
  def self.rig
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    clock = Carat::Doubles::ManualClock.new
    terminal = Carat::Doubles::FakeTerminal.new(clock: clock, rows: 24, cols: 80)
    processes = Carat::Doubles::FakeProcesses.new
    processes.install("git")
    processes.script(ROOT, "/project\n")
    processes.script(CONFIG, "")
    processes.script(BEFORE, "#{OLD}\n")
    processes.script(AFTER, "#{NEW}\n")
    processes.script(DIFF, "a.txt\0")
    processes.hold(PULL)
    runner = Carat::Drivers::FiberRunner.new(clock: clock)
    config = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n"))
    assembly = Carat::Adapters::EditorAssembly.new(terminal: terminal, clock: clock, files: files, config: config, processes: processes, messages: Carat::Doubles::MemoryQueue.new, completions: Carat::Doubles::FixedCompletions.new, tasks: runner, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [Carat::Plugins::Git::Plugin.new])
    r = Rig.new(terminal: terminal, processes: processes, assembly: assembly)
    assembly.screen_presenter.enter
    assembly.open("a.txt")
    r
  end

  # A pull running, held, then the keys typed: what git was asked, the
  # message, whether it is an error, and whether a.txt is marked once the
  # pull ends.
  #: (String) -> Array[untyped] # the rows read are mixed
  def self.second(keys)
    r = rig
    r.type(":GitPull<CR>")
    r.until_asked(4)
    asked = r.processes.captured.length
    r.type(keys)
    r.idle(10)
    refused = [r.processes.captured.length - asked, r.message, r.error?]
    r.processes.release(PULL, "Updating #{OLD}..#{NEW}\n")
    r.settle
    [refused, r.marked?]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_transport_busy")

    # Scenario "A push or pull while a pull runs is refused and the pull still marks".
    r = rig
    r.type(":GitPull<CR>")
    r.until_asked(4)
    t.assert_equal([ROOT, CONFIG, BEFORE, PULL], r.processes.captured, "the pull reads the root and HEAD, then runs as a job that waits")
    t.assert_equal(false, r.marked?, "no buffer is marked while the pull runs")
    r.processes.release(PULL, "Updating #{OLD}..#{NEW}\n")
    r.settle
    t.assert_equal(true, r.marked?, "with no second command the pull's end marks the buffer of its file")
    t.assert_equal([[0, BUSY, true], true], second(":GitPush<CR>"), "a push while the pull runs asks no git, says so as an error, and the pull marks its buffer")
    t.assert_equal([[0, BUSY, true], true], second(":GitPull<CR>"), "a second pull asks no git either and the first still marks its buffer")
    t.assert_equal([[0, BUSY, true], true], second(" gp"), "<leader>gp is refused the same way")
    t.assert_equal([[0, BUSY, true], true], second(" gl"), "<leader>gl is refused the same way")

    # The listener of a job is given its id once and says itself whether it
    # is the running job of an id for an owner: the cancel and the busy
    # check of the git requests ask it, and read no id off it.
    a = r.assembly
    router = Carat::UseCases::PluginRouter.new(state: a.state, registry: a.registry, plugin_ui: a.plugin_ui)
    listener = Carat::UseCases::CommitListener.new(state: a.state, router: router, events: a.events, owner: "git", label: "git push", refresh: true)
    listener.numbered(3)
    t.assert_equal([true, false, false], [listener.runs?(3, "git"), listener.runs?(3, "other"), listener.runs?(4, "git")], "a listener runs the job of its own id for its own plugin alone")
    listener.stop
    t.assert_equal(false, listener.runs?(3, "git"), "a listener that stopped runs no job")

    t.finish
  end
end

EditorGitTransportBusyTest.main if __FILE__ == $0
