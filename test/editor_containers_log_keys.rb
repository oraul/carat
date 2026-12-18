require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The log buffer has its own keymap, the keymap.logs lines of the
# configuration, bound to core actions only: q deletes the log, closing its
# tab (the split place's window), and so ends the follow, G goes to the last
# row, <C-d> and <C-u> page, and /, n, and N search. The 2.25 form's right
# slot keeps its empty keymap.
module EditorContainersLogKeysTest
  ID = "0123456789ab"

  # An editor at 120x36 over plugin.rb with the containers plugin, one
  # container whose logs stream, and its logs open in the place with three
  # lines.
  #: (Carat::Domain::Config) -> Carat::Doubles::EditorHarness
  def self.opened(config)
    files = Carat::Doubles::MemoryFiles.new
    files.put("plugin.rb", "puts 1\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 36, cols: 120, plugins: [Carat::Plugins::Containers::Plugin.new])
    h.open("plugin.rb")
    h.containers.add(ID, "shop-api-1", "registry.local/shop/api:2026.12.3", "running")
    h.containers.stream_logs(ID)
    h.type(" cc")
    h.wait
    h.type("L")
    h.wait
    h.containers.push_line(ID, "one")
    h.containers.push_line(ID, "two")
    h.containers.push_line(ID, "three")
    h.wait
    h
  end

  # The key's code: a single character, or <C-d> and <C-u>.
  #: (String) -> Integer
  def self.code(key)
    return 4 if key == "<C-d>"
    return 21 if key == "<C-u>"
    key.ord
  end

  # The action the log buffer's own keymap binds the key to, "" for none.
  #: (Carat::Doubles::EditorHarness, String) -> String
  def self.bound(h, key)
    map = h.buffer.keymap
    return "" if map.nil?
    found = map.lookup(Carat::Domain::Mode::NORMAL, [code(key)])
    found.value.to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_keys")
    defaults = Carat::Doubles::FixedConfig.defaults

    # The host's keymap of the log buffer: each key and the core action it
    # is bound to.
    h = opened(defaults)
    t.table([
      ["q closes the tab", "q", "buffer.delete"],
      ["G goes to the last row", "G", "cursor.buffer_end"],
      ["C-d pages down", "<C-d>", "scroll.half_page_down"],
      ["C-u pages up", "<C-u>", "scroll.half_page_up"],
      ["slash searches forward", "/", "search.forward"],
      ["n repeats the search", "n", "search.next"],
      ["N repeats it back", "N", "search.previous"]
    ]) do |key|
      bound(h, key.to_s)
    end

    # Scenario "q closes the log tab": q closes the tab, the buffer leaves
    # the list, the file's buffer is shown again, and the follow's task is
    # cancelled, so a line that comes after it is lost.
    h = opened(defaults)
    before = h.tasks.cancels.length
    h.type("q")
    h.wait
    t.assert_equal(["plugin.rb", ["plugin.rb"], 1], [h.buffer.path.to_s, h.buffer_paths, h.tasks.cancels.length - before], "q closes the log tab, shows the file, and cancels the job")
    h.containers.push_line(ID, "late")
    h.wait
    t.assert_equal(["puts 1"], h.buffer.lines, "a line that comes after the close is lost")

    # Under option.gt tabpages q closes the tab page of the logs.
    h = opened(Carat::Doubles::FixedConfig.with_user("option.gt tabpages\n"))
    t.assert_equal([2, 2], [h.tab_count, h.tab_index], "the logs are a tab page of their own")
    before = h.tasks.cancels.length
    h.type("q")
    h.wait
    t.assert_equal([1, "containers", 1], [h.tab_count, h.buffer.title, h.tasks.cancels.length - before], "q closes the tab page of the logs and cancels the job")

    # The split place has a window, not a tab: q closes the window.
    h = opened(Carat::Doubles::FixedConfig.with_user("plugin.containers.logs split\n"))
    t.assert_equal([3, "buffer.delete"], [h.window_count, bound(h, "q")], "the split is a third window and its q deletes the log")
    before = h.tasks.cancels.length
    h.type("q")
    h.wait
    t.assert_equal([2, 1], [h.window_count, h.tasks.cancels.length - before], "q closes the split's window and cancels the job")

    t.finish
  end
end

EditorContainersLogKeysTest.main if __FILE__ == $0
