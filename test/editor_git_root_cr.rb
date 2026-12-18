require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The diff, the blame, and the explorer's git state read the root git named
# as one line: the answer minus its one trailing line feed, holding no
# control character. A repository directory named with a trailing carriage
# return makes git print the path, CR, LF; stripping the CR as well would
# read a different directory than the one git named and run -C it. The
# answer is refused as no root, as the panel and the pull refuse it, and
# nothing runs after the question.
module EditorGitRootCrTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  ROOT = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  TREE_ROOT = "#{SAFE} -C /project --no-optional-locks rev-parse --show-toplevel"
  WORDS = "config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  ANSWERS = ["/project\r\n", "/project\r", "/project\r\r\n"]

  # An editor over x.txt in the directory with the diff and blame plugin and the
  # explorer, /project trusted, the root question answering the text.
  #: (String, String) -> Carat::Doubles::EditorHarness
  def self.editor(answer, directory)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(directory)
    files.put("#{directory}/x.txt", "one\ntwo\n")
    config = Carat::Doubles::FixedConfig.with_user("option.icons ascii\nlanguage.trusted_roots /project\n")
    plugins = [Carat::Plugins::Git::Plugin.new, Carat::Plugins::Explorer::Plugin.new]
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 100, plugins: plugins)
    h.processes.install("git")
    h.processes.script(ROOT, answer)
    h.processes.script(TREE_ROOT, answer)
    h.open("x.txt")
    h
  end

  # How many git commands after a root question ran.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.later(h)
    count = 0
    h.processes.captured.each { |command| count += 1 if command != ROOT && command != TREE_ROOT }
    count
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_root_cr")

    # Scenario "A root answer ending in a carriage return runs nothing more".
    # Scenario "A root answer holding a control character runs nothing more".
    ANSWERS.each do |answer|
      [[" gd", "diff"], [" gb", "blame"]].each do |pair|
        h = editor(answer, "/project/sub")
        h.type(pair[0].to_s)
        h.wait
        t.assert_equal([0, true, 0], [later(h), h.message.include?("repository root"), h.state.tab.floats.count + h.window_count - 1], "the #{pair[1]} takes the root answer #{answer.inspect} for no root, runs nothing after it and says so")
      end

      h = editor(answer, "/project")
      h.type(" e")
      h.wait
      t.assert_equal(0, later(h), "the explorer takes the root answer #{answer.inspect} for no root and runs nothing after it")
    end

    t.finish
  end
end

EditorGitRootCrTest.main if __FILE__ == $0
