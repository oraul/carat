require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# MemoryFiles#read_no_link answers the text as read does, so a double that
# overrides read, as a test's file system that cannot read a file does, is
# reached by both: read_no_link goes through read, and not around it.
module DoublesMemoryFilesOverrideTest
  PATH = "/project/.caratrc"

  # A file system whose read raises, and whose other methods are the double's.
  class Failing < Carat::Doubles::MemoryFiles
    # @rbs path: String
    # @rbs limit: Integer
    def read(path, limit)
      raise ArgumentError, "Permission denied"
    end
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("doubles_memory_files_override")

    files = Carat::Doubles::MemoryFiles.new
    files.put(PATH, "option.tabstop 3\n")
    t.assert_equal("option.tabstop 3\n", files.read(PATH, 100), "read answers the text")
    t.assert_equal("option.tabstop 3\n", files.read_no_link(PATH, 100), "read_no_link answers the text read answers")

    failing = Failing.new
    failing.put(PATH, "option.tabstop 3\n")
    t.assert_raises(ArgumentError, "read of a double that overrides it raises") do
      failing.read(PATH, 100)
    end
    t.assert_raises(ArgumentError, "read_no_link goes through the read of a double that overrides it") do
      failing.read_no_link(PATH, 100)
    end

    links = Carat::Doubles::MemoryFiles.new
    links.put(PATH, "x\n")
    links.link(PATH)
    t.assert_raises(IOError, "read_no_link still refuses a link") do
      links.read_no_link(PATH, 100)
    end

    t.finish
  end
end

DoublesMemoryFilesOverrideTest.main if __FILE__ == $0
