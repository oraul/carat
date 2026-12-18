require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# DiskFiles over a real directory under build/ holding hostile entries: a
# symbolic link to /dev/zero, a FIFO with no writer, a directory, files at
# and over the limit, a dangling link, and a tree whose links lead inside
# and outside its root. A read that waited or read without bound would
# hang or exhaust this test instead of failing it.
module DriversDiskFilesTest
  DIR = "build/test-files/disk"
  LIMIT = 1024

  # Removes path and everything below it, never following a link.
  #: (String) -> Integer
  def self.remove(path)
    if File.directory?(path) && !File.symlink?(path)
      names = Dir.children(path)
      i = 0
      while i < names.length
        remove("#{path}/#{names[i]}")
        i += 1
      end
      Dir.rmdir(path)
    elsif File.symlink?(path) || File.exist?(path)
      File.delete(path)
    end
  end

  # Makes a directory and those above it.
  #: (String) -> Integer
  def self.make_dirs(path)
    return if File.directory?(path)
    make_dirs(File.dirname(path))
    Dir.mkdir(path)
  end

  # The fresh directory of hostile entries, returned as an absolute path.
  #: () -> String
  def self.setup
    base = "#{Dir.pwd}/#{DIR}"
    remove(base)
    make_dirs(base)
    File.write("#{base}/reg.txt", "hello\n")
    File.write("#{base}/empty.txt", "")
    File.write("#{base}/exact.bin", "x" * LIMIT)
    File.write("#{base}/over.bin", "x" * (LIMIT + 1))
    File.binwrite("#{base}/latin1.txt", "caf\xE9\n")
    Dir.mkdir("#{base}/dir")
    File.mkfifo("#{base}/fifo")
    File.symlink("/dev/zero", "#{base}/zero")
    File.symlink("#{base}/reg.txt", "#{base}/link.txt")
    File.symlink("#{base}/nowhere", "#{base}/dangling")
    Dir.mkdir("#{base}/outside")
    File.write("#{base}/outside/keep.rb", "keep\n")
    Dir.mkdir("#{base}/tree")
    Dir.mkdir("#{base}/tree/lib")
    File.write("#{base}/tree/lib/in.rb", "in\n")
    File.write("#{base}/tree/root.rb", "root\n")
    File.symlink("#{base}/tree/lib", "#{base}/tree/alias")
    File.symlink("#{base}/outside", "#{base}/tree/out")
    File.symlink("#{base}/outside/new.rb", "#{base}/tree/dangle")
    File.symlink("#{base}/tree", "#{base}/linkroot")
    base
  end

  # The text read, or the message of what was raised.
  #: (Carat::Drivers::DiskFiles, String) -> String
  def self.read_of(files, path)
    files.read(path, LIMIT)
  rescue StandardError => e
    "raised #{e.message}"
  end

  # DiskFiles that plants a symbolic link at a path the first time a
  # path is resolved, which MakePath asks after its probes and before its
  # create, as a link swapped in between them would be.
  class PlantingDisk < Carat::Drivers::DiskFiles
    # @rbs @at: String
    # @rbs @target: String
    # @rbs @planted: bool

    #: (at: String, target: String) -> void
    def initialize(at:, target:)
      @at = at
      @target = target
      @planted = false
    end

    # Plants the link once, then resolves the path.
    #: (String) -> String
    def real_path(path)
      File.symlink(@target, @at) unless @planted
      @planted = true
      super(path)
    end
  end

  # DiskFiles that swaps the directory swap for a link to target after it
  # has resolved two paths, the root and the parent that ResolveInside
  # asks about, so the swap lands between MakePath's check and its create.
  class SwappingDisk < Carat::Drivers::DiskFiles
    # @rbs @swap: String
    # @rbs @target: String
    # @rbs @asked: Integer

    #: (swap: String, target: String) -> void
    def initialize(swap:, target:)
      @swap = swap
      @target = target
      @asked = 0
    end

    # Resolves the path, and swaps the directory after the second.
    #: (String) -> String
    def real_path(path)
      found = super(path)
      @asked += 1
      if @asked == 2
        File.rename(@swap, "#{@swap}.moved")
        File.symlink(@target, @swap)
      end
      found
    end
  end

  # The flags of a stat: exists, directory, symlink, regular.
  #: (Carat::Drivers::DiskFiles, String) -> Array[untyped] # the rows read are mixed
  def self.flags(files, path)
    info = files.stat(path)
    [info.exists, info.directory, info.symlink, info.regular]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("drivers_disk_files")
    base = setup
    files = Carat::Drivers::DiskFiles.new

    # Reads: rows are [label, entry, text or what was raised].
    t.table([
      ["a regular file", "reg.txt", "hello\n"],
      ["an empty file", "empty.txt", ""],
      ["a file of exactly the limit", "exact.bin", "x" * LIMIT],
      ["a file one byte over the limit", "over.bin", "raised File too large"],
      ["a link to a regular file", "link.txt", "hello\n"],
      ["a link to /dev/zero", "zero", "raised Not a regular file"],
      ["a FIFO with no writer", "fifo", "raised Not a regular file"],
      ["a directory", "dir", "raised Is a directory"]
    ]) do |name|
      read_of(files, "#{base}/#{name}")
    end
    # Scenario: A link is refused by the open.
    no_link = ""
    begin
      no_link = files.read_no_link("#{base}/link.txt", LIMIT)
    rescue StandardError
      no_link = "raised"
    end
    t.assert_equal(["hello\n", "raised", "hello\n"], [files.read_no_link("#{base}/reg.txt", LIMIT), no_link, files.read("#{base}/link.txt", LIMIT)], "a link is refused by the open")
    # Scenario: A FIFO is refused at once while threads run. The thread
    # writes to the FIFO after 0.3 seconds, which a read waiting for a
    # writer would wait for.
    writer = Thread.new do
      sleep 0.3
      io = IO.for_fd(IO.sysopen("#{base}/fifo", File::RDWR | File::NONBLOCK))
      io.write("x")
      io.close
    end
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    refused = read_of(files, "#{base}/fifo")
    waited = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started
    writer.join
    t.assert_equal(["raised Not a regular file", true], [refused, waited < 0.25], "a FIFO is refused at once while another thread runs")
    latin1 = files.read("#{base}/latin1.txt", LIMIT)
    t.assert_equal(["UTF-8", false, 5], [latin1.encoding.to_s, latin1.valid_encoding?, latin1.bytesize], "a bounded read gives UTF-8 bytes as they are")

    # Stats: rows are [label, entry, [exists, directory, symlink, regular]].
    t.table([
      ["a regular file", "reg.txt", [true, false, false, true]],
      ["a directory", "dir", [true, true, false, false]],
      ["a FIFO", "fifo", [true, false, false, false]],
      ["a link to /dev/zero", "zero", [true, false, true, false]],
      ["a link to a regular file", "link.txt", [true, false, true, true]],
      ["a dangling link", "dangling", [true, false, true, false]],
      ["nothing", "missing", [false, false, false, false]]
    ]) do |name|
      flags(files, "#{base}/#{name}")
    end

    # Scenario: The bounded directory read (the driver stops at the limit).
    listed = files.list_first("#{base}/tree", 2)
    t.assert_equal([2, true], [listed.length, (listed - files.list("#{base}/tree")).empty?], "list_first reads at most the limit")
    t.assert_equal(files.list("#{base}/tree"), files.list_first("#{base}/tree", 100), "list_first under the limit lists every entry, sorted")
    missing = "listed"
    begin
      files.list_first("#{base}/missing", 2)
    rescue StandardError
      missing = "raised"
    end
    t.assert_equal("raised", missing, "list_first of a missing directory raises")

    t.assert_equal(["#{base}/tree/lib", "#{base}/outside", "#{base}/tree"], [files.real_path("#{base}/tree/alias"), files.real_path("#{base}/tree/out"), files.real_path("#{base}/linkroot")], "real_path resolves every link")

    # Creates through links: rows are [label, [root, path, directory],
    # [ok, message, where the entry would land exists]].
    probe = Carat::UseCases::ProbePath.new(files: files)
    resolve = Carat::UseCases::ResolveInside.new(files: files)
    make = Carat::UseCases::MakePath.new(files: files, probe_path: probe, resolve_inside: resolve)
    shown = "#{DIR}/tree/out"
    t.cases([
      ["a file below a link leading out of the root", ["tree", "tree/out/x.rb", "outside/x.rb", "file"], [false, "Outside the tree root: #{shown}/x.rb", false]],
      ["a directory below a link leading out of the root", ["tree", "tree/out/pkg", "outside/pkg", "dir"], [false, "Outside the tree root: #{shown}/pkg", false]],
      ["a dangling link leading out is an existing entry", ["tree", "tree/dangle", "outside/new.rb", "file"], [false, "Already exists: #{DIR}/tree/dangle", false]],
      ["a file below a link that stays inside", ["tree", "tree/alias/y.rb", "tree/lib/y.rb", "file"], [true, "", true]],
      ["a file below a linked root", ["linkroot", "linkroot/z.rb", "tree/z.rb", "file"], [true, "", true]]
    ]) do |input|
      outcome = make.call("#{base}/#{input[0]}", "#{base}/#{input[1]}", input[3].to_s == "dir")
      [outcome.ok, outcome.message, File.exist?("#{base}/#{input[2]}")]
    end

    # Scenario: A link planted at the target after the checks.
    planting = PlantingDisk.new(at: "#{base}/tree/planted.rb", target: "#{base}/outside/keep.rb")
    plant = Carat::UseCases::MakePath.new(files: planting, probe_path: Carat::UseCases::ProbePath.new(files: planting), resolve_inside: Carat::UseCases::ResolveInside.new(files: planting))
    planted = plant.call("#{base}/tree", "#{base}/tree/planted.rb", false)
    t.assert_equal([false, "keep\n", true], [planted.ok, File.read("#{base}/outside/keep.rb"), File.symlink?("#{base}/tree/planted.rb")], "a link planted at the target after the checks is refused and its target keeps its text")
    File.delete("#{base}/tree/planted.rb")

    # Scenario: A parent swapped for a link after the checks. The directory
    # tree/sub is a real one when ResolveInside looks and a link to the
    # outside when the entry is made: rows are [label, name, directory],
    # [ok, message, the entry landed outside].
    t.cases([
      ["a file below a parent swapped for a link", ["raced.rb", false], [false, "Outside the tree root: #{DIR}/tree/sub/raced.rb", false]],
      ["a directory below a parent swapped for a link", ["racedir", true], [false, "Outside the tree root: #{DIR}/tree/sub/racedir", false]]
    ]) do |input|
      Dir.mkdir("#{base}/tree/sub")
      swapping = SwappingDisk.new(swap: "#{base}/tree/sub", target: "#{base}/outside")
      race = Carat::UseCases::MakePath.new(files: swapping, probe_path: Carat::UseCases::ProbePath.new(files: swapping), resolve_inside: Carat::UseCases::ResolveInside.new(files: swapping))
      raced = race.call("#{base}/tree", "#{base}/tree/sub/#{input[0]}", input[1] == true)
      landed = File.exist?("#{base}/outside/#{input[0]}")
      File.delete("#{base}/tree/sub")
      Dir.rmdir("#{base}/tree/sub.moved")
      [raced.ok, raced.message, landed]
    end

    # Renames and deletes through links: rows are [label, [root, path,
    # new name or "" to delete, the entry to look for], [ok, message,
    # that entry exists]].
    scratch = Carat::Domain::Buffer.from_text("", nil)
    buffers = Carat::Domain::BufferList.new(tabs: Carat::Domain::TabList.new(window: Carat::Domain::Window.new(buffer: scratch)))
    rename = Carat::UseCases::RenamePath.new(files: files, buffers: buffers, probe_path: probe, resolve_inside: resolve)
    delete = Carat::UseCases::DeletePath.new(files: files, buffers: buffers, probe_path: probe, resolve_inside: resolve)
    t.cases([
      ["a rename below a link leading out of the root", ["tree", "tree/out/keep.rb", "moved.rb", "outside/keep.rb"], [false, "Outside the tree root: #{shown}/keep.rb", true]],
      ["a delete below a link leading out of the root", ["tree", "tree/out/keep.rb", "", "outside/keep.rb"], [false, "Outside the tree root: #{shown}/keep.rb", true]],
      ["a rename below a link that stays inside", ["tree", "tree/alias/in.rb", "in2.rb", "tree/lib/in2.rb"], [true, "", true]],
      ["a delete below a linked root", ["linkroot", "linkroot/root.rb", "", "tree/root.rb"], [true, "", false]],
      ["a delete of the link leading out unlinks only the link", ["tree", "tree/out", "", "outside/keep.rb"], [true, "", true]]
    ]) do |input|
      root = "#{base}/#{input[0]}"
      path = "#{base}/#{input[1]}"
      name = input[2].to_s
      outcome = name.empty? ? delete.call(root, path) : rename.call(root, path, name)
      [outcome.ok, outcome.message, File.exist?("#{base}/#{input[3]}")]
    end
    t.assert_equal([false, true], [File.symlink?("#{base}/tree/out"), File.directory?("#{base}/outside")], "the link is gone and its target stays")

    # Private creates: the modes are those of the entries on the disk.
    # Scenario: The state file and its directories are private to the user.
    files.mkdir_private("#{base}/priv")
    files.create_private("#{base}/priv/state", "one\n")
    t.assert_equal([0700, 0600, "one\n"], [File.stat("#{base}/priv").mode & 0777, File.stat("#{base}/priv/state").mode & 0777, File.read("#{base}/priv/state")], "a private directory is made 0700 and a private file 0600 holding its text")
    # Scenario: The state file is written without following a link.
    File.symlink("#{base}/outside/keep.rb", "#{base}/priv/planted")
    refused = []
    targets = ["#{base}/priv/state", "#{base}/reg.txt", "#{base}/link.txt", "#{base}/dangling", "#{base}/priv/planted"]
    i = 0
    while i < targets.length
      begin
        files.create_private(targets[i], "x")
        refused << "made"
      rescue StandardError
        refused << "refused"
      end
      i += 1
    end
    t.assert_equal([["refused", "refused", "refused", "refused", "refused"], "keep\n", "hello\n", "one\n", false], [refused, File.read("#{base}/outside/keep.rb"), File.read("#{base}/reg.txt"), File.read("#{base}/priv/state"), File.exist?("#{base}/nowhere")], "a private create refuses a file, a link, and a dangling link, and writes through none")
    files.rename("#{base}/priv/state", "#{base}/priv/planted")
    t.assert_equal([false, "one\n", "keep\n"], [File.symlink?("#{base}/priv/planted"), File.read("#{base}/priv/planted"), File.read("#{base}/outside/keep.rb")], "a rename over a link replaces the link and leaves its target")

    remove(base)
    t.finish
  end
end

DriversDiskFilesTest.main if __FILE__ == $0
