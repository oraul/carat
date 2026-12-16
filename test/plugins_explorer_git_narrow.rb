require_relative "../carat/domain/icons"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/plugins/explorer/tree"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# GitState.place draws no mark in a window under six cells, so the tree
# records no mark group for a row then: the tokenizer would color the last
# character of the name with a mark that is not there. The group of a row
# is the mark's only where the mark is placed in its last cell.
module PluginsExplorerGitNarrowTest
  E = Carat::Plugins::Explorer
  ROOT = "/home/ada/proj"

  # A fake host over an in-memory file system: it answers the listing,
  # stat, and icon requests the tree model makes.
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

  # The mark groups of the rows of a tree of a modified file and a
  # folder holding a change, its git state shown in width cells.
  #: (Integer) -> Array[String]
  def self.groups(width)
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("b.rb", "")
    files.put("Lib/z.c", "")
    host = FakeHost.new(files)
    state = E::GitState.new
    state.load(ROOT, " M b.rb\0A  Lib/new.c\0")
    tree = E::Tree.new(ROOT, false, [])
    tree.show_git(state, width, "*")
    tree.build(host)
    out = [""]
    out.clear
    i = 0
    n = tree.lines(host).length
    while i < n
      out << tree.git_group(i)
      i += 1
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_explorer_git_narrow")

    # Scenario "A narrow explorer colors no mark that is not drawn".
    [1, 3, 5].each do |width|
      t.assert_equal(["", ""], groups(width), "a window of #{width} cells draws no mark and records no group")
    end
    t.assert_equal(["DevIconSymlink", "DevIconSymlink"], groups(6), "a window of six cells draws the marks and records their groups")
    t.assert_equal(["DevIconSymlink", "DevIconSymlink"], groups(30), "a wide window records the groups too")

    t.finish
  end
end

PluginsExplorerGitNarrowTest.main if __FILE__ == $0
