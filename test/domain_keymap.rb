require_relative "../carat/domain/keymap"
require_relative "../carat/domain/default_config"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainKeymapTest
  D = Carat::Domain

  #: (untyped) -> Array[Integer] # a table value is mixed
  def self.codes(text)
    Carat::Domain::KeyNotation.parse(text, " ").codes
  end

  # A plugin's defaults go in first and the configuration last, so the
  # configuration replaces or removes them and leaves the rest alone.
  PLUGIN = ["keymap.normal <leader>hh plugin.hello.greet", "keymap.normal <leader>hx plugin.hello.extra"]

  # The configuration of text read as a trusted file named .caratrc, so
  # key sequences bind, with a Space leader after it.
  #: (String) -> Carat::Domain::Config
  def self.project(text)
    config = D::Config.new
    config.read(".caratrc", text + "keymap.leader <Space>\n", true)
    config
  end

  # Every action name the default lines bind, so the defaults check clean
  # against them.
  #: (Carat::Domain::Config) -> Hash[String, bool]
  def self.bound_actions(config)
    known = D::Keymap.no_actions
    i = 0
    while i < config.count
      line = config.line_at(i)
      known[line.words[1].to_s] = true if line.scope == "keymap" && line.words.length == 2
      i += 1
    end
    known
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_keymap")

    config = D::Config.new
    config.read("config/default.caratrc", D::DEFAULT_CARATRC, true)
    keymap = D::Keymap.new
    keymap.add_checked(config, bound_actions(config))
    t.assert_equal([], config.report, "default configuration has no keymap problems")
    t.assert_equal("<Space>", config.leader, "the default leader is Space")

    # Lookups against the default configuration: rows are
    # [label, [mode, notation], [kind, value]].
    t.cases([
      ["j in normal", [:normal, "j"], [:match, "cursor.down"]],
      ["arrow in normal", [:normal, "<Down>"], [:match, "cursor.down"]],
      ["escape in insert", [:insert, "<Esc>"], [:match, "mode.normal"]],
      ["colon in normal", [:normal, ":"], [:match, "mode.cmdline"]],
      ["g is a prefix", [:normal, "g"], [:prefix, nil]],
      ["gg completes", [:normal, "gg"], [:match, "cursor.buffer_start"]],
      ["leader is a prefix", [:normal, "<leader>"], [:prefix, nil]],
      ["leader w is the window group's prefix", [:normal, "<leader>w"], [:prefix, nil]],
      ["leader w s splits", [:normal, "<leader>ws"], [:match, "window.split"]],
      ["leader q is the quit group's prefix", [:normal, "<leader>q"], [:prefix, nil]],
      ["leader q q quits all", [:normal, "<leader>qq"], [:match, "quit.all"]],
      ["leader f s saves", [:normal, "<leader>fs"], [:match, "file.save"]],
      ["leader b n goes to the next buffer", [:normal, "<leader>bn"], [:match, "buffer.next"]],
      ["control s saves in normal mode", [:normal, "<C-s>"], [:match, "file.save"]],
      ["control s saves in insert mode", [:insert, "<C-s>"], [:match, "file.save"]],
      ["unbound key", [:normal, "Q"], [:none, nil]],
      ["unbound after prefix", [:normal, "gz"], [:none, nil]],
      ["mode with no bindings", [:replace, "j"], [:none, nil]],
      ["control r", [:normal, "<C-r>"], [:match, "history.redo"]],
      ["backspace in cmdline", [:cmdline, "<BS>"], [:match, "cmdline.backspace"]],
      ["d is an operator, not a prefix", [:normal, "d"], [:match, "operator.delete"]],
      ["dd is not a sequence", [:normal, "dd"], [:none, nil]],
      ["quote selects a register", [:normal, "\""], [:match, "register.select"]],
      ["w in operator-pending mode", [:operator_pending, "w"], [:match, "motion.word_forward"]],
      ["i is a prefix in operator-pending mode", [:operator_pending, "i"], [:prefix, nil]],
      ["iw in operator-pending mode", [:operator_pending, "iw"], [:match, "textobject.inner_word"]],
      ["a( in operator-pending mode", [:operator_pending, "a("], [:match, "textobject.a_paren"]],
      ["d in operator-pending mode doubles", [:operator_pending, "d"], [:match, "operator.delete"]],
      ["escape in operator-pending mode", [:operator_pending, "<Esc>"], [:match, "mode.normal"]],
      ["iw is not bound in normal mode", [:normal, "iw"], [:none, nil]],
      ["control w is a prefix", [:normal, "<C-w>"], [:prefix, nil]],
      ["control w s splits", [:normal, "<C-w>s"], [:match, "window.split"]],
      ["control w v splits vertically", [:normal, "<C-w>v"], [:match, "window.vsplit"]],
      ["control w equals equalizes", [:normal, "<C-w>="], [:match, "window.equalize"]],
      ["control w q quits the window", [:normal, "<C-w>q"], [:match, "window.quit"]],
      ["control w control s splits", [:normal, "<C-w><C-s>"], [:match, "window.split"]],
      ["control w control v splits vertically", [:normal, "<C-w><C-v>"], [:match, "window.vsplit"]],
      ["control w control h goes left", [:normal, "<C-w><C-h>"], [:match, "window.left"]],
      ["control w control j goes down", [:normal, "<C-w><C-j>"], [:match, "window.down"]],
      ["control w control k goes up", [:normal, "<C-w><C-k>"], [:match, "window.up"]],
      ["control w control l goes right", [:normal, "<C-w><C-l>"], [:match, "window.right"]],
      ["control w control w goes to the next window", [:normal, "<C-w><C-w>"], [:match, "window.next"]],
      ["control w control p goes to the previous window", [:normal, "<C-w><C-p>"], [:match, "window.last_accessed"]],
      ["control w control o keeps only the window", [:normal, "<C-w><C-o>"], [:match, "window.only"]],
      ["control w control q quits the window", [:normal, "<C-w><C-q>"], [:match, "window.quit"]],
      ["control w control c is not bound", [:normal, "<C-w><C-c>"], [:none, nil]],
      ["gt goes to the next tab of the row", [:normal, "gt"], [:match, "tabline.next"]],
      ["gT goes to the previous tab of the row", [:normal, "gT"], [:match, "tabline.previous"]],
      ["control page down goes to the next tab page", [:normal, "<C-PageDown>"], [:match, "tab.next"]],
      ["control page up goes to the previous tab page", [:normal, "<C-PageUp>"], [:match, "tab.previous"]],
      ["g tab goes to the last accessed tab page", [:normal, "g<Tab>"], [:match, "tab.last_accessed"]],
      ["close bracket b goes to the next buffer", [:normal, "]b"], [:match, "buffer.next"]],
      ["open bracket b goes to the previous buffer", [:normal, "[b"], [:match, "buffer.previous"]],
      ["open bracket capital b goes to the first buffer", [:normal, "[B"], [:match, "buffer.first"]],
      ["close bracket capital b goes to the last buffer", [:normal, "]B"], [:match, "buffer.last"]]
    ]) do |input|
      match = keymap.lookup(input[0], codes(input[1]))
      [match.kind, match.value]
    end

    # A custom map with an ambiguous prefix.
    custom_config = project("keymap.normal a one.a\nkeymap.normal ab one.ab\nkeymap.normal <Nope> x\nkeymap.normal j cursor.down\nkeymap.normal k\nkeymap.normal \"\" empty\nkeymap.bogus x y\nkeymap.normal l \"\"\n")
    custom = D::Keymap.new
    known = D::Keymap.no_actions
    known["one.a"] = true
    known["one.ab"] = true
    known["cursor.down"] = true
    custom.add_checked(custom_config, known)
    t.table([
      ["a matches and is a prefix", "a", [:match_prefix, "one.a"]],
      ["ab matches", "ab", [:match, "one.ab"]],
      ["j still bound after a bad key", "j", [:match, "cursor.down"]],
      ["k without an action is unbound", "k", [:none, nil]],
      ["l with an empty action is unbound", "l", [:none, nil]]
    ]) do |text|
      match = custom.lookup(:normal, codes(text.to_s))
      [match.kind, match.value]
    end
    t.assert_equal([
      ".caratrc:3: unknown key <Nope>",
      ".caratrc:5: keymap.normal takes keys and an action",
      ".caratrc:6: empty key",
      ".caratrc:7: unknown mode bogus",
      ".caratrc:8: empty action"
    ], custom_config.report, "malformed bindings are reported with the file and line")

    # Unbinding with none, and a later line winning.
    unbound = D::Keymap.new
    unbound.add_checked(project("keymap.normal j cursor.down\nkeymap.normal k cursor.up\nkeymap.normal j none\nkeymap.normal k cursor.down\n"), known)
    t.assert_equal([:none, "cursor.down"], [unbound.lookup(:normal, codes("j")).kind, unbound.lookup(:normal, codes("k")).value], "none unbinds a key and a later line wins")
    pruned = D::Keymap.new
    pruned.add_checked(project("keymap.normal x cursor.down\nkeymap.normal xy cursor.up\nkeymap.normal xy none\nkeymap.normal qz none\n"), known)
    t.assert_equal([:match, :none, :none], [pruned.lookup(:normal, codes("x")).kind, pruned.lookup(:normal, codes("xy")).kind, pruned.lookup(:normal, codes("q")).kind], "A two-key none unbinding leaves no prefix: x matches at once and q, never bound, stays unbound")
    longer = D::Keymap.new
    longer.add_checked(project("keymap.normal xyz cursor.down\nkeymap.normal xy none\n"), known)
    t.assert_equal([:prefix, :match], [longer.lookup(:normal, codes("xy")).kind, longer.lookup(:normal, codes("xyz")).kind], "A none unbinding keeps the longer bindings")

    t.table([
      ["plugin binding stays when the configuration is silent", "", [[:match, "plugin.hello.greet"], [:match, "plugin.hello.extra"]]],
      ["configuration replaces the plugin binding", "keymap.normal <leader>hh cursor.down\n", [[:match, "cursor.down"], [:match, "plugin.hello.extra"]]],
      ["configuration removes the plugin binding", "keymap.normal <leader>hh none\n", [[:none, nil], [:match, "plugin.hello.extra"]]],
      ["configuration adds a longer binding", "keymap.normal <leader>hhh cursor.up\n", [[:match_prefix, "plugin.hello.greet"], [:match, "plugin.hello.extra"]]]
    ]) do |user|
      merged = D::Keymap.new
      merged.add_lines(PLUGIN, " ", "hello")
      user_known = D::Keymap.no_actions
      user_known["cursor.down"] = true
      user_known["cursor.up"] = true
      merged.add_checked(project(user.to_s), user_known)
      a = merged.lookup(:normal, codes("<leader>hh"))
      b = merged.lookup(:normal, codes("<leader>hx"))
      [[a.kind, a.value], [b.kind, b.value]]
    end
    merged = D::Keymap.new
    merged.add_lines(["keymap.nope a b", "5", "option.x 1", "keymap.normal \"bad x.y", "# a comment", "keymap.leader x"], " ", "probe")
    merged.add_lines(nil, " ", "probe")
    t.assert_equal(["keymap.nope a b: unknown mode nope", "5: invalid key", "option.x 1: not a keymap line", "keymap.normal \"bad x.y: unterminated quote", "keymap.leader x: a plugin cannot set keymap.leader"], merged.errors, "add_lines records errors by line and ignores a non-list")
    scratch = D::Keymap.from_lines(["keymap.normal <CR> plugin.probe.open", "keymap.normal q plugin.probe.close"], " ")
    t.assert_equal([[], "plugin.probe.open", "plugin.probe.close"], [scratch.errors, scratch.lookup(:normal, codes("<CR>")).value, scratch.lookup(:normal, codes("q")).value], "from_lines builds a scratch keymap")

    # Owners: a plugin's bindings can be removed with it, another plugin
    # cannot take its keys, and the configuration replaces either.
    owned = D::Keymap.new
    owned.add_lines(["keymap.normal <leader>pp plugin.probe.go", "keymap.normal <leader>pq plugin.probe.quit"], " ", "probe")
    owned.add_lines(["keymap.normal <leader>pp plugin.other.go", "keymap.normal <leader>oo plugin.other.go"], " ", "other")
    t.assert_equal([["normal.<leader>pp is already bound by plugin probe"], "plugin.probe.go"], [owned.conflicts, owned.lookup(:normal, codes("<leader>pp")).value], "a second plugin's binding of held keys is refused and recorded")
    owned.remove_owner("probe")
    t.assert_equal([:none, :none, :match], [owned.lookup(:normal, codes("<leader>pp")).kind, owned.lookup(:normal, codes("<leader>p")).kind, owned.lookup(:normal, codes("<leader>oo")).kind], "removing an owner drops its bindings and the prefixes left empty, and keeps the others")
    owned.add_lines(["keymap.normal <leader>oo cursor.down"], " ", "")
    owned.remove_owner("other")
    t.assert_equal([:match, "cursor.down"], [owned.lookup(:normal, codes("<leader>oo")).kind, owned.lookup(:normal, codes("<leader>oo")).value], "the configuration replaces a plugin binding and keeps it when the plugin goes")
    # Checked loading: an action name outside the known set is refused and
    # reported with the file and line; key sequences and known actions go
    # in, and every other problem is reported the same way.
    checked = D::Keymap.new
    checked_known = D::Keymap.no_actions
    checked_known["cursor.down"] = true
    checked_config = project("keymap.normal j cursor.down\nkeymap.normal zq foo.bar\nkeymap.normal zz :w<CR>\nkeymap.normal <Nope> cursor.down\nkeymap.nope x cursor.down\n")
    checked.add_checked(checked_config, checked_known)
    t.assert_equal([
      ".caratrc:2: unknown action foo.bar",
      ".caratrc:4: unknown key <Nope>",
      ".caratrc:5: unknown mode nope"
    ], checked_config.report, "checked loading reports unknown actions and malformed keys with the file and line")
    t.assert_equal([:match, :none, :match], [checked.lookup(:normal, codes("j")).kind, checked.lookup(:normal, codes("zq")).kind, checked.lookup(:normal, codes("zz")).kind], "the refused binding is not added and the others are")

    # Scenario "A two-key completion line is reported".
    # The completion layer answers a single key (HandleKey looks the key up
    # alone), so a keymap.completion line of several keys is reported with
    # its file and line and left out; a single key goes in.
    popup = D::Keymap.new
    popup_known = D::Keymap.no_actions
    popup_known["completion.next"] = true
    popup_config = project("keymap.completion <C-j> completion.next\nkeymap.completion ab completion.next\nkeymap.completion <C-j><C-k> completion.next\n")
    popup.add_checked(popup_config, popup_known)
    t.assert_equal([".caratrc:2: a completion binding takes one key", ".caratrc:3: a completion binding takes one key"], popup_config.report, "checked loading reports a keymap.completion line of several keys with the file and line")
    t.assert_equal([:match, :none, :none], [popup.lookup(:completion, codes("<C-j>")).kind, popup.lookup(:completion, codes("a")).kind, popup.lookup(:completion, codes("<C-j>")[0, 1] + codes("<C-k>")).kind], "the single key is bound, the several-key lines are not, and no key is left a prefix")

    # keymap.pick lines bind in normal mode of a pick list's buffer only:
    # the defaults give Enter to definition.choose there and leave the
    # editor's Enter alone; a later line wins, none unbinds, and a bad
    # line is reported by checked loading and left out of both.
    pick = D::Keymap.new
    pick.add_scoped(config, D::Keymap::PICK, bound_actions(config))
    t.assert_equal([[:match, "definition.choose"], false], [[pick.lookup(:normal, codes("<CR>")).kind, pick.lookup(:normal, codes("<CR>")).value], keymap.lookup(:normal, codes("<CR>")).value == "definition.choose"], "keymap.pick binds Enter in the pick list's keymap and not in the editor's")
    pick_config = project("keymap.pick <CR> none\nkeymap.pick o definition.choose\nkeymap.pick <leader>x definition.choose\nkeymap.pick zq foo.bar\nkeymap.pick <Nope> definition.choose\n")
    pick_known = D::Keymap.no_actions
    pick_known["definition.choose"] = true
    pick_checked = D::Keymap.new
    pick_checked.add_checked(pick_config, pick_known)
    rebound = D::Keymap.new
    rebound.add_scoped(pick_config, D::Keymap::PICK, pick_known)
    t.assert_equal([".caratrc:4: unknown action foo.bar", ".caratrc:5: unknown key <Nope>"], pick_config.report, "checked loading reports a bad keymap.pick line with the file and line")
    t.assert_equal([:none, :match, :match, :none], [rebound.lookup(:normal, codes("<CR>")).kind, rebound.lookup(:normal, codes("o")).kind, rebound.lookup(:normal, codes(" x")).kind, pick_checked.lookup(:normal, codes("o")).kind], "keymap.pick rebinds and unbinds with the leader, and never binds in an editor mode")

    # keymap.logs lines bind in normal mode of a container's log buffer only:
    # the defaults give q to buffer.delete there and leave the editor's q
    # alone; a later line wins, and a bad line is reported.
    logs = D::Keymap.new
    logs.add_scoped(config, D::Keymap::LOGS, bound_actions(config))
    t.assert_equal([[:match, "buffer.delete"], false], [[logs.lookup(:normal, codes("q")).kind, logs.lookup(:normal, codes("q")).value], keymap.lookup(:normal, codes("q")).value == "buffer.delete"], "keymap.logs binds q in the log buffer's keymap and not in the editor's")
    logs_config = project("keymap.logs q window.close\nkeymap.logs zq foo.bar\n")
    logs_known = D::Keymap.no_actions
    logs_known["window.close"] = true
    logs_checked = D::Keymap.new
    logs_checked.add_checked(logs_config, logs_known)
    logs_bound = D::Keymap.new
    logs_bound.add_scoped(logs_config, D::Keymap::LOGS, logs_known)
    t.assert_equal([[".caratrc:2: unknown action foo.bar"], "window.close", :none], [logs_config.report, logs_bound.lookup(:normal, codes("q")).value, logs_checked.lookup(:normal, codes("q")).kind], "keymap.logs rebinds, reports a bad line, and never binds in an editor mode")

    # The leader: the last good keymap.leader line, Vim's backslash
    # without one; a bad one is reported and skipped.
    leaders = D::Config.new
    leaders.read(".caratrc", "keymap.leader ,\nkeymap.leader a b\nkeymap.leader <Nope>\nkeymap.leader \"\"\n", true)
    D::Keymap.new.add_checked(leaders, known)
    t.assert_equal([",", ".caratrc:2: keymap.leader takes one key", ".caratrc:3: unknown key <Nope>", ".caratrc:4: keymap.leader takes one key"], [leaders.leader] + leaders.report, "the leader is the last good leader line")
    t.assert_equal("\\", D::Config.new.leader, "the leader is a backslash when no line sets it")
    t.assert_equal([",", "none", "group", "leader", "\\"], [leaders.leader, D::Config::NONE, D::Config::GROUP, D::Config::LEADER, D::Config::DEFAULT_LEADER], "the config reads the leader and names the keymap words once")

    t.assert_equal([true, false, false], [D::Keymap.action_name?("plugin.a.b"), D::Keymap.action_name?(":w<CR>"), D::Keymap.action_name?("plain")], "an action name has namespace segments, a key sequence does not")

    # Hostile bytes: the action check reads bytes and never raises, and a
    # binding with an illegal byte is a reported line in every way
    # bindings arrive. Rows are [label, value, action name].
    t.table([
      ["a lone byte after a segment", "plugin.\xFF", false],
      ["a lone byte inside a name", "a\xFF.b", false],
      ["an overlong form", "plugin.\xC0\xAF", false],
      ["UTF-8 is not an action name either", "plugin.d\u00EDa", false],
      ["a trailing dot", "plugin.", false],
      ["an empty value", "", false],
      ["one segment and the action", "cursor.down", true]
    ]) do |value|
      D::Keymap.action_name?(value.to_s)
    end
    hostile_known = D::Keymap.no_actions
    hostile_known["cursor.down"] = true
    hostile_config = D::Config.new
    hostile_config.read("~/.config/carat/caratrc", "keymap.normal x a\xFF.b\nkeymap.normal \xE9 cursor.down\nkeymap.normal j cursor.down\n", true)
    hostile = D::Keymap.new
    hostile.add_checked(hostile_config, hostile_known)
    t.assert_equal([["~/.config/carat/caratrc:1: illegal byte", "~/.config/carat/caratrc:2: illegal byte"], :none, :match], [hostile_config.report, hostile.lookup(:normal, codes("x")).kind, hostile.lookup(:normal, codes("j")).kind], "a trusted binding with an illegal byte is reported and skipped")
    hostile_lines = D::Keymap.from_lines(["keymap.normal q plugin.p.\xFF", "keymap.normal w plugin.p.ok"], " ")
    t.assert_equal([["keymap.normal q plugin.p.\xFF: illegal byte"], :none, "plugin.p.ok"], [hostile_lines.errors, hostile_lines.lookup(:normal, codes("q")).kind, hostile_lines.lookup(:normal, codes("w")).value], "a plugin's binding with an illegal byte is an error of its line")

    # Long bindings: at most 64 keys, so the trie, which removing a
    # plugin's bindings walks recursively, stays shallow.
    long_config = project("keymap.normal #{"j" * 65} cursor.down\nkeymap.normal #{"j" * 64} cursor.down\n")
    long = D::Keymap.new
    long.add_checked(long_config, known)
    t.assert_equal([[".caratrc:1: more than 64 keys"], :none, :match], [long_config.report, long.lookup(:normal, codes("j" * 65)).kind, long.lookup(:normal, codes("j" * 64)).kind], "a binding of 65 keys is reported and skipped, one of 64 is bound")
    too_long = "keymap.normal #{"x" * 65} plugin.probe.go"
    long_owned = D::Keymap.new
    long_owned.add_lines([too_long, "keymap.normal #{"y" * 64} plugin.probe.go"], " ", "probe")
    t.assert_equal([["#{too_long}: more than 64 keys"], :none, :match], [long_owned.errors, long_owned.lookup(:normal, codes("x")).kind, long_owned.lookup(:normal, codes("y" * 64)).kind], "a plugin's binding of 65 keys is an error of its line and nothing of it is bound")
    long_owned.remove_owner("probe")
    t.assert_equal([:none, :none], [long_owned.lookup(:normal, codes("y" * 64)).kind, long_owned.lookup(:normal, codes("y")).kind], "removing the plugin drops its 64-key binding and every prefix of it")

    # keymap.group names a normal-mode prefix; the node of keys lists its
    # children in the order bound.
    grouped = D::Keymap.new
    grouped_config = project("keymap.normal <leader>ws window.split\nkeymap.normal <leader>wv window.vsplit\nkeymap.group <leader>w windows\nkeymap.group <leader>w panes\nkeymap.group <leader>w\n")
    grouped.add_checked(grouped_config, bound_actions(grouped_config))
    node = grouped.node_at(:normal, codes(" w"))
    t.assert_equal(["panes", ["115", "118"], 2], [grouped.group_of(:normal, codes(" w")), node.child_keys, node.binding_count], "a later group line wins and the node lists its children in order")
    t.assert_equal([".caratrc:5: keymap.group takes keys and a name"], grouped_config.report, "a group line without a name is reported")
    t.assert_equal([true, "", ""], [grouped.node_at(:normal, codes("zq")).leaf?, grouped.group_of(:visual, codes(" w")), grouped.group_of(:normal, codes(" "))], "keys that lead nowhere answer an empty node and a group names only its normal prefix")

    # A group line under a bound key leaves the trie alone: j still
    # matches at once instead of waiting for a second key.
    under = D::Keymap.new
    under_config = project("keymap.normal j cursor.down\nkeymap.group jk x\nkeymap.group qq none\n")
    under.add_checked(under_config, bound_actions(under_config))
    t.assert_equal([:match, true, :none, "x"], [under.lookup(:normal, codes("j")).kind, under.node_at(:normal, codes("j")).leaf?, under.lookup(:normal, codes("q")).kind, under.group_of(:normal, codes("jk"))], "a group line creates no trie node, so j still matches and q stays unbound")
    untrusted = D::Config.new
    untrusted.read(".caratrc", "keymap.group <leader>w panes\n", false)
    t.assert_equal([], untrusted.report, "a project file's group line is read")

    t.finish
  end
end

DomainKeymapTest.main if __FILE__ == $0
