require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module UseCasesActionsTest
  U = Carat::UseCases
  D = Carat::Domain

  # A handler that answers its own name, for the table rules.
  class EchoHandler < Carat::UseCases::ActionHandler
    # @rbs @text: String

    #: (String, Symbol) -> void
    def initialize(text, kind)
      super(kind: kind, repeat: false)
      @text = text
    end

    # @rbs state: Carat::Domain::EditorState
    # @rbs command: Carat::Domain::Command
    def call(state, command)
      Carat::UseCases::Outcome.success(@text)
    end
  end

  # An ex handler that answers its own full name.
  class EchoCommandHandler < Carat::UseCases::ExHandler
    # @rbs state: Carat::Domain::EditorState
    # @rbs command: Carat::Domain::ExCommand
    def call(state, command)
      Carat::UseCases::Outcome.success(@name.full)
    end
  end

  #: () -> Carat::Domain::EditorState
  def self.state
    Carat::Domain::EditorState.new(message_history: Carat::Domain::MessageHistory.new, tabs: Carat::Domain::TabList.new(window: Carat::Domain::Window.new(buffer: Carat::Domain::Buffer.from_text("", nil))), options: Carat::Domain::Options.new)
  end

  # The action names a section of docs/actions.md lists, from the first
  # column of each table row and from the backticked names of the Reserved
  # paragraph; the Plugins section is the plugins' own.
  #: (String) -> Array[String]
  def self.documented(text)
    names = []
    section = ""
    text.each_line do |line|
      if line.start_with?("## ")
        section = line.strip
        next
      end
      next unless section == "## Implemented" || section == "## Reserved"
      cell = line
      if line.start_with?("| ")
        cells = line.split("|")
        cell = cells.length > 1 ? cells[1] : ""
      end
      spans = cell.split("`")
      k = 1
      while k < spans.length
        names << spans[k] if spans[k].match?(/\A[a-z0-9_]+(\.[a-z0-9_]+)+\z/)
        k += 2
      end
    end
    names.uniq.sort
  end

  # What drifted: the names the table has and the document lacks, and the
  # names the document has and the table lacks.
  #: (Array[String], Array[String]) -> Array[untyped] # the rows read are mixed
  def self.drift(table_names, doc_names)
    [table_names.sort - doc_names, doc_names - table_names.sort]
  end

  #: () -> void
  def self.main
    # The input ports of the core: the action table and the ex table with
    # their registration rules, the ex name matcher, the kinds the grammar
    # reads, every registered handler returning an Outcome, and the action
    # table kept in step with docs/actions.md.
    t = Carat::Testing.new("use_cases_actions")

    # ------------------------------------------------------------ action table

    table = U::ActionTable.new
    t.assert_equal([true, true, false], [table.register("probe.one", EchoHandler.new("one", :motion), "Probe one"), table.register("probe.two", EchoHandler.new("two", :action), "Probe two"), table.register("probe.one", EchoHandler.new("again", :action), "Probe again")], "a name registers once and a second registration is refused")
    found = table.find("probe.one")
    t.assert_equal(["one", true, false], [found.nil? ? "" : found.call(state, D::Command.plain("probe.one")).message, found.nil? ? false : found.reads_as?(:motion), found.nil? ? true : found.reads_as?(:action)], "find returns the first handler registered for the name")
    t.assert_equal([false, false], [found.nil? ? true : found.repeats?, found.nil? ? true : found.reads_as?(:find)], "a handler built not to repeat does not, and reads as its own kind alone")
    t.assert_equal([true, :action], [table.find("probe.three").nil?, table.kind_of("probe.three")], "an unknown name has no handler and reads as a plain action")
    t.assert_equal([true, false], [table.register_namespace("plugin.", EchoHandler.new("plugin", :action)), table.register_namespace("other.", EchoHandler.new("other", :action))], "one namespace handler registers")
    via = table.find("plugin.any.thing")
    t.assert_equal(["plugin", true], [via.nil? ? "" : via.call(state, D::Command.plain("plugin.any.thing")).message, table.find("plugins.any").nil?], "a name under the namespace finds its handler and a near miss does not")
    t.assert_equal([["probe.one", "probe.two"], 2], [table.names, table.count], "names lists the registered names in order")
    t.assert_equal(["Probe one", "Probe two", "", ""], [table.describe("probe.one"), table.describe("probe.two"), table.describe("probe.three"), table.describe("plugin.any.thing")], "describe answers the first registration's description, and nothing for an unknown or namespace name")

    # ---------------------------------------------------------------- ex names

    t.cases([
      ["a spec with a suffix", ["w[rite]", "w"], ["w", "write", true]],
      ["the full name", ["w[rite]", "write"], ["w", "write", true]],
      ["a spelling between", ["vs[plit]", "vsp"], ["vs", "vsplit", true]],
      ["shorter than the abbreviation", ["tabfir[st]", "tabf"], ["tabfir", "tabfirst", false]],
      ["longer than the full name", ["vs[plit]", "vsplitx"], ["vs", "vsplit", false]],
      ["not a prefix", ["clo[se]", "clx"], ["clo", "close", false]],
      ["a spec without brackets", ["new", "new"], ["new", "new", true]],
      ["a spec without brackets abbreviated", ["new", "ne"], ["new", "new", false]],
      ["case matters", ["tabN[ext]", "tabn"], ["tabN", "tabNext", false]]
    ]) do |input|
      name = D::ExName.parse(input[0])
      [name.short, name.full, name.match?(input[1])]
    end
    t.assert_equal(["w[rite]", "new"], [D::ExName.parse("w[rite]").to_s, D::ExName.parse("new").to_s], "a name prints in Vim's notation")

    # ---------------------------------------------------------------- ex table

    commands = U::ExTable.new
    t.assert_equal([true, true, false, false], [commands.register(EchoCommandHandler.new(spec: "fi[nd]"), "Find a thing"), commands.register(EchoCommandHandler.new(spec: "fix"), "Fix a thing"), commands.register(EchoCommandHandler.new(spec: "fi[nd]"), "Find again"), commands.register(EchoCommandHandler.new(spec: "fix[up]"), "Fix up")], "a name or abbreviation registers once")
    t.table([
      ["the abbreviation", "fi", "find"],
      ["a spelling between", "fin", "find"],
      ["the full name", "find", "find"],
      ["the second command", "fix", "fix"],
      ["an unknown name", "fo", ""],
      ["an empty name", "", ""]
    ]) do |typed|
      # The table's value is untyped; the ex command takes a typed name.
      name = typed.to_s
      handler = commands.find(name)
      handler.nil? ? "" : handler.call(state, D::ExCommand.new(range: "", name: name, bang: false, args: "", literal: "")).message
    end
    ordered = U::ExTable.new
    ordered.register(EchoCommandHandler.new(spec: "ma[rk]"), "Mark")
    ordered.register(EchoCommandHandler.new(spec: "m[ove]"), "Move")
    t.assert_equal(["move", "mark"], [ordered.full_name("m"), ordered.full_name("ma")], "when two names accept a typed name the first registered wins")
    t.assert_equal(["fi[nd]", "fix"], commands.names, "names lists the registered names in Vim's notation")
    t.assert_equal(["Find a thing", "Fix a thing", ""], [commands.describe("find"), commands.describe("fix"), commands.describe("fixup")], "a description arrives with its registration, and a refused registration adds none")

    # ---------------------------------------------------- the editor's tables

    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one two\nthree\n")
    h = Carat::Doubles::EditorHarness.default(files, 12, 40)
    actions = h.assembly.actions
    t.table([
      ["h is a motion", "cursor.left", :motion],
      ["f reads a character", "motion.find_forward", :find],
      ["d is a pending operator", "operator.delete", :operator],
      ["x completes at once", "operator.delete_char", :action],
      ["iw is a text object", "textobject.inner_word", :text_object],
      ["the register prefix", "register.select", :register],
      ["visual r reads a character", "visual.replace", :char],
      ["a search prompt", "search.forward", :search],
      ["a plugin action completes at once", "plugin.hello.greet", :action],
      ["an unknown name completes at once", "nothing.here", :action]
    ]) do |name|
      actions.kind_of(name)
    end

    # What the dispatcher asks a handler: whether it is a motion and whether
    # it is a change the dot command repeats.
    t.table([
      ["h is a motion and no change", "cursor.left", [true, false]],
      ["f reads a character and is no change", "motion.find_forward", [false, false]],
      ["d is an operator and a change", "operator.delete", [false, true]],
      ["x is a change", "operator.delete_char", [false, true]],
      ["the plugin namespace handler is no motion and no change", "plugin.hello.greet", [false, false]]
    ]) do |name|
      handler = actions.find(name.to_s)
      handler.nil? ? [false, false] : [handler.reads_as?(:motion), handler.repeats?]
    end

    # Every registered handler, run in a fresh editor on a plain command,
    # returns an Outcome; the namespace handler too.
    names = actions.names
    wrong = []
    i = 0
    while i < names.length
      fresh = Carat::Doubles::EditorHarness.default(files, 12, 40)
      fresh.open("a.txt")
      handler = fresh.assembly.actions.find(names[i])
      if handler.nil?
        wrong << "#{names[i]}: no handler"
      else
        result = handler.call(fresh.state, D::Command.plain(names[i]))
        wrong << names[i] unless result.is_a?(Carat::UseCases::Outcome)
      end
      i += 1
    end
    t.assert_equal([], wrong, "every registered action handler returns an Outcome")
    t.assert_true(names.length >= 100, "the table holds every core action")

    # Every entry of the project allowlist names a registered action, so
    # a rename cannot leave it stale, and the registered actions it
    # leaves out are exactly the writes, the quits, and the command
    # line's own actions; every plugin action is refused too.
    stale = []
    i = 0
    while i < D::Config::PROJECT_BINDABLE.length
      entry = D::Config::PROJECT_BINDABLE[i]
      named = false
      k = 0
      while k < names.length
        named = true if entry.end_with?(".") ? names[k].start_with?(entry) : names[k] == entry
        k += 1
      end
      stale << entry unless named
      i += 1
    end
    refused = []
    i = 0
    while i < names.length
      refused << names[i] unless D::Config.project_bindable?(names[i]) || names[i].start_with?("cmdline.")
      i += 1
    end
    command_line = 0
    i = 0
    while i < names.length
      command_line += 1 if names[i].start_with?("cmdline.") && !D::Config.project_bindable?(names[i])
      i += 1
    end
    t.assert_equal([], stale, "every entry of the project allowlist names a registered action")
    # So does every entry of the text-entry modes' list, named whole.
    unregistered = []
    i = 0
    while i < D::Config::TEXT_BINDABLE.length
      entry = D::Config::TEXT_BINDABLE[i]
      unregistered << entry unless names.include?(entry) && D::Config.project_bindable?(entry)
      i += 1
    end
    t.assert_equal([], unregistered, "every action a project file may bind in a text-entry mode is registered and allowed")
    t.assert_equal(["file.save", "hints.window", "logs.clear", "logs.filter", "logs.next_error", "logs.next_warning", "logs.open", "logs.previous_error", "logs.previous_warning", "logs.restart", "logs.yank", "quit.all", "quit.write_all", "window.quit"], refused.sort, "the project allowlist leaves out the writes, the quits, hints.window, and the log tab's actions")
    t.assert_true(command_line > 0, "the command line has actions a project file may not bind")
    t.assert_equal([false, false, true], [D::Config.project_bindable?("plugin.explorer.delete"), D::Config.project_bindable?("window.quit_all"), D::Config.project_bindable?("window.split")], "a plugin action and an unnamed window action are refused")

    # Every core action is described in 1 to 32 characters for the key
    # hints.
    undescribed = []
    i = 0
    while i < names.length
      text = actions.describe(names[i])
      undescribed << "#{names[i]}: #{text}" if text.empty? || text.length > 32
      i += 1
    end
    t.assert_equal([], undescribed, "every core action has a description of 1 to 32 characters")

    # Every named ex command is described in 1 to 32 characters for the
    # command palette, by the registration that names it: a command
    # registered with an empty description fails here.
    full = h.assembly.commands.full_names
    plain = []
    i = 0
    while i < full.length
      text = h.assembly.commands.describe(full[i])
      plain << "#{full[i]}: #{text}" if text.empty? || text.length > 32
      i += 1
    end
    t.assert_equal([], plain, "every ex command has a description of 1 to 32 characters")
    t.assert_true(full.length >= 40, "the ex table lists every named command")
    t.table([
      ["a window action", "window.split", "Split window"],
      ["a motion from the domain's list", "motion.word_forward", "Next word"],
      ["a find motion", "motion.till_backward", "Till character backward"],
      ["a search motion", "search.partial_word_backward", "Partial word backward"],
      ["the last text object", "textobject.a_backtick", "Around backticks"],
      ["an operator", "operator.dedent", "Dedent"],
      ["the save action", "file.save", "Save file"],
      ["the quit all action", "quit.all", "Quit all"],
      ["a buffer action", "buffer.delete", "Delete buffer"],
      ["a plugin action has no core description", "plugin.explorer.toggle", ""],
      ["an unknown name has none", "nothing.here", ""]
    ]) do |name|
      actions.describe(name.to_s)
    end
    plugin = actions.find("plugin.none.go")
    outcome = plugin.nil? ? U::Outcome.none : plugin.call(h.state, D::Command.plain("plugin.none.go"))
    t.assert_equal([false, "No plugin named none"], [outcome.ok, outcome.message], "the plugin namespace handler returns the host's refusal as an Outcome")

    # ------------------------------------------------- docs/actions.md in step

    doc_names = documented(File.read("docs/actions.md"))
    t.assert_equal([[], []], drift(names, doc_names), "the action table and docs/actions.md list the same actions")
    t.assert_equal([["a.one"], ["b.two"]], drift(["a.one", "c.three"], ["b.two", "c.three"]), "a drift is reported in both directions")
    t.assert_equal([false, true], [doc_names.include?("plugin.explorer.toggle"), doc_names.include?("search.forward")], "the Plugins section is not read as core actions and the Implemented one is")

    t.finish
  end
end

UseCasesActionsTest.main if __FILE__ == $0
