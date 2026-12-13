require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A fast-forward pull rewrites the work tree, so git runs a smudge or
# process filter driver the repository's own configuration names. After the
# read of the root, the git plugin reads the filter drivers from that root
# and asks the host to pull only while the repository's own file, a file it
# includes, or config.worktree sets none; with no root read it asks for
# nothing more (test/editor_git_pull_root.rb). A refused pull runs no git pull and says which
# key refused it; the user's own global filter does not.
module EditorGitPullFiltersTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  POLICY = "-c core.hooksPath=/dev/null -c core.sshCommand=ssh -o BatchMode=yes -c credential.helper= -c core.askPass= -c push.gpgSign=false -c merge.verifySignatures=false -c gpg.program= -c gpg.ssh.program="
  PULL = "#{SAFE} #{POLICY} pull --ff-only --no-edit"
  BEFORE = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  WORDS = "config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  CONFIG = "#{SAFE} -C /project --no-optional-locks #{WORDS}"
    LOCAL = "local\tfile:.git/config\tfilter.lfs.smudge git-lfs smudge -- %f\n"

  # A trusted editor over a.txt in a repository at /project whose
  # configuration answers the text for the filter keys.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.editor(config)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    configuration = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: configuration, rows: 24, cols: 80, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(BEFORE, "/project\n")
    h.processes.script(CONFIG, config)
    h.processes.script(PULL, "Already up to date.\n")
    h.open("a.txt")
    h
  end

  # The captured git commands that are the root read, the check, and the
  # pull, in order.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.ran(h)
    out = [""]
    out.clear
    h.processes.captured.each { |command| out << command if command == BEFORE || command == CONFIG || command == PULL }
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_pull_filters")

    # Scenario "A filter driver refuses the pull".
    h = editor(LOCAL)
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal([[BEFORE, CONFIG], true, true], [ran(h), h.message.include?("filter.lfs.smudge"), h.state.message_error], "the root and the check ran, no pull after them, and the message names the key as an error")

    # The key refuses the same way.
    h = editor(LOCAL)
    h.type(" gl")
    h.wait
    t.assert_equal([[BEFORE, CONFIG], true], [ran(h), h.message.include?("filter.lfs.smudge")], "<leader>gl is refused as the command is")

    # A filter of a file the repository includes or of config.worktree.
    ["local\tfile:.git/extra\tfilter.x.process cat\n", "worktree\tfile:.git/config.worktree\tfilter.x.clean cat\n"].each do |config|
      h = editor(config)
      h.type(":GitPull<CR>")
      h.wait
      t.assert_equal([BEFORE, CONFIG], ran(h), "#{config.inspect} refuses the pull")
    end

    # A key holding an escape is shown safe.
    h = editor("local\tfile:.git/config\tfilter.a\e[31m.clean cat\n")
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal([false, [BEFORE, CONFIG]], [h.message.include?("\e"), ran(h)], "no escape of the key reaches the message")

    # Scenario "The user's own configuration does not refuse the pull".
    ["global\tfile:/home/me/.gitconfig\tfilter.lfs.smudge git-lfs smudge -- %f\n", "system\tfile:/etc/gitconfig\tfilter.lfs.clean git-lfs clean -- %f\n", "command\tcommand line:\tfilter.x.clean cat\n", "local\tfile:.git/config\tremote.origin.partialclonefilter blob:none\n", ""].each do |config|
      h = editor(config)
      h.type(":GitPull<CR>")
      h.wait
      t.assert_equal([BEFORE, CONFIG, PULL], ran(h), "the pull runs after the check for #{config.inspect}")
    end

    # With no root read the pull is refused before any check.
    h = editor(LOCAL)
    h.processes.script(BEFORE, "")
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal([BEFORE], ran(h), "with no root no check and no pull run")

    # A push runs no filter: it reads the root and the check for the host's
    # trusted-root check only, and a filter it finds does not refuse it
    # (test/editor_git_push_root.rb).
    h = editor(LOCAL)
    h.type(":GitPush<CR>")
    h.wait
    t.assert_equal([BEFORE, CONFIG], ran(h), "a push reads the root and the check, and no filter refuses it")

    t.finish
  end
end

EditorGitPullFiltersTest.main if __FILE__ == $0
