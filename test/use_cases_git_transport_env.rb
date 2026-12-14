require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/drivers/process_runner"
require_relative "../carat/drivers/runtime_queue"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The push and the pull are the two programs that may reach a remote, so
# they get the one environment and the one set of policy words no other
# program has: GIT_ALLOW_PROTOCOL set to https:ssh (file, git, and ext
# stay refused), no terminal prompt (GIT_TERMINAL_PROMPT 0), the four
# variables that name a program git would run for the connection removed
# from the child's environment, and a command line that turns the hooks,
# the ssh command, the credential helper, the askpass program, the signing,
# and the gpg programs off, which outranks the repository's own
# configuration. Every other program keeps the empty GIT_ALLOW_PROTOCOL
# that allows no transport. The process port removes a variable whose name
# is given with a leading minus, shown here the way the double records it.
# A helper or an upload-pack the repository's configuration names, a
# NAME:: URL, and a hook are refused by the allow list and the command
# line words, which this test pins as the argv the host builds: git itself
# is not run.
module UseCasesGitTransportEnvTest
  POLICY = "-c protocol.ext.allow=never -c core.fsmonitor=false -c core.hooksPath=/dev/null -c core.sshCommand=ssh -o BatchMode=yes -c credential.helper= -c core.askPass= -c push.gpgSign=false -c merge.verifySignatures=false -c gpg.program= -c gpg.ssh.program="
  PUSH = "git #{POLICY} push"
  PULL = "git #{POLICY} pull --ff-only --no-edit"
  ENVIRONMENT = "GIT_NO_LAZY_FETCH=1 GIT_ALLOW_PROTOCOL=https:ssh GIT_TERMINAL_PROMPT=0 -GIT_SSH_COMMAND= -GIT_SSH= -GIT_ASKPASS= -SSH_ASKPASS="
  PROGRAM = "GIT_NO_LAZY_FETCH=1 GIT_ALLOW_PROTOCOL="

  # A test plugin that pushes, pulls, commits, and runs a program through
  # the host.
  class Syncer < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?

    #: () -> void
    def initialize
      @host = nil
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "syncer", version: "1.0.0", api_version: Carat::PluginApi::VERSION,
        actions: { "plugin.syncer.wake" => "Activate the plugin" },
        commands: {},
        bindings: ["keymap.normal <leader>kw plugin.syncer.wake"],
        events: [], options: [], option_types: {}, filetypes: []
      )
    end

    #: (Carat::PluginApi::Host) -> void
    def activate(host)
      @host = host
    end

    # "ok" when the host started the push or the pull, else its message.
    #: (String) -> String
    def send_word(word)
      host = @host
      return "no host" if host.nil?
      response = host.transport(word)
      response.ok ? "ok" : response.message
    end

    # "ok" when the host started the commit, else its message.
    #: (String) -> String
    def send_commit(message)
      host = @host
      return "no host" if host.nil?
      response = host.commit(message)
      response.ok ? "ok" : response.message
    end

    # Runs the program through the blocking request.
    #: (Array[String]) -> bool
    def run(argv)
      host = @host
      return false if host.nil?
      host.run_program(argv).ok
    end
  end

  # A trusted editor over a.txt, the syncer woken, git and echo installed.
  #: (Syncer) -> Carat::Doubles::EditorHarness
  def self.editor(syncer)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [syncer])
    h.processes.install("git")
    h.processes.install("echo")
    h.open("a.txt")
    h.type(" kw")
    h
  end

  # What a child sees of four variables, one letter for each that is set.
  SEEN = "printf %s \"${GIT_SSH_COMMAND+a}${GIT_SSH+b}${GIT_ASKPASS+c}${SSH_ASKPASS+d}:${GIT_ALLOW_PROTOCOL}\""

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_git_transport_env")

    # Scenario "The two programs carry the policy words and the environment".
    syncer = Syncer.new
    h = editor(syncer)
    syncer.send_word("push")
    h.wait
    syncer.send_word("pull")
    h.wait
    t.assert_equal([PUSH, PULL], h.processes.captured, "the push and the pull carry the safety words and the policy words on the command line")
    t.assert_equal([ENVIRONMENT, ENVIRONMENT], h.processes.environments, "both run with https and ssh allowed, no prompt, and the ssh and askpass variables removed")

    # Scenario "Every other program keeps an empty GIT_ALLOW_PROTOCOL".
    # Scenario "Only the push and the pull allow https and ssh".
    syncer = Syncer.new
    h = editor(syncer)
    syncer.send_commit("x")
    h.wait
    t.assert_equal(true, syncer.run(["echo", "a"]), "a program the plugin runs starts")
    t.assert_equal(["#{PROGRAM} GIT_EDITOR=true", PROGRAM], [h.processes.environments[0], h.processes.environments[1]], "the commit and a generic program allow no transport, and neither removes a variable")
    syncer.send_word("push")
    h.wait
    syncer.run(["echo", "b"])
    t.assert_equal([ENVIRONMENT, PROGRAM], [h.processes.environments[2], h.processes.environments[3]], "a program after a push is back to an empty GIT_ALLOW_PROTOCOL")

    # Scenario "The driver removes a variable of the editor's environment". Over a
    # real child: the variables are set in the editor's own environment, so
    # a program they name would run, and the child must not see them.
    names = ["GIT_SSH_COMMAND", "GIT_SSH", "GIT_ASKPASS", "SSH_ASKPASS"]
    saved = [ENV["GIT_SSH_COMMAND"], ENV["GIT_SSH"], ENV["GIT_ASKPASS"], ENV["SSH_ASKPASS"]]
    names.each { |name| ENV[name] = "planted" }
    runner = Carat::Drivers::ProcessRunner.new(messages: Carat::Drivers::RuntimeQueue.new)
    plain = { "GIT_ALLOW_PROTOCOL" => "" }
    scrubbed = { "GIT_ALLOW_PROTOCOL" => "https:ssh", "-GIT_SSH_COMMAND" => "", "-GIT_SSH" => "", "-GIT_ASKPASS" => "", "-SSH_ASKPASS" => "" }
    t.assert_equal("abcd:", runner.capture(["sh", "-c", SEEN], plain).to_s, "without the removal the child sees the four variables of the editor's environment")
    t.assert_equal(":https:ssh", runner.capture(["sh", "-c", SEEN], scrubbed).to_s, "with the removal the child sees none of them and the protocols given")
    names.each_with_index do |name, i|
      saved_value = saved[i]
      if saved_value.nil?
        ENV.delete(name)
      else
        ENV[name] = saved_value.to_s
      end
    end

    t.finish
  end
end

UseCasesGitTransportEnvTest.main if __FILE__ == $0
