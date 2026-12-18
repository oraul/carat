require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The refusals of the open keys of a container's log tab (containers,
# requirement "The open keys refuse what is no file of the project"): a
# line with no path:line says `no file:line on this line`, a path that does
# not exist under the working directory, one that leaves it (an absolute
# path, `..`, or a link that leads out), says `not in this project: ` and
# the path and line, cut with a `…` when long, and a directory says what
# opening it would; none opens anything, no tab or buffer is added, and the
# log tab stays as it was.
module EditorContainersLogOpenRefusedTest
  ID = "0123456789ab"

  # The page: a line with no place (source 0), then one line for each case.
  #: () -> Array[String]
  def self.lines
    [
      "I, [2026-12-09T08:14:07.402311 #1]  INFO -- : boot with nothing to open",
      "E, [2026-12-09T08:14:12.704916 #1] ERROR -- : lib/active_record/connection_adapters/abstract/transaction.rb:616:in 'x'",
      "from /usr/lib/ruby/gems/foo.rb:3:in 'y'",
      "from ../outside.rb:7:in 'z'",
      "from lib/out.rb:2:in 'w'",
      "from lib/dir.d:5 in 'v'",
      "from lib/missing.rb:4 gone",
      "from /project/lib/a.rb:3 inside"
    ]
  end

  # An editor of rows by cols over plugin.rb with the containers plugin and
  # one container, its logs open in a tab and holding the page, the cursor
  # on its first row, and a project that holds lib/a.rb, a directory
  # lib/dir.d, a link lib/out.rb to a file outside it, and a file outside
  # it, /outside.rb.
  #: (Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.opened(rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    files.put("lib/a.rb", "  one\n  two\n  three\n")
    files.mkdir("lib/dir.d")
    files.put("/outside.rb", "secret\n")
    files.put("/etc/hosts.rb", "secret\n")
    files.put("lib/out.rb", "secret\n")
    files.link_to("lib/out.rb", "/etc/hosts.rb")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: rows, cols: cols, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    page = lines
    i = 0
    while i < page.length
      h.containers.push_line(ID, page[i])
      i += 1
    end
    h.wait
    h.type("gg")
    h
  end

  # The page of the log the tab shows.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::ContainerListener::LogPage
  def self.page(h)
    h.assembly.logs.page_of(h.buffer.id)
  end

  # Puts the cursor on the first row of the source.
  #: (Carat::Doubles::EditorHarness, Integer) -> void
  def self.go(h, source)
    h.type("gg")
    row = page(h).row_of(source)
    h.type("#{row}j") if row > 0
    nil
  end

  # What the editor holds: the tab count, the listed buffers, whether the
  # log shows, and the cursor row.
  #: (Carat::Doubles::EditorHarness) -> Array[untyped] # a row of cells of several types
  def self.held(h)
    [h.tab_count, h.buffer_paths.length, h.buffer.logged, h.cursor[0]]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_open_refused")

    # Scenario "A line with no place or a path of no project file is refused":
    # each source line of the page, from its first row, by both keys, says its
    # message and opens nothing.
    [
      ["no file:line on this line", 0],
      ["not in this project: lib/active_record/connection_adapters/abstract/…", 1],
      ["not in this project: /usr/lib/ruby/gems/foo.rb:3", 2],
      ["not in this project: ../outside.rb:7", 3],
      ["not in this project: lib/out.rb:2", 4],
      ["\"lib/dir.d\" is a directory", 5],
      ["not in this project: lib/missing.rb:4", 6]
    ].each do |row|
      ["<CR>", "gF"].each do |key|
        h = opened(24, 80)
        go(h, row[1].to_i)
        before = held(h)
        h.type(key)
        t.assert_equal([before, true], [held(h), h.message_row.include?(row[0].to_s)], "#{key} on source #{row[1]} says #{row[0]} and opens nothing")
      end
    end

    # Scenario "A path inside the working directory opens, however it is
    # written": an absolute path under the working directory is a project
    # file.
    h = opened(24, 80)
    go(h, 7)
    h.type("<CR>")
    t.assert_equal(["lib/a.rb", 2, 2], [h.buffer.path_text, h.cursor[0], h.cursor[1]], "an absolute path inside the project opens at its line")

    # The other sizes say the same.
    [[36, 120], [48, 160]].each do |size|
      h = opened(size[0].to_i, size[1].to_i)
      go(h, 0)
      h.type("<CR>")
      t.assert_equal(true, h.message_row.include?("no file:line on this line"), "no file:line is said at #{size[1]} columns")
      go(h, 1)
      h.type("gF")
      t.assert_equal([true, 1], [h.message_row.include?("not in this project: lib/active_record/connection_adapters/abstract/…"), h.tab_count], "a path of no project file is refused at #{size[1]} columns")
    end

    t.finish
  end
end

EditorContainersLogOpenRefusedTest.main if __FILE__ == $0
