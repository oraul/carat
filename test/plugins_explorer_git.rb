require_relative "../carat/domain/icons"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/plugins/explorer/git_filters"
require_relative "../carat/plugins/explorer/git_words"
require_relative "../carat/plugins/explorer/tree"
require_relative "../carat/plugins/git/argv"
require_relative "../carat/plugins/git/filter_check"
require_relative "../carat/plugins/git/status_reader"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The explorer's git state over the text of `git status --porcelain -z
# --untracked-files=all`: the letter of a modified, an added, an untracked,
# and a deleted file (M A ? D), the dot of a folder holding a change at any
# depth, the marker of a path holding a format code point, the mark placed
# in the last cell of a tree row, and the colors by group name. The
# explorer keeps its own copy of the git plugin's reader, filter check,
# and argv, so each is held here to the git plugin's answers.
module PluginsExplorerGitTest
  E = Carat::Plugins::Explorer
  G = Carat::Plugins::Git
  ROOT = "/home/ada/proj"
  CHANGES = " M b.rb\0A  Lib/new.c\0?? docs/u.md\0 D Makefile\0R  n.rb\0o.rb\0UU c.rb\0!! ign\0AM am.rb\0?? lib/deep/x.rb\0D  gone.rb\0"

  # A fake host over an in-memory file system, as plugins_explorer's: it
  # answers the listing, stat, and icon requests the tree model makes.
  class FakeHost < Carat::PluginApi::Host
    # @rbs @files: Carat::Doubles::MemoryFiles

    #: (Carat::Doubles::MemoryFiles) -> void
    def initialize(files)
      @files = files
    end

    # Returns a Response with the entry names.
    #: (String) -> Carat::PluginApi::Response
    def list_dir(path)
      Carat::PluginApi::Response.listing(@files.list(path))
    end

    # Returns a FileInfo.
    # @rbs path: String
    def stat(path)
      info = @files.stat(path)
      Carat::PluginApi::FileInfo.new(ok: info.exists, size: info.size, mtime: 0, directory: info.directory, symlink: info.symlink)
    end

    # Returns a TextResponse with the glyph.
    # @rbs name: String
    def icon(name)
      Carat::PluginApi::TextResponse.success(Carat::Domain::Icons.glyph(name, "ascii"))
    end
  end

  # The state the text makes under the root.
  #: (String) -> Carat::Plugins::Explorer::GitState
  def self.state_of(text)
    state = E::GitState.new
    state.load(ROOT, text)
    state
  end

  # Every entry as one line, the original path after "<-".
  #: (Array[Array[String]]) -> Array[String]
  def self.explorer_entries(list)
    out = [""]
    out.clear
    list.each { |e| out << "#{e[0]}|#{e[1]}|#{e[2]}|#{e[3]}" }
    out
  end

  # The git plugin's entries of the text, in the same form.
  #: (String) -> Array[String]
  def self.git_entries(text)
    out = [""]
    out.clear
    entries = G::StatusReader.read(text).entries
    i = 0
    while i < entries.length
      e = entries[i]
      out << "#{e.staged}|#{e.unstaged}|#{e.path}|#{e.original}"
      i += 1
    end
    out
  end

  # A typed helper: a table value is untyped, and an untyped argument
  # widens the library method it reaches for every test (docs/spinel-notes.md).
  #: (Array[untyped]) -> Array[String] # a table value is mixed
  def self.strings(values)
    out = Array.new(0, "")
    values.each { |v| out << v.to_s }
    out
  end

  # The root's tree over the disk, its git state shown in 30 cells.
  #: (String) -> Array[String]
  def self.tree_lines(text)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("b.rb", "")
    files.put("a.md", "")
    files.put("Lib/z.c", "")
    files.put("docs/guide.md", "")
    files.put("Makefile", "")
    host = FakeHost.new(files)
    tree = E::Tree.new(ROOT, false, [])
    tree.show_git(state_of(text), 30, "*")
    tree.build(host)
    tree.lines(host)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_explorer_git")
    state = state_of(CHANGES)

    # Scenario "A modified, an added, an untracked, and a deleted file carry their letters".
    t.table([
      ["a modified file is M", "b.rb", "M"],
      ["a staged add is A", "Lib/new.c", "A"],
      ["an untracked file is ?", "docs/u.md", "?"],
      ["a deleted file is D", "Makefile", "D"],
      ["a staged delete is D", "gone.rb", "D"],
      ["a renamed file is M, by its new path", "n.rb", "M"],
      ["the original path of a rename is no entry", "o.rb", ""],
      ["a conflicted file is M", "c.rb", "M"],
      ["an add edited in the work tree is A", "am.rb", "A"],
      ["an untracked file in a nested directory is ?", "lib/deep/x.rb", "?"],
      ["an ignored file has no letter", "ign", ""],
      ["a file git did not list has no letter", "a.md", ""]
    ]) do |name|
      state.letter("#{ROOT}/#{name}")
    end
    t.assert_equal("", state.letter("/etc/b.rb"), "a path outside the repository has no letter")

    # Scenario "A folder holding a change shows a dot".
    t.table([
      ["a folder holding a staged file", "Lib", true],
      ["a folder holding an untracked file", "docs", true],
      ["a folder holding a file two levels down", "lib", true],
      ["the folder between them", "lib/deep", true],
      ["a folder with no change", "other", false]
    ]) do |name|
      state.dot?("#{ROOT}/#{name}")
    end
    t.assert_equal(false, state.dot?(ROOT), "the root has no row, so no dot")
    t.assert_equal(["*", "", "M", ""], [state.mark("#{ROOT}/Lib", true, "*"), state.mark("#{ROOT}/other", true, "*"), state.mark("#{ROOT}/b.rb", false, "*"), state.mark("#{ROOT}/Lib", false, "*")], "a folder's mark is the dot glyph, a file's its letter, and a folder is never given a letter")

    # Scenario "A path holding a format code point shows a marker".
    odd = state_of("?? a‮b.rb\0 M x\ey.rb\0 M z​w.rb\0 M plain.rb\0")
    t.assert_equal(["!", "!", "!", "M"], [odd.letter("#{ROOT}/a‮b.rb"), odd.letter("#{ROOT}/x\ey.rb"), odd.letter("#{ROOT}/z​w.rb"), odd.letter("#{ROOT}/plain.rb")], "a path with U+202E, an escape, or a zero-width character shows the marker, a plain path its letter")

    # A path git gives that leaves the repository marks nothing.
    far = state_of("?? ../evil\0 M /abs/x\0 M ok/../b.rb\0 M fine.rb\0")
    t.assert_equal([false, "M"], [far.letter("/home/ada/evil") != "" || far.letter("/abs/x") != "" || far.letter("#{ROOT}/b.rb") != "", far.letter("#{ROOT}/fine.rb")], "an absolute path and a path climbing out of the repository are skipped")

    # Scenario "A tree outside a git repository has no letters".
    none = state_of("")
    t.assert_equal([[], "", false], [explorer_entries(E::GitState.parse("")), none.letter("#{ROOT}/b.rb"), none.dot?("#{ROOT}/Lib")], "an empty status marks nothing")
    state.clear
    t.assert_equal(["", false], [state.letter("#{ROOT}/b.rb"), state.dot?("#{ROOT}/Lib")], "clear forgets every file")

    # The explorer's reader reads what the git plugin's does.
    big = +""
    n = 0
    while big.bytesize < 70_000
      big << "?? f#{n}\0"
      n += 1
    end
    t.table([
      ["the changes of the table above", CHANGES, git_entries(CHANGES)],
      ["a rename and a copy with their originals", "R  a\0b\0C  c\0d\0 R e\0f\0", git_entries("R  a\0b\0C  c\0d\0 R e\0f\0")],
      ["a record with no space or no path", "MM\0 M\0M  \0?? ok\0", git_entries("MM\0 M\0M  \0?? ok\0")],
      ["a status cut at the read cap", big, git_entries(big)],
      ["a status under the read cap", big.byteslice(0, 65_000).to_s, git_entries(big.byteslice(0, 65_000).to_s)]
    ]) do |text|
      explorer_entries(E::GitState.parse(text.to_s))
    end

    # Scenario "The rows carry the letters right-aligned".
    lines = tree_lines(CHANGES)
    t.assert_equal([30, 30, 30, 30], [lines[0].length, lines[1].length, lines[3].length, lines[4].length], "a row with a mark fills the window's width")
    t.assert_equal([" > docs" + " " * 22 + "*", " > Lib" + " " * 23 + "*"], [lines[0], lines[1]], "a folder holding a change shows a dot in the last cell, two folders here")
    t.assert_equal([" m a.md", " r b.rb" + " " * 22 + "M", " M Makefile" + " " * 18 + "D"], [lines[2], lines[3], lines[4]], "a file shows its letter in the last cell, a file git did not list nothing")
    lines = tree_lines(" M b.rb\0A  a.md\0?? Makefile\0")
    t.assert_equal([" m a.md" + " " * 22 + "A", " r b.rb" + " " * 22 + "M", " M Makefile" + " " * 18 + "?"], [lines[2], lines[3], lines[4]], "an added file shows A and an untracked file ?")
    t.assert_equal([" > docs", " > Lib", " m a.md", " r b.rb", " M Makefile"], tree_lines(""), "a tree with no git state keeps its plain rows")

    # place: the mark in the last cell, cut with an ellipsis when it does not fit.
    t.cases([
      ["a short line is padded", [" r b.rb", "M", 12], " r b.rb    M"],
      ["a line that just fits keeps a space before the mark", ["12345678", "A", 10], "12345678 A"],
      ["a long line is cut with an ellipsis", ["abcdefghijklmnop", "D", 10], "abcdefg… D"],
      ["no mark leaves the line as it is", [" r b.rb", "", 12], " r b.rb"],
      ["a window too narrow for a mark leaves the line", ["abc", "M", 5], "abc"]
    ]) do |args|
      E::GitState.place(args[0], args[1], args[2].to_i)
    end
    t.assert_equal(["abcdefgh", "abcdefg…"], [E::GitState.place("abcdefgh", "M", 10)[0, 8], E::GitState.place("abcdefghi", "M", 10)[0, 8]], "a line of exactly the room is whole, one more is cut")

    # The colors: cyan M and dot, green A, dim ?, red D, by group name.
    t.table([
      ["M is cyan", "M", "DevIconSymlink"],
      ["A is green", "A", "DevIconSh"],
      ["? is dim", "?", "DevIconDefault"],
      ["D is red", "D", "DevIconRb"],
      ["the dot is cyan", "*", "DevIconSymlink"],
      ["the marker is dim", "!", "DevIconDefault"],
      ["no mark has no group", "", ""]
    ]) do |mark|
      E::GitState.group_name(mark.to_s, "*")
    end
    t.assert_equal(["DevIconSymlink", "DevIconSh", "DevIconDefault", "DevIconRb"], [Carat::PluginApi::FileIcons.group_of("symlink"), Carat::PluginApi::FileIcons.group_of("shell"), Carat::PluginApi::FileIcons.group_of("default"), Carat::PluginApi::FileIcons.group_of("ruby")], "the groups are the file-icon groups the themes draw cyan, green, dim, and red")

    # The argv and the filter check are the git plugin's.
    t.table([
      ["the repository root", ["rev-parse", "--show-toplevel"], G::Argv.read("/p", ["rev-parse", "--show-toplevel"])],
      ["the filter drivers", E::GitFilters::WORDS, G::Argv.read("/p", G::FilterCheck::WORDS)],
      ["the status", ["status", "--porcelain", "-z", "--untracked-files=all"], G::Argv.read("/p", ["status", "--porcelain", "-z", "--untracked-files=all"])]
    ]) do |words|
      E::GitWords.read("/p", strings(words))
    end
    t.assert_equal([[], [], []], [E::GitWords.read("/p", ["add", "--", "x"]), E::GitWords.read("/p", ["commit", "-m", "x"]), E::GitWords.read("", ["status"])], "a command beyond the three, and no directory, give no argv")
    safe = E::GitWords.read("/p", ["status", "--porcelain", "-z", "--untracked-files=all"])
    t.assert_equal([true, false, false, false], [E::GitWords.safe?(safe), E::GitWords.safe?(["git", "status"]), E::GitWords.safe?(G::Argv::SAFE + ["status"]), E::GitWords.safe?(G::Argv::SAFE + ["-C", "/p", "--no-optional-locks", "add", "x"])], "an argv is safe with the words, -C, the lock option, and one of the three commands")
    config = "local\tfile:.git/config\tfilter.lfs.clean git-lfs clean\nglobal\tfile:/h/.gitconfig\tfilter.x.smudge y\n"
    t.table([
      ["a filter of the repository's own file", "local\tfile:.git/config\tfilter.lfs.clean git-lfs clean\n", "filter.lfs.clean"],
      ["a filter of config.worktree", "worktree\tfile:.git/config.worktree\tfilter.w.process p\n", "filter.w.process"],
      ["a filter of the user's global file", "global\tfile:/h/.gitconfig\tfilter.x.smudge y\n", ""],
      ["a partial clone filter is no filter", "local\tfile:.git/config\tremote.origin.partialclonefilter blob:none\n", ""],
      ["the first of two lines the repository sets", config, "filter.lfs.clean"],
      ["no line", "", ""]
    ]) do |text|
      E::GitFilters.repository_key(text.to_s)
    end
    t.assert_equal(G::FilterCheck::WORDS, E::GitFilters::WORDS, "the filter check asks git what the git plugin's does")

    t.finish
  end
end

PluginsExplorerGitTest.main if __FILE__ == $0
