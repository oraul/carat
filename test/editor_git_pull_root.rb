require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A pull runs in the repository git finds, which may lie above the working
# directory, so the host's trusted-root check on a -C directory has to see
# that repository before the pull starts. The git plugin asks the root
# alone first (`rev-parse --show-toplevel`) and refuses the pull, with a
# message and no other git, when the answer is not exactly one absolute
# path; HEAD is a separate task, read from that root, whose failure (a
# repository with no commit yet) leaves the pull running without the
# comparison of the buffers' files. A root outside every trusted root is
# refused by the host at the filter check, so no pull runs there either.
module EditorGitPullRootTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  POLICY = "-c core.hooksPath=/dev/null -c core.sshCommand=ssh -o BatchMode=yes -c credential.helper= -c core.askPass= -c push.gpgSign=false -c merge.verifySignatures=false -c gpg.program= -c gpg.ssh.program="
  PULL = "#{SAFE} #{POLICY} pull --ff-only --no-edit"
  ROOT = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  WORDS = "config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  CONFIG = "#{SAFE} -C /project --no-optional-locks #{WORDS}"
  CONFIG_HERE = "#{SAFE} --no-optional-locks #{WORDS}"
  CONFIG_OTHER = "#{SAFE} -C /other --no-optional-locks #{WORDS}"
  HEAD = "#{SAFE} -C /project --no-optional-locks rev-parse --verify --quiet HEAD"
  OLD = "1111111111111111111111111111111111111111"

  # A trusted editor over a.txt whose root answer is the text.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.editor(root)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    configuration = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: configuration, rows: 24, cols: 80, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(ROOT, root)
    h.processes.script(CONFIG, "")
    h.processes.script(CONFIG_HERE, "")
    h.processes.script(CONFIG_OTHER, "")
    h.processes.script(HEAD, "#{OLD}\n")
    h.processes.script(PULL, "Already up to date.\n")
    h.open("a.txt")
    h
  end

  # The captured git commands of the pull, in order.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.ran(h)
    out = [""]
    out.clear
    h.processes.captured.each { |command| out << command if command == ROOT || command == CONFIG || command == CONFIG_HERE || command == CONFIG_OTHER || command == HEAD || command == PULL }
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_pull_root")

    # Scenario "The root is asked alone, then the check, then HEAD".
    h = editor("/project\n")
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal([ROOT, CONFIG, HEAD, PULL], ran(h), "the root alone, the check and HEAD from that root, then the pull")

    # Scenario "A repository with no commit yet still pulls".
    h = editor("/project\n")
    h.processes.script(HEAD, "")
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal([ROOT, CONFIG, HEAD, PULL], ran(h), "a HEAD that does not resolve does not drop the check of the root")

    # Scenario "A pull needs one clean root read first".
    # A root that is not one clean absolute line refuses the pull.
    ["", "/project\n/other\n", "/pro\nject\n", "project\n", "/project\n\n"].each do |answer|
      h = editor(answer)
      h.type(":GitPull<CR>")
      h.wait
      t.assert_equal([[ROOT], true, true], [ran(h), h.message.include?("repository root"), h.state.message_error], "the root answer #{answer.inspect} runs no check and no pull, and the message says so as an error")
    end
    h = editor("/project\n")
    h.processes.script(ROOT, "")
    h.type(" gl")
    h.wait
    t.assert_equal([[ROOT], true], [ran(h), h.message.include?("repository root")], "an empty root read refuses the key's pull too")

    # Scenario "A root outside every trusted root runs no pull".
    h = editor("/other\n")
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal([ROOT], ran(h), "the host refuses the check of a root that is not trusted, and no pull follows")

    t.finish
  end
end

EditorGitPullRootTest.main if __FILE__ == $0
