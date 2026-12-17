require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A pull that moved HEAD changed files under the editor's buffers: the git
# plugin reads the repository root and HEAD before the pull and HEAD after
# it, lists the files that differ between the two with a read-only diff,
# and asks the host to mark the open buffers of those files as changed on
# disk, which leaves each modified, as a deleted file's buffer is, so a
# write or a quit asks first and :e! reads the file again. git_signs, told
# by the host that the job ended, reads the branch, its counts, and the
# text at HEAD again, so the marks of the buffer follow the new HEAD. A
# pull that cannot fast-forward ends with its status and marks nothing, and
# so does a pull that left HEAD where it was, a HEAD git answered in
# anything but a full object name, and a path that leaves the repository.
module EditorGitPullBuffersTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  POLICY = "-c core.hooksPath=/dev/null -c core.sshCommand=ssh -o BatchMode=yes -c credential.helper= -c core.askPass= -c push.gpgSign=false -c merge.verifySignatures=false -c gpg.program= -c gpg.ssh.program="
  PULL = "#{SAFE} #{POLICY} pull --ff-only --no-edit"
  BRANCH = "#{SAFE} symbolic-ref --short -q HEAD"
  COUNTS = "#{SAFE} rev-list --left-right --count HEAD...@{upstream}"
  ROOT = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  BEFORE = "#{SAFE} -C /project --no-optional-locks rev-parse --verify --quiet HEAD"
  AFTER = "#{SAFE} -C /project --no-optional-locks rev-parse HEAD"
  OLD = "1111111111111111111111111111111111111111"
  NEW = "2222222222222222222222222222222222222222"
  DIFF = "#{SAFE} -C /project --no-optional-locks diff --name-only -z --no-renames --no-ext-diff --no-textconv #{OLD} #{NEW} --"

  # The segment of git_signs, "" for none.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.segment(h)
    segments = h.assembly.plugin_ui.segments
    segments.key?("git_signs") ? segments["git_signs"].to_s : ""
  end

  # A trusted editor in a repository on branch main with a.txt, b.txt, and
  # sub/d.txt open and c.txt not, a pull that moved HEAD scripted: the
  # files a.txt, sub/d.txt, and c.txt differ between the two HEADs.
  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    files.put("b.txt", "two\n")
    files.put("c.txt", "three\n")
    files.put("sub/d.txt", "four\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Git::Plugin.new, Carat::Plugins::GitSigns::Plugin.new])
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    h.processes.script(COUNTS, "0\t2\n")
    h.processes.script(ROOT, "/project\n")
    h.processes.script(BEFORE, "#{OLD}\n")
    h.processes.script(AFTER, "#{NEW}\n")
    h.processes.script(DIFF, "a.txt\0sub/d.txt\0c.txt\0")
    h.processes.script(PULL, "Updating #{OLD}..#{NEW}\n")
    h.open("a.txt")
    h.wait
    h.type(":e b.txt<CR>")
    h.type(":e sub/d.txt<CR>")
    h
  end

  # Whether the listed buffer of the path is modified.
  #: (Carat::Doubles::EditorHarness, String) -> bool
  def self.modified?(h, path)
    list = h.assembly.buffers
    i = 0
    while i < list.count
      b = list.buffer_at(i)
      return b.modified? if b.path == path
      i += 1
    end
    false
  end

  # The paths of a.txt, b.txt, and sub/d.txt that are modified.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.marked(h)
    out = [""]
    out.clear
    ["a.txt", "b.txt", "sub/d.txt"].each { |path| out << path if modified?(h, path) }
    out
  end

  # The git commands run that are the HEAD reads and the diff, in order.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.reads(h)
    out = [""]
    out.clear
    h.processes.captured.each { |command| out << command if command == ROOT || command == BEFORE || command == AFTER || command == DIFF }
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_pull_buffers")

    # Scenario "A pull that moved HEAD marks the buffers of its files".
    # Scenario "Buffers of the paths become modified".
    h = editor
    t.assert_equal([], marked(h), "no buffer is modified before the pull")
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal([ROOT, BEFORE, AFTER, DIFF], reads(h), "git is asked for HEAD before, the pull runs, then HEAD after and the files that differ")
    t.assert_equal(["a.txt", "sub/d.txt"], marked(h), "the open buffers of the files the pull changed are marked changed on disk, one of a subdirectory too, and a buffer of an unchanged file is not")
    t.assert_equal(["git: 2 open buffers changed on disk, :e! reloads them", false], [h.message, h.state.message_error], "the message names how many and how to read them again")
    h.type(":q<CR>")
    t.assert_equal(true, h.message.start_with?("E37"), "a marked buffer is not left without asking")
    wired = h.assembly.wiring
    t.assert_equal([true, true], [wired.held("git_requests", "buffers").equal?(h.assembly.buffers), wired.held("events", "buffers").equal?(h.assembly.buffers)], "the git requests mark the buffers of the one list the events watch")

    # Scenario "One buffer is said in the singular".
    h = editor
    h.processes.script(DIFF, "b.txt\0")
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal([["b.txt"], "git: 1 open buffer changed on disk, :e! reloads it"], [marked(h), h.message], "one buffer is one buffer")

    # Scenario "The signs and the counts follow the new HEAD".
    h = editor
    h.wait
    t.assert_equal("± main ↓2", segment(h), "the segment shows the commits behind before the pull")
    h.processes.script(COUNTS, "0\t0\n")
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal("± main", segment(h), "the segment reads the counts again when the pull ends")

    # Scenario "A pull that cannot fast-forward marks nothing".
    h = editor
    h.processes.script(PULL, "fatal: Not possible to fast-forward, aborting.\n")
    h.processes.exit_with(PULL, 128)
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal(["git pull failed with status 128: fatal: Not possible to fast-forward, aborting.", true], [h.message, h.state.message_error], "the status and the last line are shown as an error")
    t.assert_equal([[ROOT, BEFORE], []], [reads(h), marked(h)], "HEAD is not read again and no buffer is marked")

    # Scenario "HEAD that did not move or is not an object name marks nothing".
    h = editor
    h.processes.script(AFTER, "#{OLD}\n")
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal([[ROOT, BEFORE, AFTER], []], [reads(h), marked(h)], "the same HEAD lists no file and marks no buffer")

    # Scenario "A HEAD that is not an object name is not used".
    h = editor
    h.processes.script(AFTER, "not a name\n")
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal([[ROOT, BEFORE, AFTER], []], [reads(h), marked(h)], "an answer that is not a full object name lists no file")
    h = editor
    h.processes.script(BEFORE, "")
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal([[ROOT, BEFORE], []], [reads(h), marked(h)], "no HEAD before the pull, no comparison")

    # Scenario "A path that leaves the repository marks nothing".
    h = editor
    h.processes.script(DIFF, "../a.txt\0/project/a.txt\0sub/../b.txt\0")
    h.type(":GitPull<CR>")
    h.wait
    t.assert_equal([], marked(h), "an absolute path and a path with .. are not read as a file of the repository")

    # Scenario "The key pulls the same way".
    h = editor
    h.type(" gl")
    h.wait
    t.assert_equal(["a.txt", "sub/d.txt"], marked(h), "<leader>gl marks the buffers as the command does")

    t.finish
  end
end

EditorGitPullBuffersTest.main if __FILE__ == $0
