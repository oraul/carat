require_relative "../carat/plugins/explorer/git_state"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A conflicted file shows M in the explorer, whatever the pair of status
# letters git gives it: the seven unmerged pairs (UU, AA, DD, AU, UA, DU, UD)
# are checked before the D, A, and ? rules, so a conflict never reads as
# an add or a deletion. A plain delete, add, and untracked file keep theirs.
module PluginsExplorerGitConflictTest
  E = Carat::Plugins::Explorer
  ROOT = "/home/ada/proj"

  # The letter the explorer shows for a path of the given two-letter status.
  #: (String) -> String
  def self.letter_for(pair)
    state = E::GitState.new
    state.load(ROOT, "#{pair} f.rb\0")
    state.letter("#{ROOT}/f.rb")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_explorer_git_conflict")

    # Scenario "A conflicted file is M".
    t.table([
      ["both modified, UU", "UU", "M"],
      ["both added, AA", "AA", "M"],
      ["both deleted, DD", "DD", "M"],
      ["added by us, AU", "AU", "M"],
      ["added by them, UA", "UA", "M"],
      ["deleted by them, UD", "UD", "M"],
      ["deleted by us, DU", "DU", "M"],
      ["a staged add is still A", "A ", "A"],
      ["a staged add edited in the work tree is still A", "AM", "A"],
      ["a delete is still D", " D", "D"],
      ["a staged delete is still D", "D ", "D"],
      ["a modified file is still M", " M", "M"],
      ["an untracked file is still ?", "??", "?"]
    ]) do |pair|
      letter_for(pair.to_s)
    end

    t.finish
  end
end

PluginsExplorerGitConflictTest.main if __FILE__ == $0
