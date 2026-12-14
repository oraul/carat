require_relative "../carat/plugins/git/status_reader"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Git::StatusReader over the text of `git status --porcelain -z
# --untracked-files=all`: each entry is shown as its two letters ("_" for
# a blank column), a space, the path as shown, and "<-" and the original
# path of a rename or a copy; entries are joined by "|", and a list cut
# at the read cap ends with "|...".
module PluginsGitStatusTest
  READER = Carat::Plugins::Git::StatusReader

  # The one-line account of what the reader made of the text.
  #: (String) -> String
  def self.render(text)
    list = READER.read(text)
    parts = [""]
    parts.clear
    list.entries.each do |entry|
      blank = "_"
      staged = entry.staged.empty? ? blank : entry.staged
      unstaged = entry.unstaged.empty? ? blank : entry.unstaged
      line = "#{staged}#{unstaged} #{entry.shown}"
      line += "<-#{entry.shown_original}" unless entry.original.empty?
      parts << line
    end
    parts << "..." if list.truncated
    parts.join("|")
  end

  # Untracked files f0, f1, ... as the text of the status: cut at bytes
  # when cut is true, else the whole records that fit in bytes.
  #: (Integer, bool) -> String
  def self.many(bytes, cut)
    text = +""
    i = 0
    while text.bytesize < bytes + 20
      record = "?? f#{i}\0"
      break if !cut && text.bytesize + record.bytesize > bytes
      text << record
      i += 1
    end
    cut ? text.byteslice(0, bytes).to_s : text
  end

  # Whether every entry of the list the text makes is a whole f<index>
  # record, whether the list is marked cut, whether the whole records fit
  # the text, and whether the list is long.
  #: (Integer, bool) -> String
  def self.cut_summary(bytes, cut)
    list = READER.read(many(bytes, cut))
    whole = true
    used = 0
    i = 0
    while i < list.entries.length
      whole = false unless list.entries[i].path == "f#{i}"
      used += "?? f#{i}\0".bytesize
      i += 1
    end
    "#{whole} #{list.truncated} #{used <= bytes} #{list.entries.length > 1000}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_git_status")

    t.table([
      ["an empty status has no entry", "", ""],
      # Scenario "The panel lists the changed files with their letters"
      ["an unstaged change", " M a.rb\0", "_M a.rb"],
      ["a staged change beside an unstaged one of the same file", "MM a.rb\0", "MM a.rb"],
      ["a staged add and an untracked file", "A  b.rb\0?? c.rb\0", "A_ b.rb|_? c.rb"],
      ["a deleted file in the work tree and a staged delete", " D x\0D  y\0", "_D x|D_ y"],
      # Scenario "An untracked directory is listed as its files"
      ["an untracked directory comes as its files, no directory row", "?? d/x\0?? d/y\0?? d/e/z\0", "_? d/x|_? d/y|_? d/e/z"],
      # Scenario "A rename's second path is part of its entry"
      ["a staged rename reads its original path as part of the entry", "R  new.rb\0old.rb\0 M z\0", "R_ new.rb<-old.rb|_M z"],
      ["a rename edited in the work tree", "RM new.rb\0old.rb\0", "RM new.rb<-old.rb"],
      ["a copy in the work tree column", " C n\0o\0A  p\0", "_C n<-o|A_ p"],
      ["a rename whose original is a name that looks like an entry", "R  n\0?? o\0 M z\0", "R_ n<-?? o|_M z"],
      # Scenario "A conflicted entry shows both letters"
      ["conflicted entries show their two letters", "UU a\0AA b\0DD c\0", "UU a|AA b|DD c"],
      ["the other conflict pairs", "AU a\0UA b\0DU c\0UD d\0", "AU a|UA b|DU c|UD d"],
      ["a record too short to hold a path is skipped", "x\0?? \0 M ok\0", "_M ok"],
      ["a record with no space after its letters is skipped", "MMx a\0 M ok\0", "_M ok"],
      # Scenario "A name holding an escape and U+202E shows safe"
      ["an escape and a right-to-left override show as spaces", " M a\e[31m‮b\0", "_M a [31m b"],
      ["the original path of a rename shows safe too", "R  n\0o\e[2J\0", "R_ n<-o [2J"],
      ["a tab and a newline in a name show as spaces", " M a\tb\nc\0", "_M a b c"]
    ]) do |text|
      render(text.to_s)
    end

    # Scenario "A status past the read cap ends with a truncated marker".
    t.assert_equal("true true true true", cut_summary(65_533, true), "a status of 65533 bytes is cut at a whole record and marked truncated")
    t.assert_equal("true true true true", cut_summary(65_532, true), "a status at the cap is read as cut")
    t.assert_equal("true true true true", cut_summary(70_000, true), "a status past the cap is cut at a whole record")
    t.assert_equal("true false true false", cut_summary(5_000, false), "a status under the cap is whole, no marker")
    t.assert_equal("true false true true", cut_summary(65_531, false), "a status one byte under the cap is whole, no marker")

    t.finish
  end
end

PluginsGitStatusTest.main if __FILE__ == $0
