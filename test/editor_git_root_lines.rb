require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git panel and the explorer's git state run every later command from
# the repository root, so the root question's answer is read whole: exactly
# one absolute line holding no control character. An answer of two lines is
# no root, and its first line is never taken for one, as it names another
# directory than the repository git found. The panel says the repository
# could not be read and the explorer shows no mark; nothing runs after the
# question.
module EditorGitRootLinesTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  PANEL_ROOT = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  TREE_ROOT = "#{SAFE} -C /project --no-optional-locks rev-parse --show-toplevel"
  WORDS = "config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$"
  CONFIG = "#{SAFE} -C /trusted/x --no-optional-locks #{WORDS}"
  STATUS = "#{SAFE} -C /trusted/x --no-optional-locks status --porcelain -z --untracked-files=all"
  CHANGES = " M b.rb\0?? d.txt\0"
  ANSWERS = ["/trusted/x\ny\n", "/trusted/x\n\n", "/trusted/x\ny", "/trusted/\u0001x\n", "/trusted/x\ry\n"]

  # An editor over a.md with the panel and the explorer, /trusted trusted,
  # the root question answering the text for both.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.editor(answer)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.md", "alpha\n")
    files.put("b.rb", "puts 1\n")
    files.put("d.txt", "d\n")
    config = Carat::Doubles::FixedConfig.with_user("option.icons ascii\nlanguage.trusted_roots /project /trusted\n")
    plugins = [Carat::Plugins::Git::Plugin.new, Carat::Plugins::Explorer::Plugin.new]
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: plugins)
    h.processes.install("git")
    h.processes.script(PANEL_ROOT, answer)
    h.processes.script(TREE_ROOT, answer)
    h.processes.script(CONFIG, "")
    h.processes.script(STATUS, CHANGES)
    h.open("a.md")
    h
  end

  # The lines of the buffer of that title, [] when it is not listed.
  #: (Carat::Doubles::EditorHarness, String) -> Array[String]
  def self.lines_of(h, title)
    s = h.assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      return b.lines if b.title == title
      i += 1
    end
    [""].drop(1)
  end

  # How many git commands after a root question ran.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.later(h)
    count = 0
    h.processes.captured.each { |command| count += 1 if command != PANEL_ROOT && command != TREE_ROOT }
    count
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_root_lines")

    # Scenario "A root answer of two lines runs nothing more".
    ANSWERS.each do |answer|
      h = editor(answer)
      h.type(" gs")
      h.wait
      t.assert_equal([0, [], true], [later(h), lines_of(h, "git"), h.message.include?("repository")], "the panel takes the root answer #{answer.inspect} for no root, runs nothing after it and says so")

      h = editor(answer)
      h.type(" e")
      h.wait
      t.assert_equal([0, 0], [later(h), lines_of(h, "explorer").count { |line| line.length == 30 }], "the explorer takes the root answer #{answer.inspect} for no root and runs nothing after it, so no row shows a mark")
    end

    # One clean line still works.
    h = editor("/trusted/x\n")
    h.type(" gs")
    h.wait
    t.assert_equal([true, 3], [h.processes.captured.include?(STATUS), lines_of(h, "git").length], "one clean absolute line is the root and the status runs from it")

    t.finish
  end
end

EditorGitRootLinesTest.main if __FILE__ == $0
