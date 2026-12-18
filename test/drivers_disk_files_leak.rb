require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# DiskFiles#create_within when opening the parent raises: the parent was
# removed, or replaced by a file, after the caller's checks. The next
# descriptor the process opens is the lowest free one, so a descriptor
# left open by the failed call moves it up.
module DriversDiskFilesLeakTest
  DIR = "build/test-files/leak"

  # The number the next descriptor opened gets.
  #: () -> Integer
  def self.next_descriptor
    probe = Dir.new(".")
    number = probe.fileno
    probe.close
    number
  end

  # Makes a directory and those above it.
  #: (String) -> Integer
  def self.make_dirs(path)
    return if File.directory?(path)
    make_dirs(File.dirname(path))
    Dir.mkdir(path)
  end

  # Calls create_within on a parent that cannot be opened, and answers
  # whether the call raised, made nothing, or made the entry.
  #: (Carat::Drivers::DiskFiles, String, untyped, bool) -> String # a table value is mixed
  def self.attempt(files, root, parent, directory)
    begin
      made = files.create_within(root, parent, "entry", directory)
      return made ? "made" : "refused"
    rescue StandardError
      return "raised"
    end
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_disk_files_leak")
    make_dirs(DIR)
    root = File.realpath(DIR)
    File.write("#{root}/plain", "text\n")
    files = Carat::Drivers::DiskFiles.new

    # Rows are [label, [parent, directory], the outcome and whether the
    # next descriptor is the one before the call].
    # Scenario: A parent that cannot be opened leaves no descriptor open.
    t.cases([
      ["a parent that is gone, for a file", ["#{root}/gone", false], ["raised", true]],
      ["a parent that is gone, for a directory", ["#{root}/gone", true], ["raised", true]],
      ["a parent replaced by a file", ["#{root}/plain", false], ["raised", true]],
      ["a parent that is the root", [root, false], ["made", true]]
    ]) do |input|
      before = next_descriptor
      outcome = attempt(files, root, input[0], input[1] == true)
      [outcome, next_descriptor == before]
    end
    t.assert_equal([false, false], [File.exist?("#{root}/gone/entry"), File.exist?("#{root}/plain/entry")], "nothing is made below a parent that cannot be opened")

    File.delete("#{root}/entry") if File.exist?("#{root}/entry")
    File.delete("#{root}/plain")
    t.finish
  end
end

DriversDiskFilesLeakTest.main if __FILE__ == $0
