require_relative "../carat/plugins/containers/plugin"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Every command, key, and option of the containers plugin is documented,
# and the documentation is the code's: the manifest and the panel's own
# keymap give the rows, so a new action, command, key, or option with no
# row in docs/actions.md fails here. The three container requests have their
# rows in docs/plugins.md and their requirement in the plugin-host spec.
module PluginsContainersTableTest
  PLUGIN = Carat::Plugins::Containers::Plugin
  REQUESTS_REQUIREMENT = "### Requirement: Container requests take an id and answer through a task result"
  PANEL_REQUIREMENT = "### Requirement: A panel lists the containers and controls them"
  LOGS_REQUIREMENT = "### Requirement: A plugin follows a container's logs by an id"
  LOGS_PANEL_REQUIREMENT = "### Requirement: A container's logs fill a read-only buffer"

  # The text of the file, "" when it does not exist.
  #: (String) -> String
  def self.read(path)
    File.exist?(path) ? File.read(path) : ""
  end

  # The line of the actions table that starts with the action's row, "" when
  # there is none.
  #: (String, String) -> String
  def self.row(text, action)
    text.each_line do |line|
      return line if line.start_with?("| `#{action}` |")
    end
    ""
  end

  # The line that documents the option, one that names it in backticks and
  # states its default, "" when there is none.
  #: (String, String, String) -> String
  def self.option_line(text, name, default)
    text.each_line do |line|
      return line if line.include?("`#{name}`") && line.include?("default #{default}")
    end
    ""
  end

  # Whether a keymap line binds the key to the action.
  #: (Array[String], String, String) -> bool
  def self.binds?(lines, action, key)
    lines.each do |line|
      words = line.split(" ")
      return true if words.length == 3 && words[2] == action && words[1] == key
    end
    false
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_containers_table")
    actions = read("docs/actions.md")
    manifest = PLUGIN.new.manifest
    keys = Array.new(0, "")
    manifest.bindings.each { |line| keys << line.to_s }
    PLUGIN.new.panel_keymap.each { |line| keys << line.to_s }

    # Every action of the manifest has a row of its own in docs/actions.md.
    t.table([
      ["plugin.containers.panel has a row", "plugin.containers.panel", true],
      ["plugin.containers.refresh has a row", "plugin.containers.refresh", true],
      ["plugin.containers.start has a row", "plugin.containers.start", true],
      ["plugin.containers.stop has a row", "plugin.containers.stop", true],
      ["plugin.containers.restart has a row", "plugin.containers.restart", true],
      ["plugin.containers.logs has a row", "plugin.containers.logs", true],
      ["plugin.containers.close has a row", "plugin.containers.close", true]
    ]) { |name| manifest.actions.key?(name.to_s) && !row(actions, name.to_s).empty? }
    t.assert_equal(7, manifest.actions.length, "the rows above name every action of the manifest")

    # Every key, the manifest's binding and the panel's own keymap, is in the
    # row of its action.
    t.cases([
      ["<leader>cc opens the panel", ["plugin.containers.panel", "<leader>cc"], true],
      ["s starts", ["plugin.containers.start", "s"], true],
      ["x stops", ["plugin.containers.stop", "x"], true],
      ["r restarts", ["plugin.containers.restart", "r"], true],
      ["L opens the logs", ["plugin.containers.logs", "L"], true],
      ["enter opens the logs", ["plugin.containers.logs", "<CR>"], true],
      ["R refreshes", ["plugin.containers.refresh", "R"], true],
      ["q closes", ["plugin.containers.close", "q"], true]
    ]) { |pair| binds?(keys, pair[0].to_s, pair[1].to_s) && row(actions, pair[0].to_s).include?("`#{pair[1]}`") }
    t.assert_equal([true, true], [binds?(keys, "hints.window", "?"), row(actions, "hints.window").include?("`?` in the containers panel")], "? shows the panel's keys, in the manifest and in the row of hints.window")
    t.cases([
      ["<C-d> pages down", ["scroll.half_page_down", "<C-d>"], true],
      ["<C-u> pages up", ["scroll.half_page_up", "<C-u>"], true]
    ]) { |pair| binds?(keys, pair[0].to_s, pair[1].to_s) && actions.include?("`<C-d>` and `<C-u>` page half the panel's rows") }
    t.assert_equal(11, keys.length, "the rows above name every key of the manifest and of the panel")

    # The command is in the manifest and in the row of its action.
    t.cases([
      [":Containers opens the panel", ["Containers", "plugin.containers.panel"], true]
    ]) { |pair| manifest.commands.key?(pair[0].to_s) && row(actions, pair[1].to_s).include?("`:#{pair[0]}`") }
    t.assert_equal(1, manifest.commands.length, "the row above names every command of the manifest")

    # Every option is documented with its default.
    t.cases([
      ["plugin.containers.side", ["plugin.containers.side", "bottom"], true],
      ["plugin.containers.size", ["plugin.containers.size", "0"], true],
      ["plugin.containers.logs", ["plugin.containers.logs", "tab"], true]
    ]) { |pair| manifest.options.include?("#{pair[0]} #{pair[1]}") && !option_line(actions, pair[0].to_s, pair[1].to_s).empty? }
    t.assert_equal(3, manifest.options.length, "the rows above name every option of the manifest")

    # The container requests: their rows in docs/plugins.md, their
    # requirements in the specs, in the change or, once archived, the specs.
    plugins = read("docs/plugins.md")
    t.assert_equal(true, plugins.include?("| `list_containers()` |"), "docs/plugins.md has the row of the list request")
    t.assert_equal(true, plugins.include?("| `control_container(verb, id)` |"), "docs/plugins.md has the row of the control request")
    t.assert_equal(true, plugins.include?("| `follow_container_logs(id, place)` |"), "docs/plugins.md has the row of the logs request")
    host_spec = read("openspec/specs/plugin-host/spec.md") + read("openspec/changes/containers/specs/plugin-host/spec.md")
    panel_spec = read("openspec/specs/containers/spec.md") + read("openspec/changes/containers/specs/containers/spec.md")
    t.assert_equal(true, host_spec.include?(REQUESTS_REQUIREMENT), "the plugin-host spec has the requirement of the container requests")
    t.assert_equal(true, panel_spec.include?(PANEL_REQUIREMENT), "the containers spec has the requirement of the panel")
    t.assert_equal(true, host_spec.include?(LOGS_REQUIREMENT), "the plugin-host spec has the requirement of the logs request")
    t.assert_equal(true, panel_spec.include?(LOGS_PANEL_REQUIREMENT), "the containers spec has the requirement of the logs buffer")

    t.finish
  end
end

PluginsContainersTableTest.main if __FILE__ == $0
