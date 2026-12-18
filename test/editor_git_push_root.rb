require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A push runs in the repository git finds, which may lie above the working
# directory, and that repository's own remote URL, url.insteadOf rewrites,
# and http and credential settings decide where the push goes. So the host's
# trusted-root check on a -C directory has to see that repository before the
# push starts, as it does for a pull: the git plugin asks the root alone
# first, then reads the filter drivers from it (a read the host holds to the
# trusted roots; a push runs no filter, so what it finds does not refuse the
# push), and asks the host to push only after both. A root that is not one
# clean absolute line, or that no trusted root covers, runs no push.
module EditorGitPushRootTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  POLICY = "-c core.hooksPath=/dev/null -c core.sshCommand=ssh -o BatchMode=yes -c credential.helper= -c core.askPass= -c push.gpgSign=false -c merge.verifySignatures=false -c gpg.program= -c gpg.ssh.program="
  PUSH = "#{SAFE} #{POLICY} push"
  ROOT = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  WORDS = "config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  CONFIG = "#{SAFE} -C /project --no-optional-locks #{WORDS}"
  CONFIG_OTHER = "#{SAFE} -C /other --no-optional-locks #{WORDS}"
  FILTER = "local\tfile:.git/config\tfilter.lfs.smudge git-lfs smudge -- %f\n"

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
    h.processes.script(CONFIG_OTHER, "")
    h.processes.script(PUSH, "Everything up-to-date\n")
    h.open("a.txt")
    h
  end

  # The captured git commands of the push, in order.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.ran(h)
    out = [""]
    out.clear
    h.processes.captured.each { |command| out << command if command == ROOT || command == CONFIG || command == CONFIG_OTHER || command == PUSH }
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_push_root")

    # Scenario "The root is read and checked before the push".
    h = editor("/project\n")
    h.type(":GitPush<CR>")
    h.wait
    t.assert_equal([[ROOT, CONFIG, PUSH], "git push done: Everything up-to-date"], [ran(h), h.message], "the root alone, the check from that root, then the push")
    h = editor("/project\n")
    h.type(" gp")
    h.wait
    t.assert_equal([ROOT, CONFIG, PUSH], ran(h), "the key takes the same road")

    # A filter driver does not stop a push, which runs none.
    h = editor("/project\n")
    h.processes.script(CONFIG, FILTER)
    h.type(":GitPush<CR>")
    h.wait
    t.assert_equal([ROOT, CONFIG, PUSH], ran(h), "a filter driver of the repository does not refuse the push")

    # Scenario "A root outside every trusted root runs no push".
    h = editor("/other\n")
    h.type(":GitPush<CR>")
    h.wait
    t.assert_equal([ROOT], ran(h), "the host refuses the check of a root that is not trusted, and no push follows")
    h = editor("/other\n")
    h.type(" gp")
    h.wait
    t.assert_equal([[ROOT], true], [ran(h), h.state.message_error], "the key is refused the same way, as an error")

    # Scenario "A push needs one clean root read first".
    ["", "/project\n/other\n", "/pro\nject\n", "project\n", "/project\n\n"].each do |answer|
      h = editor(answer)
      h.type(":GitPush<CR>")
      h.wait
      t.assert_equal([[ROOT], true, true], [ran(h), h.message.include?("repository root"), h.state.message_error], "the root answer #{answer.inspect} runs no check and no push, and the message says so as an error")
    end

    t.finish
  end
end

EditorGitPushRootTest.main if __FILE__ == $0
