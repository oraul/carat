require_relative "../carat/plugins/git/plugin"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Every command, key, and option of the git panel is documented, and the
# documentation is the code's: the manifest and the panel's own keymap
# give the rows, so a new action, command, key, or option with no row in
# docs/actions.md fails here. The commit request has its row in
# docs/plugins.md and its requirement in the plugin-host spec, as the push
# and pull request does.
module PluginsGitDocsTest
  PLUGIN = Carat::Plugins::Git::Plugin
  COMMIT_REQUIREMENT = "### Requirement: The commit is a host request run as a job"
  TRANSPORT_REQUIREMENT = "### Requirement: Push and pull are a host request of one word run as a job"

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

  # The key of a keymap line, "keymap.normal KEY ACTION" -> KEY, for the
  # action; "" when no line binds it.
  #: (Array[String], String) -> String
  def self.key_of(lines, action)
    lines.each do |line|
      words = line.split(" ")
      return words[1].to_s if words.length == 3 && words[2] == action
    end
    ""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_git_docs")
    actions = read("docs/actions.md")
    manifest = PLUGIN.new.manifest
    keys = Array.new(0, "")
    manifest.bindings.each { |line| keys << line.to_s }
    PLUGIN.new.panel_keymap.each { |line| keys << line.to_s }
    Carat::Plugins::Git::FileView::KEYMAP.each { |line| keys << line.to_s }

    # Every action of the manifest has a row of its own in docs/actions.md.
    t.table([
      ["plugin.git.panel has a row", "plugin.git.panel", true],
      ["plugin.git.refresh has a row", "plugin.git.refresh", true],
      ["plugin.git.open has a row", "plugin.git.open", true],
      ["plugin.git.stage has a row", "plugin.git.stage", true],
      ["plugin.git.unstage has a row", "plugin.git.unstage", true],
      ["plugin.git.commit has a row", "plugin.git.commit", true],
      ["plugin.git.push has a row", "plugin.git.push", true],
      ["plugin.git.pull has a row", "plugin.git.pull", true],
      ["plugin.git.cancel has a row", "plugin.git.cancel", true],
      ["plugin.git.diff has a row", "plugin.git.diff", true],
      ["plugin.git.blame has a row", "plugin.git.blame", true],
      ["plugin.git.diff_close has a row", "plugin.git.diff_close", true],
      ["plugin.git.close has a row", "plugin.git.close", true]
    ]) { |name| manifest.actions.key?(name.to_s) && !row(actions, name.to_s).empty? }
    t.assert_equal(13, manifest.actions.length, "the rows above name every action of the manifest")

    # Every key of the panel, the manifest's binding and the panel's own
    # keymap, is in the row of its action.
    t.cases([
      ["<leader>gs opens the panel", ["plugin.git.panel", "<leader>gs"], true],
      ["<leader>gp pushes", ["plugin.git.push", "<leader>gp"], true],
      ["<leader>gl pulls", ["plugin.git.pull", "<leader>gl"], true],
      ["<leader>gx cancels", ["plugin.git.cancel", "<leader>gx"], true],
      ["<leader>gd opens the diff", ["plugin.git.diff", "<leader>gd"], true],
      ["<leader>gb shows the blame", ["plugin.git.blame", "<leader>gb"], true],
      ["q closes the diff", ["plugin.git.diff_close", "q"], true],
      ["Enter opens the file", ["plugin.git.open", "<CR>"], true],
      ["s stages", ["plugin.git.stage", "s"], true],
      ["u unstages", ["plugin.git.unstage", "u"], true],
      ["c commits", ["plugin.git.commit", "c"], true],
      ["R refreshes", ["plugin.git.refresh", "R"], true],
      ["q closes", ["plugin.git.close", "q"], true]
    ]) { |pair| key_of(keys, pair[0].to_s) == pair[1].to_s && row(actions, pair[0].to_s).include?("`#{pair[1]}`") }
    t.assert_equal(13, keys.length, "the rows above name every key of the manifest and of the panel")

    # Each command is in the manifest and in the row of its action.
    t.cases([
      [":Git opens the panel", ["Git", "plugin.git.panel"], true],
      [":GitPush pushes", ["GitPush", "plugin.git.push"], true],
      [":GitPull pulls", ["GitPull", "plugin.git.pull"], true],
      [":GitCancel cancels", ["GitCancel", "plugin.git.cancel"], true],
      [":GitDiff opens the diff", ["GitDiff", "plugin.git.diff"], true],
      [":GitBlame shows the blame", ["GitBlame", "plugin.git.blame"], true]
    ]) { |pair| manifest.commands.key?(pair[0].to_s) && row(actions, pair[1].to_s).include?("`:#{pair[0]}`") }
    t.assert_equal(6, manifest.commands.length, "the rows above name every command of the manifest")

    # Every option is documented with its default.
    t.cases([
      ["plugin.git.width", ["plugin.git.width", "0"], true],
      ["plugin.git.side", ["plugin.git.side", "right"], true],
      ["plugin.git.diff_width", ["plugin.git.diff_width", "60"], true]
    ]) { |pair| manifest.options.include?("#{pair[0]} #{pair[1]}") && !option_line(actions, pair[0].to_s, pair[1].to_s).empty? }
    t.assert_equal(3, manifest.options.length, "the rows above name every option of the manifest")

    # The commit request: its row in docs/plugins.md, its requirement in
    # the plugin-host spec, in the change or, once archived, in the specs.
    plugins = read("docs/plugins.md")
    t.assert_equal(true, plugins.include?("| `commit(message)` |"), "docs/plugins.md has the row of the commit request")
    t.assert_equal(true, plugins.include?("| `transport(word)` |"), "docs/plugins.md has the row of the push and pull request")
    spec = read("openspec/specs/plugin-host/spec.md") + read("openspec/changes/git-tools/specs/plugin-host/spec.md")
    t.assert_equal(true, spec.include?(COMMIT_REQUIREMENT), "the plugin-host spec has the requirement of the commit request")
    t.assert_equal(true, spec.include?(TRANSPORT_REQUIREMENT), "the plugin-host spec has the requirement of the push and pull request")

    t.finish
  end
end

PluginsGitDocsTest.main if __FILE__ == $0
