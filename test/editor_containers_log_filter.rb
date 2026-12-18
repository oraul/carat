require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/doubles/fixed_config"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The record filter of a container's log tab (containers, requirement "The
# record filter keeps whole records of the log"): filter_container_logs
# asks, the frame starts one paced task that rebuilds the rows with the
# records that hold the text, whole, a newer text cancelling the older task,
# one reload at the end, the cursor on the same source line (the next one
# shown when its record is hidden), and the text the last search, so its
# matches are tinted and n and N walk them inside the page.
module EditorContainersLogFilterTest
  ID = "0123456789ab"
  LABEL = "filter log view"

  # A test plugin that follows the logs of the container in a tab and
  # filters the buffer it stands on by its pattern.
  class Filterer < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?

    attr_accessor :pattern #: String

    #: () -> void
    def initialize
      @host = nil
      @pattern = ""
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "filterer", version: "1.0.0", api_version: "2.28",
        actions: { "plugin.filterer.filter" => "Filter the log", "plugin.filterer.follow" => "Follow the logs" },
        commands: {}, bindings: ["keymap.normal <leader>zq plugin.filterer.filter", "keymap.normal <leader>zl plugin.filterer.follow"],
        events: [], options: [], option_types: {}, filetypes: []
      )
    end

    #: (Carat::PluginApi::Host) -> void
    def activate(host)
      @host = host
    end

    #: (String, Carat::PluginApi::Context) -> void
    def on_action(name, context)
      host = @host
      return if host.nil?
      if name == "plugin.filterer.follow"
        host.follow_container_logs(ID, "tab")
      else
        host.filter_container_logs(context.buffer, @pattern)
      end
      nil
    end
  end

  # The log of seven lines: an INFO line, an error with two trace lines, a
  # WARN line, an INFO line with a detail line after it.
  #: () -> Array[String]
  def self.lines
    ["INFO boot ok", "ERROR boom 0b7e", "  at app/a.rb:1", "  at app/b.rb:2", "WARN slow", "INFO again", "  detail 0b7e4d19"]
  end

  # An 80x24 editor with the filterer, the logs of the container open in a
  # tab holding the seven lines and then the extra lines of the count.
  #: (Filterer, Integer) -> Carat::Doubles::EditorHarness
  def self.session(filterer, extra)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 24, cols: 80, plugins: [filterer])
    h.open("a.txt")
    h.containers.add(ID, "web", "nginx:1", "running")
    h.containers.stream_logs(ID)
    h.type(" zl")
    h.wait
    all = lines
    i = 0
    while i < all.length
      h.containers.push_line(ID, all[i])
      i += 1
    end
    i = 0
    while i < extra
      h.containers.push_line(ID, "INFO filler #{i}")
      i += 1
    end
    h.wait
    h
  end

  # How many tasks the port holds that filter a log view.
  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.filters(h)
    list = h.tasks.running
    held = 0
    i = 0
    while i < list.length
      held += 1 if list[i].task_label == LABEL
      i += 1
    end
    held
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_containers_log_filter")
    hl = Carat::Domain::Highlight

    # Scenario "A filter keeps whole records": a text held by a line of an
    # error's trace shows the error and its whole trace, and the text held
    # by a detail line shows its INFO line before it; one task, one reload,
    # the rows those of before until the task ends.
    f = Filterer.new
    f.pattern = "0b7e"
    h = session(f, 0)
    page = h.assembly.logs.page_of(h.buffer.id)
    before = h.buffer.lines.dup
    changes = h.buffer.changes
    sent = h.tasks.submitted
    h.type(" zq")
    t.assert_equal([1, 1, before], [filters(h), h.tasks.submitted - sent, h.buffer.lines], "a request starts one task and leaves the rows as they were")
    h.wait
    t.assert_equal(["ERROR boom 0b7e", "  at app/a.rb:1", "  at app/b.rb:2", "INFO again", "  detail 0b7e4d19"], h.buffer.lines, "the rows hold the whole records that hold the text")
    t.assert_equal([0, 1, false], [filters(h), h.buffer.changes - changes, h.buffer.modified?], "the task ended with one reload and the buffer is unmodified")
    t.assert_equal(["0b7e", 5, 7], [page.filter, page.shown_count, page.source_count], "the page shows 5 of its 7 kept lines")

    # The pattern is the last search: its matches are tinted and n and N
    # walk the matches inside the filtered page with the count.
    last = h.assembly.last_search
    t.assert_equal(["0b7e", true], [last.pattern, last.shown], "the text became the last search, its matches shown")
    t.assert_equal([hl::SEARCH, true], [h.frame.hl_at(2, 13), h.frame.hl_at(6, 11) != h.frame.hl_at(6, 19)], "the matches of the page are tinted, one inside a dim run too")
    h.type("gg")
    h.type("n")
    t.assert_equal(true, h.message_row.end_with?("[1/2]"), "n finds the first match and counts it")
    h.type("n")
    t.assert_equal([true, 4], [h.message_row.end_with?("[2/2]"), h.cursor[0]], "n goes to the second match, in the filtered page")

    # A newer text cancels the older task: asked between two frames, as the
    # prompt's keys are, since a key of the harness ticks the port first.
    f = Filterer.new
    h = session(f, 0)
    requests = h.assembly.container_requests
    id = h.buffer.id
    sent = h.tasks.submitted
    cancelled = h.tasks.cancels.length
    requests.filter_container_logs("filterer", id, "0b7e")
    h.redraw
    requests.filter_container_logs("filterer", id, "boom")
    h.redraw
    t.assert_equal([1, 2, 1], [filters(h), h.tasks.submitted - sent, h.tasks.cancels.length - cancelled], "a newer text cancels the older task")
    h.wait
    t.assert_equal(["ERROR boom 0b7e", "  at app/a.rb:1", "  at app/b.rb:2"], h.buffer.lines, "the rows are those of the newer text")

    # A text asked back to the one the page shows leaves nothing to do.
    requests.filter_container_logs("filterer", id, "0b7e")
    h.redraw
    requests.filter_container_logs("filterer", id, "boom")
    h.redraw
    t.assert_equal(0, filters(h), "a text back to the shown one cancels the pending task")

    # The cursor stays on its source line when that is shown, else it is on
    # the next line shown, and clearing the filter keeps it on its line.
    f = Filterer.new
    f.pattern = "0b7e"
    h = session(f, 0)
    h.type("gg3j")
    h.type(" zq")
    h.wait
    t.assert_equal([2, "  at app/b.rb:2"], [h.cursor[0], h.lines[h.cursor[0]]], "the cursor stays on its source line")
    f.pattern = ""
    h.type(" zq")
    h.wait
    t.assert_equal([3, 7], [h.cursor[0], h.lines.length], "an empty text shows the whole log with the cursor on the same line")

    # Scenario "A filter keeps whole records": the case of the text is
    # smartcase and the text literal.
    f = Filterer.new
    f.pattern = "error"
    h = session(f, 0)
    h.type(" zq")
    h.wait
    t.assert_equal(3, h.buffer.line_count, "a lowercase text finds the upper case level word")
    f.pattern = "Error"
    h.type(" zq")
    h.wait
    t.assert_equal([""], h.buffer.lines, "a capital text is case-sensitive and finds no record")
    f.pattern = "a.rb:1"
    h.type(" zq")
    h.wait
    t.assert_equal(3, h.buffer.line_count, "a text with a dot is a literal")
    f.pattern = "a.rb:."
    h.type(" zq")
    h.wait
    t.assert_equal([""], h.buffer.lines, "a dot in the text is no wildcard")

    # The scan is paced: a page of many lines is scanned in slices, the task
    # parking between them.
    f = Filterer.new
    f.pattern = "filler 2499"
    h = session(f, 2500)
    passes = h.tasks.passes
    h.type(" zq")
    h.wait
    t.assert_equal([true, 1], [h.tasks.passes - passes >= 2, h.buffer.line_count], "a page of 2507 lines is scanned in slices of at most 1000 lines")

    # Scenario "A pathological filter stops at the budget": 500 lines of 4096
    # bytes and a text of 256 bytes cost more than the search budget, so the
    # task stops with E363, the page stays as it was, the text is given up
    # (no task starts again), and a text within the budget is taken.
    f = Filterer.new
    f.pattern = "x" * 256
    h = session(f, 0)
    i = 0
    while i < 500
      h.containers.push_line(ID, "INFO " + "a" * 4090)
      i += 1
    end
    h.wait
    page = h.assembly.logs.page_of(h.buffer.id)
    rows = h.buffer.line_count
    h.type(" zq")
    h.wait
    t.assert_equal([true, rows, "", ""], [h.message_row.include?("E363: search stopped"), h.buffer.line_count, page.filter, page.wanted], "a text the budget cannot pay for stops with E363 and leaves the page")
    sent = h.tasks.submitted
    h.redraw
    h.redraw
    t.assert_equal(sent, h.tasks.submitted, "the stopped text is not asked again by the next frames")
    f.pattern = "aaa"
    h.type(" zq")
    h.wait
    t.assert_equal(["aaa", 500], [page.filter, page.shown_count], "a text within the budget is taken on the same page")

    t.finish
  end
end

EditorContainersLogFilterTest.main if __FILE__ == $0
