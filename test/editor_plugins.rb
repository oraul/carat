require_relative "../carat/test_support"
require_relative "../carat/testing"
require_relative "../carat/plugins/hello/plugin"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module EditorPluginsTest
  D = Carat::Domain
  A = Carat::PluginApi
  E36 = "E36: Not enough room"
  E382 = "E382: Cannot write, 'buftype' option is set"
  INFO = "◆"

  # A test plugin that drives the window requests from key bindings and
  # reports every response in the message row.
  class Side < Carat::PluginApi::Plugin
    LINES = ["l0", "l1", "l2", "l3", "l4", "l5", "l6"]

    # @rbs @host: Carat::PluginApi::Host?

    #: () -> void
    def initialize
      @host = nil
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "side", version: "1.0.0", api_version: "2.0",
        actions: {
          "plugin.side.open" => "Open the list on the left",
          "plugin.side.right" => "Open the list on the right",
          "plugin.side.wide" => "Open a list too wide to fit",
          "plugin.side.pick" => "Report the cursor row of the list",
          "plugin.side.close" => "Close the list",
          "plugin.side.lines" => "Replace the list's lines",
          "plugin.side.nope" => "Replace the lines of a list that does not exist",
          "plugin.side.mark" => "Mark row 1 of the list as the current entry",
          "plugin.side.unmark" => "Mark no row of the list",
          "plugin.side.mark_far" => "Mark row 9 of the list",
          "plugin.side.mark_nope" => "Mark a row of a list that does not exist",
          "plugin.side.file" => "Open b.txt in the editing window",
          "plugin.side.far" => "Focus window id 9",
          "plugin.side.count" => "Report the count and the register",
          "plugin.side.here" => "Open b.txt in the side window itself",
          "plugin.side.panel" => "Open the log in the bottom panel",
          "plugin.side.other" => "Open another view on the left",
          "plugin.side.top" => "Open the list at a side that does not exist",
          "plugin.side.boom" => "Raise"
        },
        commands: {},
        bindings: ["keymap.normal <leader>to plugin.side.open", "keymap.normal <leader>tr plugin.side.right", "keymap.normal <leader>tw plugin.side.wide", "keymap.normal <leader>tc plugin.side.close", "keymap.normal <leader>tl plugin.side.lines", "keymap.normal <leader>tn plugin.side.nope", "keymap.normal <leader>ta plugin.side.mark", "keymap.normal <leader>ts plugin.side.unmark", "keymap.normal <leader>td plugin.side.mark_far", "keymap.normal <leader>tg plugin.side.mark_nope", "keymap.normal <leader>tf plugin.side.file", "keymap.normal <leader>tx plugin.side.far", "keymap.normal <leader>tt plugin.side.count", "keymap.normal <leader>th plugin.side.here", "keymap.normal <leader>tb plugin.side.panel", "keymap.normal <leader>tv plugin.side.other", "keymap.normal <leader>tu plugin.side.top", "keymap.normal <leader>tz plugin.side.boom"],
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
      keymap = ["keymap.normal <CR> plugin.side.pick"]
      answer = nil
      case name
      when "plugin.side.open" then answer = host.open_scratch("list", "left", 30, LINES, keymap)
      when "plugin.side.right" then answer = host.open_scratch("list", "right", 30, LINES, keymap)
      when "plugin.side.wide" then answer = host.open_scratch("wide", "left", 79, LINES, nil)
      when "plugin.side.pick" then host.message("picked row #{context.row} in window #{context.window}", false)
      when "plugin.side.close" then report(host.close_scratch("list"))
      when "plugin.side.lines" then report(host.set_scratch_lines("list", ["x"]))
      when "plugin.side.nope" then report(host.set_scratch_lines("nope", ["x"]))
      when "plugin.side.mark" then report(host.mark_scratch_row("list", 1))
      when "plugin.side.unmark" then report(host.mark_scratch_row("list", -1))
      when "plugin.side.mark_far" then report(host.mark_scratch_row("list", 9))
      when "plugin.side.mark_nope" then report(host.mark_scratch_row("nope", 0))
      when "plugin.side.file" then answer = host.open_file(host.editing_window.window, "b.txt")
      when "plugin.side.far" then answer = host.focus_window(9)
      when "plugin.side.here" then answer = host.open_file(host.scratch_window("list").window, "b.txt")
      when "plugin.side.panel" then answer = host.open_scratch("log", "bottom", 6, LINES, nil)
      when "plugin.side.other" then answer = host.open_scratch("other", "left", 20, LINES, nil)
      when "plugin.side.boom" then raise "boom"
      when "plugin.side.top" then answer = host.open_scratch("list", "top", 30, LINES, nil)
      when "plugin.side.count" then host.message("count #{context.count} register #{context.register.inspect} buffer #{context.buffer}", false)
      end
      report_window(answer.ok == true, answer.window.to_i, answer.message.to_s) unless answer.nil?
      nil
    end

    private

    #: (Carat::PluginApi::Response) -> void
    def report(response)
      host = @host
      return if host.nil?
      host.message("#{response.ok ? "ok" : "failed"} #{response.number} #{response.message}".rstrip, !response.ok)
      nil
    end

    # The fields of a window answer: the host's answer is untyped, and handed
    # whole to a typed method it would widen the parameter for every caller.
    #: (bool, Integer, String) -> void
    def report_window(ok, window, message)
      host = @host
      return if host.nil?
      host.message("#{ok ? "ok" : "failed"} #{window} #{message}".rstrip, !ok)
      nil
    end
  end

  # The registry's plugins, then the hello fixture, which is not in the
  # registry, and the side test plugin.
  #: () -> Array[untyped] # the rows read are mixed
  def self.plugin_list
    list = Carat::Plugins::Registry.all
    list << Carat::Plugins::Hello::Plugin.new
    list << Side.new
    list
  end

  # An editor on "a.txt" with "b.txt" on disk, the registry's plugins, the
  # hello and side plugins, and the given configuration.
  #: (Carat::Domain::Config, Integer, Integer) -> Carat::Doubles::EditorHarness
  def self.editor_with(config, rows, cols)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    files.put("b.txt", "zz\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: rows, cols: cols, plugins: plugin_list)
    h.open("a.txt")
    h
  end

  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    editor_with(Carat::Doubles::FixedConfig.defaults, 24, 80)
  end

  #: (untyped) -> Carat::Doubles::EditorHarness # a table value is mixed
  def self.session(keys)
    h = editor
    h.type(keys)
    h
  end

  # Every window as [row, col, text rows, columns, name].
  #: (Carat::Doubles::EditorHarness) -> Array[untyped] # the rows read are mixed
  def self.shape(h)
    out = []
    h.windows.each do |w|
      buffer = h.state.tab.layout.window_at(h.state.tab.layout.leaves[out.length]).buffer
      name = buffer.display_name
      out << [Carat::Json.element(w, 0), Carat::Json.element(w, 1), Carat::Json.element(w, 2), Carat::Json.element(w, 3), name.nil? ? "" : name]
    end
    out
  end

  # Plugin windows: rows are [label, keys, [message, windows]]. A side
  # window is a sidebar slot's, its first row the slot's header.
  LEFT = [[1, 0, 21, 30, "list"], [0, 31, 22, 49, "a.txt"]]

  RIGHT = [[0, 0, 22, 49, "a.txt"], [1, 50, 21, 30, "list"]]

  # A plugin that raises is disabled in the running editor.
  class Boom < Carat::PluginApi::Plugin
    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(name: "boom", version: "1.0.0", api_version: "2.0", actions: { "plugin.boom.go" => "Raise" }, commands: {}, bindings: ["keymap.normal <Space>kk plugin.boom.go"], events: [:cursor_move, :buffer_open], options: [], option_types: {}, filetypes: [])
    end

    #: (String, Carat::PluginApi::Context) -> void
    def on_action(name, context)
      raise ArgumentError, "boom"
    end

    #: (Carat::PluginApi::Event) -> void
    def on_event(event)
      raise ArgumentError, "event boom"
    end
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_plugins")

    # The hello plugin: rows are [label, keys, message].
    t.table([
      ["the default binding greets with the info icon and the open count", " hh", "#{INFO} Hello, world! 1 buffer opened"],
      ["the ex command greets", ":Hello<CR>", "#{INFO} Hello, world! 1 buffer opened"],
      ["the abbreviation greets", ":Hel<CR>", "#{INFO} Hello, world! 1 buffer opened"],
      ["a spelling between the abbreviation and the name greets", ":Hell<CR>", "#{INFO} Hello, world! 1 buffer opened"],
      ["the argument is the name", ":Hello Ada<CR>", "#{INFO} Hello, Ada! 1 buffer opened"],
      ["a partial abbreviation is unknown", ":He<CR>", "E492: Not an editor command: He"],
      ["the first greeting loads the plugin, which counts the buffer open then and every open after", " hh:e b.txt<CR> hh", "#{INFO} Hello, world! 2 buffers opened"],
      ["a count reaches the plugin", "3 tt", "count 3 register \"\" buffer 1"],
      ["a register reaches the plugin", "\"a tt", "count 0 register \"a\" buffer 1"],
      ["an unknown plugin action reports it", ":Nope<CR>", "E492: Not an editor command: Nope"]
    ]) do |keys|
      session(keys).message
    end

    h = session(" hh")
    t.assert_equal({ "hello" => "hello 1" }, h.assembly.plugin_ui.segments, "greeting sets the status segment")
    t.assert_equal("hello 1       1:1", h.status_row[-17, 17], "the segment shows on the status bar before the position")
    h.type(" hh<C-w>v")
    t.assert_equal("hello 2       1:1", h.row(22)[-17, 17], "the bar shows the segment")
    t.assert_equal(h.row(22).index("hello"), h.row(22).rindex("hello"), "one bar under both windows shows it once")
    t.assert_equal("", h.message, "a window command clears the message")

    # The configuration: disabled, options, bindings, icons.
    config = Carat::Doubles::FixedConfig.with("plugin.hello.enabled false\n")
    h = editor_with(config, 24, 80)
    h.type(" hh")
    t.assert_equal(["", [0, 0]], [h.message, h.cursor], "a disabled plugin's binding does nothing")
    h.type(":Hello<CR>")
    t.assert_equal("E492: Not an editor command: Hello", h.message, "a disabled plugin's command is unknown")
    t.assert_equal(["disabled in the configuration", true], [h.plugins.reason("hello"), h.plugins.enabled?("side")], "only the disabled plugin is off")
    config = Carat::Doubles::FixedConfig.with("plugin.hello.greeting Hi\n")
    h = editor_with(config, 24, 80)
    h.type(":Hello<CR>")
    t.assert_equal("#{INFO} Hi, world! 1 buffer opened", h.message, "an option from the configuration reaches the plugin")
    config = Carat::Doubles::FixedConfig.with("plugin.hello.greeting \"Good day\" again\nplugin.hello.volume 3\nplugin.hello.enabled maybe\nplugin.nope.enabled true\nplugin.hello\n")
    h = editor_with(config, 24, 80)
    h.type(":Hello<CR>")
    t.assert_equal(["#{INFO} Hello, world! 1 buffer opened", [], [".caratrc:1: plugin.hello.greeting takes one word", ".caratrc:2: plugin hello has no option volume", ".caratrc:3: plugin.hello.enabled takes true or false", ".caratrc:4: unknown plugin nope", ".caratrc:5: unknown setting plugin.hello"]], [h.message, h.plugins.errors, h.assembly.config_errors], "a wrong option, an unknown option or plugin, and a bad enabled line are reported by file and line and keep the defaults")
    config = Carat::Doubles::FixedConfig.with("plugin.hello.enabled false\nplugin.hello.enabled true\n")
    h = editor_with(config, 24, 80)
    t.assert_equal(true, h.plugins.enabled?("hello"), "a later enabled line wins")
    config = Carat::Doubles::FixedConfig.with("keymap.normal <leader>hh cursor.down\n")
    h = editor_with(config, 24, 80)
    h.type(" hh")
    t.assert_equal(["", [1, 0]], [h.message, h.cursor], "a configuration binding replaces the plugin's")
    config = Carat::Doubles::FixedConfig.with("keymap.normal <leader>hh none\n")
    h = editor_with(config, 24, 80)
    h.type(" hh")
    t.assert_equal(["", [0, 0]], [h.message, h.cursor], "a none configuration binding removes the plugin's")
    config = Carat::Doubles::FixedConfig.with("option.icons ascii\n")
    h = editor_with(config, 24, 80)
    h.type(":Hello<CR>")
    t.assert_equal("i Hello, world! 1 buffer opened", h.message, "the ascii set gives the plugin its icon")
    config = Carat::Doubles::FixedConfig.with("option.icons unicode\n")
    h = editor_with(config, 24, 80)
    h.type(":Hello<CR>")
    t.assert_equal("◆ Hello, world! 1 buffer opened", h.message, "the unicode set too")

    # Every plugin disabled: the editor starts, edits, saves, and quits.
    config = Carat::Doubles::FixedConfig.with("plugin.hello.enabled false\nplugin.side.enabled false\nplugin.explorer.enabled false\n")
    h = editor_with(config, 24, 80)
    t.assert_equal("\"a.txt\" 3L, 14B", h.message, "the file opens")
    h.type("x:w<CR>")
    t.assert_equal(["ne", "two", "three"], h.lines, "x edits")
    t.assert_equal("ne\ntwo\nthree\n", h.files.get("a.txt"), "the file is written")
    h.type(":q<CR>")
    t.assert_equal(true, h.quit?, "the editor quits")
    t.assert_equal([false, false, false], [h.plugins.enabled?("hello"), h.plugins.enabled?("side"), h.plugins.enabled?("explorer")], "every plugin was off")

    t.table([
      ["a side window on the left, with its window id", " to", ["ok 2", LEFT, 1]],
      ["a side window on the right", " tr", ["ok 2", RIGHT, 2]],
      ["the width survives equalize", " to<C-w>=", ["", LEFT, 1]],
      ["the width survives a split of the other window, the file windows under their winbars", " to<C-w>l<C-w>v<C-w>=", ["", [[1, 0, 21, 30, "list"], [1, 31, 21, 24, "a.txt"], [1, 56, 21, 24, "a.txt"]], 2]],
      ["reopening focuses the side window", " to<C-w>l to", ["ok 2", LEFT, 1]],
      ["no room reports E36", " tw", ["failed 0 #{E36}", [[0, 0, 22, 80, "a.txt"]], 1]],
      ["the plugin closes its window", " to tc", ["ok 0", [[0, 0, 22, 80, "a.txt"]], 1]],
      ["the plugin closes the view a hidden slot keeps", " to ls tc", ["ok 0", [[0, 0, 22, 80, "a.txt"]], 1]],
      ["closing a list that is not shown fails", " tc", ["failed 0 No window shows list", [[0, 0, 22, 80, "a.txt"]], 1]],
      [":q closes the side window", " to:q<CR>", ["", [[0, 0, 22, 80, "a.txt"]], 1]],
      ["Ctrl-W q closes the side window", " to<C-w>q", ["", [[0, 0, 22, 80, "a.txt"]], 1]],
      ["open a file in the file window, id 1", " to tf", ["ok 1 \"b.txt\" 1L, 3B", [[1, 0, 21, 30, "list"], [1, 31, 21, 49, "b.txt"]], 2]],
      ["focusing a missing window fails", " to tx", ["failed 0 No window 9", LEFT, 1]],
      ["a panel at the bottom, its header on its first row", " tb", ["ok 2", [[0, 0, 16, 80, "a.txt"], [18, 0, 4, 80, "log"]], 2]],
      ["the panel keeps its height through a split and equalize, the file windows under their winbars", " tb<C-w>k<C-w>s<C-w>=", ["", [[1, 0, 7, 80, "a.txt"], [9, 0, 7, 80, "a.txt"], [18, 0, 4, 80, "log"]], 1]],
      ["the panel goes between a sidebar and the edge", " to tb", ["ok 3", [[1, 0, 21, 30, "list"], [0, 31, 16, 49, "a.txt"], [18, 31, 4, 49, "log"]], 3]],
      ["a sidebar beside the panel leaves it under the file", " tb to", ["ok 3", [[1, 0, 21, 30, "list"], [0, 31, 16, 49, "a.txt"], [18, 31, 4, 49, "log"]], 1]],
      ["a second view takes the left slot's window", " to tv", ["ok 2", [[1, 0, 21, 30, "other"], [0, 31, 22, 49, "a.txt"]], 1]],
      ["the first view comes back in the same window", " to tv to", ["ok 2", LEFT, 1]],
      ["an unknown side is refused", " tu", ["failed 0 No side top: left, right, or bottom", [[0, 0, 22, 80, "a.txt"]], 1]],
      ["the panel toggles off and on", " tb<C-w>k lp lp", ["", [[0, 0, 16, 80, "a.txt"], [18, 0, 4, 80, "log"]], 1]],
      ["a closed slot window empties the slot", " to:q<CR> ls", ["No view in the left sidebar", [[0, 0, 22, 80, "a.txt"]], 1]]
    ]) do |keys|
      h = session(keys)
      [h.message, shape(h), h.window_index]
    end
    # Scenario: a hidden slot's view is let go: closed by its plugin, or left by a plugin that raised
    # Scenario: close_scratch lets go of a hidden slot's view
    h = session(" to ls tc")
    t.assert_equal([true, false], [h.assembly.buffers.scratch_for("side", "list").nil?, h.state.tab.slot(:left).occupied?], "the plugin's close lets go of the view its hidden slot kept: the buffer leaves the list and the slot is empty")
    # Scenario: A disabled plugin leaves no hidden slot's view
    h = session(" to ls tz")
    t.assert_equal([true, false], [h.assembly.buffers.scratch_for("side", "list").nil?, h.state.tab.slot(:left).occupied?], "a plugin that raised leaves no hidden slot holding its view")
    h = session(" to tv")
    t.assert_equal([" list  other", Carat::Domain::Highlight::SIDEBAR_LAYER + Carat::Domain::Highlight::SIDEBAR_BRANCH, Carat::Domain::Highlight::SIDEBAR_LAYER + Carat::Domain::Highlight::SIDEBAR_PROJECT], [h.row(0)[0, 30].rstrip, h.frame.hl_at(0, 1), h.frame.hl_at(0, 7)], "the header lists both views, the shown one bright and the other dim")
    t.assert_equal(true, h.assembly.buffers.scratch_for("side", "list").nil?, "the view let go leaves the buffer list")
    # Scenarios "A one-view left sidebar reads the head" and "The head over the header of two views", under a tab row: the project heads the tab row, the views' header
    # stands under it, and the window starts below both; with one view the window starts under the tab row.
    h = session(":e b.txt<CR> to tv")
    t.assert_equal([" proj", " list  other", [2, 0, 20, 30, "other"]], [h.row(0)[0, 5], h.row(1)[0, 12], shape(h)[0]], "two views under a tab row keep the header under the project head")
    h = session(":e b.txt<CR> to")
    t.assert_equal([" proj", "l0", [1, 0, 21, 30, "list"]], [h.row(0)[0, 5], h.row(1)[0, 2], shape(h)[0]], "one view under a tab row has no header row: its text starts under the head")

    h = editor_with(Carat::Doubles::FixedConfig.with("option.layout.left_width 24\noption.layout.panel_height 4\n"), 24, 80)
    h.type(" to tb")
    t.assert_equal([[1, 0, 21, 24, "list"], [0, 25, 18, 55, "a.txt"], [20, 25, 2, 55, "log"]], shape(h), "the configured sizes win over the sizes the views ask for")

    # The scratch keymap, its fallback, and its scope.
    h = session(" to")
    t.assert_equal(Side::LINES, h.lines, "the side window shows the plugin's lines")
    h.type(":set syntax?<CR>")
    t.assert_equal("  syntax=", h.message, "a plugin that declares no filetype of its name leaves its scratch buffer without syntax")
    t.assert_equal("list", h.status_row[11, 4], "the status bar shows its title")
    h.type("jj<CR>")
    t.assert_equal([[2, 0], "picked row 2 in window 2"], [h.cursor, h.message], "j falls through to the mode's keymap and Enter runs the plugin's action")
    h.type("<C-w>l<CR>")
    t.assert_equal(["", 2], [h.message, h.window_index], "the scratch keymap does not apply in the file window")
    h.type("<C-w>h")
    t.assert_equal("list", h.status_row[11, 4], "back in the side window")
    t.assert_equal(["a.txt", ""], h.buffer_paths, "the scratch buffer is listed without a path")
    h.type(":q<CR>")
    t.assert_equal([["a.txt"], 1], [h.buffer_paths, h.window_count], "quitting the side window drops the scratch buffer")

    # Replacing the lines, writing, and quitting with a scratch buffer.
    h = session(" to5j")
    t.assert_equal([5, 0], h.cursor, "the cursor is on row 5 of the list")
    h.type(" tl")
    t.assert_equal([["x"], [0, 0], "ok 0", " NORMAL    list"], [h.lines, h.cursor, h.message, h.status_row[0, 16]], "the lines are replaced, the cursor clamped, and the buffer unmodified")
    h.type(" tn")
    t.assert_equal("failed 0 No scratch buffer nope", h.message, "an unknown title fails")
    h.type(":w<CR>")
    t.assert_equal(E382, h.message, "writing a scratch buffer is refused")

    # Marking a row (API 2.17). Scenarios: A plugin marks a row, A row
    # outside the buffer, and Clearing the mark: the row is kept on the
    # buffer, a row outside it or an unknown title fails, -1 clears it, and
    # new lines clear it.
    h = session(" to")
    t.assert_equal(-1, h.buffer.marked_row, "a new scratch buffer has no marked row")
    h.type(" ta")
    t.assert_equal(["ok 0", 1], [h.message, h.buffer.marked_row], "mark_scratch_row marks the row")
    h.type(" td")
    t.assert_equal(["failed 0 Row 9 is outside the buffer", 1], [h.message, h.buffer.marked_row], "a row outside the buffer fails and changes nothing")
    h.type(" tg")
    t.assert_equal(["failed 0 No scratch buffer nope", 1], [h.message, h.buffer.marked_row], "an unknown title fails")
    h.type(" ts")
    t.assert_equal(["ok 0", -1], [h.message, h.buffer.marked_row], "-1 clears the mark")
    h.type(" ta tl")
    t.assert_equal(-1, h.buffer.marked_row, "set_scratch_lines clears the mark")
    h.type("x")
    t.assert_equal([[""], true], [h.lines, h.buffer.modified?], "editing the scratch buffer is allowed")
    h.type(":qa<CR>")
    t.assert_equal(true, h.quit?, "quit-all ignores the scratch buffer's changes")
    h = session(" to<C-w>lx<C-w>h tl")
    h.type(":wa<CR>")
    t.assert_equal(["\"a.txt\" 3L, 13B written", "ne\ntwo\nthree\n"], [h.message, h.files.get("a.txt")], "write-all skips the scratch buffer")
    h.type(":q<CR>:q<CR>")
    t.assert_equal(true, h.quit?, "and the editor quits")
    h = session(" to tf")
    t.assert_equal([2, ["zz"]], [h.window_index, h.lines], "open_file shows the file in window 2 and makes it current")
    h.type("<C-w>c")
    t.assert_equal([1, false], [h.window_count, h.quit?], "closing the file window with Ctrl-W c leaves the side window")
    h.type(":q<CR>")
    t.assert_equal(true, h.quit?, "quitting the last side window ends the editor")

    # Quitting the last file window beside a side window ends the editor, or
    # closes its tab page: rows are [label, keys, [quit, windows, tab pages,
    # message]].
    t.table([
      [":q beside a side window ends the editor", " to<C-w>l:q<CR>", [true, 2, 1, ""]],
      ["Ctrl-W q there too", " to<C-w>l<C-w>q", [true, 2, 1, ""]],
      [":wq there too", " to<C-w>l:wq<CR>", [true, 2, 1, ""]],
      [":x there too", " to<C-w>l:x<CR>", [true, 2, 1, ""]],
      [":q on a modified buffer is refused", " to<C-w>lx:q<CR>", [false, 2, 1, "E37: No write since last change (add ! to override)"]],
      [":q! there ends the editor", " to<C-w>lx:q!<CR>", [true, 2, 1, ""]],
      [":q in the side window closes only it", " to:q<CR>", [false, 1, 1, ""]],
      [":q in a split file window closes it", " to<C-w>l<C-w>v:q<CR>", [false, 2, 1, ""]],
      [":q in a second tab page closes that tab page", ":tabnew b.txt<CR> to<C-w>l:q<CR>", [false, 1, 1, ""]]
    ]) do |keys|
      h = session(keys)
      [h.quit?, h.window_count, h.tab_count, h.message]
    end

    # The open file request and scratch buffers across tab pages.
    h = session(" to<C-w>lx<C-w>h tf")
    t.assert_equal([["zz"], ["a.txt", "", "b.txt"], true], [h.lines, h.buffer_paths, h.assembly.buffers.buffer_at(0).modified?], "opening over a modified buffer keeps it hidden in the list")
    h = session(" to th")
    t.assert_equal([["zz"], false, 2], [h.lines, h.state.window.fixed_width, h.window_count], "a side window that takes a file loses its fixed width")
    h = session(" to tfx tf")
    t.assert_equal(["ok 1", 2, ["z"], true], [h.message, h.window_index, h.lines, h.buffer.modified?], "opening the file a window already shows leaves it as it is, changes kept")
    h = session(" to:tabnew<CR> to")
    titles = []
    i = 0
    while i < h.assembly.buffers.count
      titles << h.assembly.buffers.buffer_at(i).title
      i += 1
    end
    t.assert_equal([2, 2, 2], [h.tab_count, h.tab_index, h.window_count], "a side window opens in the second tab page")
    t.assert_equal(["", "list", ""], titles, "and shows the one scratch buffer the first tab page shows")
    h.type("<C-PageDown>")
    t.assert_equal([2, "list"], [h.window_count, h.state.window.buffer.title], "the first tab page still shows it")

    # A side window has no line numbers.
    h = session(" to")
    t.assert_equal([" proj", "l0", "l1"], [h.row(0)[0, 5], h.row(1)[0, 2], h.row(2)[0, 2]], "the side window's rows start at its first column, under its head")

    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Boom.new])
    h.open("a.txt")
    t.assert_equal([false, true], [h.plugins.active?("boom"), h.plugins.enabled?("boom")], "a plugin with an action hears no event before its first trigger, so nothing raised at startup")
    h.plugins.activate("boom")
    h.type("l")
    t.assert_equal(["Plugin boom disabled: event boom", true], [h.message, h.state.message_error], "a raise in an event once active disables the plugin")
    h.type(" kk")
    t.assert_equal(["", [0, 1]], [h.message, h.cursor], "its binding went with it")
    h.type("x")
    t.assert_equal([["oe", "two"], ""], [h.lines, h.message], "the editor goes on editing")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Boom.new])
    h.assembly.plugins.register(Side.new)
    h.open("a.txt")
    h.plugins.activate("boom")
    h.type("l")
    t.assert_equal(true, h.plugins.enabled?("boom") == false, "the event plugin is off again")

    # Configuration problems are reported when the configuration loads, with
    # the file and line; the binding is not added and the rest loads. A
    # plugin's action, enabled or not, is a known name. The user file binds
    # them, since a project file binds no plugin action.
    config = Carat::Doubles::FixedConfig.with_user("keymap.normal zq foo.bar\nkeymap.normal zh plugin.hello.greet\n")
    h = editor_with(config, 24, 80)
    t.assert_equal([["~/.config/carat/caratrc:1: unknown action foo.bar"], "~/.config/carat/caratrc:1: unknown action foo.bar", true], [h.assembly.config_errors, h.message, h.state.message_error], "an unknown action is reported after startup with the file and line")
    h.type("zq")
    t.assert_equal([[0, 0], ""], [h.cursor, h.message], "the refused binding does nothing")
    h.type("zh")
    t.assert_equal("#{INFO} Hello, world! 1 buffer opened", h.message, "a binding of a plugin action loads")
    config = Carat::Doubles::FixedConfig.with_user("option.theme solarized\nkeymap.normal zq foo.bar\nkeymap.insert zw foo.baz\noption.tabstop wide\n")
    h = editor_with(config, 24, 80)
    t.assert_equal(["~/.config/carat/caratrc:1: unknown theme solarized", "~/.config/carat/caratrc:2: unknown action foo.bar", "~/.config/carat/caratrc:3: unknown action foo.baz", "~/.config/carat/caratrc:4: option.tabstop takes a number"], h.assembly.config_errors, "every problem is reported in file and line order")
    t.assert_equal("~/.config/carat/caratrc:1: unknown theme solarized (and 3 more)", h.message, "the message row shows the first with the count of the others")
    t.assert_equal([], editor.assembly.config_errors, "the default configuration has no problem")

    t.finish
  end
end

EditorPluginsTest.main if __FILE__ == $0
