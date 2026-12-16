require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# create_within of DiskFiles and of MemoryFiles with a name that is not
# one name: empty, "." or "..", or holding a slash. The directory is
# checked, so the name must not lead out of it: "../x" would make a file
# in the parent of the root, "sub/x" one below the directory.
module DriversDiskFilesNamesTest
  DIR = "build/test-files/names"

  # Makes a directory and those above it.
  #: (String) -> Integer
  def self.make_dirs(path)
    return if File.directory?(path)
    make_dirs(File.dirname(path))
    Dir.mkdir(path)
  end

  # Calls create_within in the root and answers whether the call raised,
  # was refused, or made the entry.
  #: (untyped, String, untyped, bool) -> String # a table value is mixed
  def self.attempt(files, root, name, directory)
    begin
      made = files.create_within(root, root, name, directory)
      return made ? "made" : "refused"
    rescue StandardError
      return "raised"
    end
  end

  # The names a create may not take.
  #: () -> Array[String]
  def self.names
    ["", ".", "..", "../x", "sub/x"]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_disk_files_names")
    make_dirs("#{DIR}/root/sub")
    root = File.realpath("#{DIR}/root")
    disk = Carat::Drivers::DiskFiles.new
    memory = Carat::Doubles::MemoryFiles.new
    memory.put("/project/root/sub/keep", "keep\n")
    memory.put("/project/keep", "keep\n")

    # Rows are [label, [name, directory], the outcome].
    # Scenario: A name that is not one name is refused by both ports.
    rows = []
    i = 0
    while i < names.length
      name = names[i]
      rows << ["disk, file #{name.inspect}", [name, false, true], "raised"]
      rows << ["disk, directory #{name.inspect}", [name, true, true], "raised"]
      rows << ["memory, file #{name.inspect}", [name, false, false], "raised"]
      rows << ["memory, directory #{name.inspect}", [name, true, false], "raised"]
      i += 1
    end
    rows << ["disk, one name for a file", ["ok-file", false, true], "made"]
    rows << ["disk, one name for a directory", ["ok-dir", true, true], "made"]
    rows << ["memory, one name for a file", ["ok-file", false, false], "made"]
    rows << ["memory, one name for a directory", ["ok-dir", true, false], "made"]
    t.cases(rows) do |input|
      if input[2] == true
        attempt(disk, root, input[0], input[1] == true)
      else
        attempt(memory, "/project/root", input[0], input[1] == true)
      end
    end
    t.assert_equal([false, false], [File.exist?("#{DIR}/x"), File.exist?("#{root}/sub/x")], "the disk makes nothing outside the one name")
    t.assert_equal([false, false], [memory.exist?("/project/x"), memory.exist?("/project/root/sub/x")], "the memory makes nothing outside the one name")

    File.delete("#{root}/ok-file")
    Dir.rmdir("#{root}/ok-dir")
    Dir.rmdir("#{root}/sub")
    Dir.rmdir(root)
    t.finish
  end
end

DriversDiskFilesNamesTest.main if __FILE__ == $0
