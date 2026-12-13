require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A plugin holds at most 16 tasks, and git signs asks git with one task per
# buffer: buffers opened together, more than the plugin may hold, still each
# get their asks, the ones the host refused waiting for a task to end rather
# than being dropped.
module EditorGitSignsManyTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  BRANCH = "#{SAFE} symbolic-ref --short -q HEAD"
  FILES = 20

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_signs_many")

    # Scenario: Buffers opened together outnumber the plugin's tasks
    files = Carat::Doubles::MemoryFiles.new
    names = [""]
    names.clear
    FILES.times do |i|
      names << "f#{i}.txt"
      files.put("f#{i}.txt", "line #{i}\n")
    end
    files.put(".git/HEAD", "ref: refs/heads/main\n")
    files.put(".git/refs/heads/main", "1111111\n")
    files.put(".git/logs/HEAD", "one entry\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::GitSigns::Plugin.new])
    h.processes.install("git")
    h.processes.script(BRANCH, "main\n")
    h.open(names[0])
    h.wait
    names.drop(1).each { |name| h.assembly.runner.call(h.state, "tabedit #{name}") }
    20.times { h.wait }
    asked = 0
    names.each do |name|
      asked += 1 if h.processes.captured.include?("#{SAFE} cat-file blob HEAD:./#{name}")
    end
    t.assert_equal(FILES, asked, "every buffer opened together asks git for its text at HEAD, past the plugin's 16 tasks")

    t.finish
  end
end

EditorGitSignsManyTest.main if __FILE__ == $0
