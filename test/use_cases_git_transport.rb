require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Push and pull are one dedicated host request that takes the word push or
# pull and nothing else: the host builds `git push` and `git pull
# --ff-only --no-edit` itself, so no remote, URL, or refspec of a plugin
# reaches the argv, runs it as a job on the async port, shows its lines as
# untrusted text and its exit status, and runs one at a time, only under a
# trusted root. The policy words of the argv and the environment of the job
# are the test of use_cases_git_transport_env.
module UseCasesGitTransportTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  POLICY = "-c core.hooksPath=/dev/null -c core.sshCommand=ssh -o BatchMode=yes -c credential.helper= -c core.askPass= -c push.gpgSign=false -c merge.verifySignatures=false -c gpg.program= -c gpg.ssh.program="
  PUSH = "#{SAFE} #{POLICY} push"
  PULL = "#{SAFE} #{POLICY} pull --ff-only --no-edit"

  # A test plugin that asks the host to push or pull, to prove the request
  # with no panel in between.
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

    # "ok" when the host started the job, else its message.
    #: (String) -> String
    def send_word(word)
      host = @host
      return "no host" if host.nil?
      response = host.transport(word)
      response.ok ? "ok" : response.message
    end
  end

  # A trusted editor over a.txt, the syncer woken.
  #: (String, Syncer) -> Carat::Doubles::EditorHarness
  def self.editor(roots, syncer)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots #{roots}\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [syncer])
    h.processes.install("git")
    h.open("a.txt")
    h.type(" kw")
    h
  end

  # The words of a git command that are not the safety and policy words:
  # the policy words of use_cases_git_transport_env dropped, then -c and the
  # setting after it, so the program, its subcommand, and its options
  # remain.
  #: (String) -> Array[String]
  def self.words(command)
    out = [""]
    out.clear
    all = command.sub("#{POLICY} ", "").split(" ")
    i = 0
    while i < all.length
      if all[i] == "-c"
        i += 2
      else
        out << all[i].to_s
        i += 1
      end
    end
    out
  end

  # The git commands run that are a push or a pull, as their remaining
  # words, in order.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.runs(h)
    out = [""]
    out.clear
    h.processes.captured.each do |command|
      kept = words(command)
      out << kept.join(" ") if kept.include?("push") || kept.include?("pull")
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_git_transport")
    t.assert_equal([2, true], [Carat::PluginApi::MAJOR, Carat::PluginApi::MINOR >= 20], "the plugin API has 2.20, the version that adds the push and pull request")

    # Scenario "The host builds the argv of a push and of a pull".
    syncer = Syncer.new
    h = editor("/project", syncer)
    h.processes.script(PUSH, "unused\n")
    t.assert_equal(["ok", 1], [syncer.send_word("push"), h.tasks.pending], "the word push starts one job")
    h.wait
    t.assert_equal(["git push"], runs(h), "git runs push with no remote, URL, or refspec")
    t.assert_equal("ok", syncer.send_word("pull"), "the word pull starts a job once the push ended")
    h.wait
    t.assert_equal(["git push", "git pull --ff-only --no-edit"], runs(h), "a pull is fast-forward only and never opens an editor")
    t.assert_equal(true, h.processes.captured[0].start_with?("git -c protocol.ext.allow=never -c core.fsmonitor=false "), "the argv starts with the safety words")

    # Scenario "A word that is not push or pull is refused".
    syncer = Syncer.new
    h = editor("/project", syncer)
    refused = [
      "A transport takes the word push or pull",
      "A transport takes the word push or pull",
      "A transport takes the word push or pull",
      "A transport takes the word push or pull",
      "A transport takes the word push or pull",
      "A transport takes the word push or pull",
      "A transport takes the word push or pull"
    ]
    got = [syncer.send_word("push origin main"), syncer.send_word("origin"), syncer.send_word("ext::sh -c evil"), syncer.send_word("--receive-pack=evil"), syncer.send_word("pull --rebase"), syncer.send_word(""), syncer.send_word("PUSH")]
    t.assert_equal(refused, got, "a remote, a URL, a refspec, an option, an empty word, or another spelling is refused")
    t.assert_equal([0, []], [h.tasks.pending, h.processes.captured], "a refused word starts no job and runs no git")

    # Scenario "The job shows its lines and its status".
    syncer = Syncer.new
    h = editor("/project", syncer)
    h.processes.script(PULL, "Already up to date.\n")
    syncer.send_word("pull")
    h.wait
    t.assert_equal(["git pull done: Already up to date.", false], [h.message, h.state.message_error], "the last line and the exit status are shown when the job ends")
    syncer = Syncer.new
    h = editor("/project", syncer)
    h.processes.script(PULL, "fatal: Not possible to fast-forward, aborting.\n")
    h.processes.exit_with(PULL, 128)
    syncer.send_word("pull")
    h.wait
    t.assert_equal(["git pull failed with status 128: fatal: Not possible to fast-forward, aborting.", true], [h.message, h.state.message_error], "a pull that cannot fast-forward ends with its status as an error")
    syncer = Syncer.new
    h = editor("/project", syncer)
    h.processes.script(PUSH, "remote: \e[31mred\e[0m ‮end\n")
    syncer.send_word("push")
    h.wait
    t.assert_equal(false, h.message.include?("\e"), "an escape of the job's output does not reach the message")

    # Scenario "One push or pull runs at a time".
    syncer = Syncer.new
    h = editor("/project", syncer)
    t.assert_equal("ok", syncer.send_word("push"), "the first request starts")
    t.assert_equal(["A push or pull is already running", 1], [syncer.send_word("pull"), h.tasks.pending], "a second request while the first has not ended is refused and starts no second job")
    h.wait
    t.assert_equal(["git push"], runs(h), "only the first ran")

    # Scenario "A push or a pull runs only under a trusted root".
    syncer = Syncer.new
    h = editor("/other", syncer)
    t.assert_equal(["a program runs only under a root of language.trusted_roots", [], 0], [syncer.send_word("push"), h.processes.captured, h.tasks.pending], "outside a trusted root the request starts nothing")

    t.finish
  end
end

UseCasesGitTransportTest.main if __FILE__ == $0
