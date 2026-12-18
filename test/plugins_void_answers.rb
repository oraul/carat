require_relative "../carat/plugins/git/status_list"
require_relative "../carat/plugins/git_signs/plugin"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The methods of the git plugin's list and of the git signs plugin that
# are declared to answer nothing answer nothing: a method ending on an
# operation of an array it keeps would hand the array to its caller, which
# makes Spinel keep that array boxed and refuse its pinned element type
# (docs/spinel-notes.md).
module PluginsVoidAnswersTest
  G = Carat::Plugins::Git

  # One changed file, as StatusReader makes it.
  #: (String) -> Carat::Plugins::Git::StatusEntry
  def self.entry(path)
    G::StatusEntry.new(staged: "", unstaged: "?", path: path, original: "")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_void_answers")

    list = G::StatusList.new
    t.assert_equal(true, list.add(entry("a")).nil?, "adding an entry answers nothing")
    list.add(entry("b"))
    t.assert_equal(true, list.cut.nil?, "cutting the list answers nothing")
    t.assert_equal(1, list.entries.length, "a cut drops the last entry")
    t.assert_equal(true, list.truncated, "a cut marks the list truncated")
    t.assert_equal(true, Carat::Plugins::GitSigns::Plugin.new.deactivate.nil?, "deactivating the git signs plugin answers nothing")

    t.finish
  end
end

PluginsVoidAnswersTest.main if __FILE__ == $0
