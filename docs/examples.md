# Golden examples

One small file per common kind, already in the tree, that follows every rule the checks enforce: copy its shape instead of searching for one. Each is compiled, linted, and tested on every run, so it stays current; `make docs-lint` fails when one moves without this page. A generator writes the kind and wires it in, so the tree compiles and passes lint and the tests at once; the Wiring list says what it does and what is left. The Spinel rules behind the shapes are in `docs/spinel-notes.md`; the layer rules in `docs/architecture.md`, Layers, and `docs/architecture.md`, Use cases.

| Kind | Golden files | Generator |
| --- | --- | --- |
| Use case | `carat/use_cases/join_lines.rb`, `carat/use_cases/windows/split_window.rb` | `make new-use-case NAME= [DIR=] GROUP=` |
| Action handler | `carat/use_cases/actions/tab_handler.rb` | `make new-action NAME= ACTION= [GROUP=]` |
| Ex handler | `carat/use_cases/ex/syntax_command_handler.rb` | `make new-ex-command NAME= SPEC= [GROUP=]` |
| Domain record | `carat/domain/position.rb` (`Data`), `carat/domain/cursor.rb` (`Struct`) | none |
| Port, driver, double | `carat/ports/clock_port.rb`, `carat/drivers/monotonic_clock.rb`, `carat/doubles/manual_clock.rb` | none |
| Plugin | `carat/plugins/hello/plugin.rb` | `make new-plugin NAME= [GROUP=]` |
| Table-driven test | `test/domain_ex_grammar.rb` (domain), `test/editor_insert.rb` (whole editor) | `make new-test NAME= GROUP=` |

`GROUP` is the name of a context group of `docs/codebase-map.md`, the text of its `###` heading, that the file belongs to; the generator writes the file's entry after the group's last one, and an action or ex command, whose group is optional, defaults to the group of its handlers (`Dispatch and key handling`, `Ex commands and files`), a plugin with no group to a group of its own in the Plugins layer. Every generator refuses an existing file, a name that is not snake_case, an action or ex command already documented, and a missing anchor line, before it writes anything.

## Use case

`JoinLines` has no collaborators: `call(state, command)` returns an `Outcome`. `SplitWindow` takes its collaborators as required keywords and its own arguments in `call`; a use case is in `READERLESS_DIRS` (`test/lint.rb`), so it keeps them in typed instance variables (`# @rbs @name: Type`) with no `attr_reader` or `attr_accessor`, public or private, and its construction in `EditorAssembly` is followed by one `@wiring.record` per shared keyword, which the shared-instance test reads with `held`. The concerns under `carat/use_cases/concerns/` keep their own rules. One public method, `call`; everything else private, constants in `private_constant`.

Wiring: the file with a signed `call` (generator); its `require_relative` in `carat.rb` (generator); its entry in the map group (generator); its construction in `EditorAssembly`, the only place that wires the core, and the handler that calls it (by hand); its test.

## Action handler

`TabHandler` passes `kind:` and `repeat:` to `ActionHandler`, keeps its use case as a required keyword, and registers its names in `self.register(table, ...)`. The kind tells the grammar how the action reads keys: `:action`, `:motion`, `:find`, `:operator`, `:text_object`, `:register`, or `:char`.

Wiring: the handler answering `Not implemented: name` (generator); its requires in `carat.rb` and `EditorAssembly` and its `register` call before the plugin namespace handler (generator); its row in `docs/actions.md`, which `test/use_cases_actions.rb` compares with the table (generator, effect by hand); its entry in the map group (generator); a `keymap.<mode> <keys> <action>` line in `config/default.caratrc` and `make gen-config` (by hand; a motion is bound in `normal`, `operator_pending`, `visual`, `visual_line`, and `visual_block`); the behavior and its test.

## Ex handler

`SyntaxCommandHandler` passes its Vim name spec (`sy[ntax]`) to `ExHandler`, answers an `Outcome` from `call(state, command)`, and registers itself in `self.register(table)`. The table tries handlers in registration order, which is the order of `docs/compatibility.md`.

Wiring: the handler with its spec (generator); its requires and its `register` call last before the plugin commands (generator; move it to Vim's precedence when another command shares its abbreviation); its `docs/compatibility.md` row before `unknown`, from which `test/use_cases_ex.rb` checks every spelling (generator, behavior and messages by hand); its entry in the map group (generator); the behavior and a table-driven test.

## Domain record

`Position` is a `Data` value with methods, so its pins apply; `Cursor` is a `Struct` with `keyword_init: true`, every member pinned, a keyword `initialize` that names every member in `super`, and methods that use the readers and writers. Both are built with keywords at every call site.

Wiring: its `require_relative` in `carat.rb` among the entities; its entry in the map group; its table test.

## Port, driver, and double

`ClockPort` raises `NotImplementedError` in each method; each of its methods carries its whole signature, with its return, and so does each override of it in the driver and the double. `MonotonicClock` is the driver, constructed only in `bin/carat.rb`; `ManualClock` is the double, whose name starts with `Fake`, `Memory`, `Manual`, or `Fixed`.

Wiring: the port in `carat.rb`; the driver required by `bin/carat.rb` and passed to `EditorAssembly`; the double required only by `carat/test_support.rb` and used by `EditorHarness`; entries in the map groups for all three.

## Plugin

`hello` is the smallest complete plugin: it requires only `carat/plugin_api.rb`, declares its actions, command, bindings, events, and options in its manifest, and reaches the editor only through its `Host`. `docs/plugins.md` is the guide; it is a fixture outside the registry, so the editor does not contain it.

Wiring: the plugin with a manifest of one action (generator); its `config/plugins.caratrc` line and the registry regenerated by `make gen-config` (generator and target); its `plugin.<name>.enabled` line in `config/default.caratrc` (generator); its row in the Plugins table of `docs/actions.md` (generator, effect by hand); its entry in the map group, or in a group of its own with a boundary to write (generator); its bindings and option defaults as configuration lines in the manifest, and its test (by hand).

## Table-driven test

`test/domain_ex_grammar.rb` is a module named after the file with the suffix `Test`, its rows `[label, input, expected]` through `t.table`, or `t.cases` when every input is an array literal, so the block indexes a typed array, its statements in `def self.main`, and the guard `DomainExGrammarTest.main if __FILE__ == $0`. `test/editor_insert.rb` drives the whole editor through `EditorHarness` over the doubles with keys in Vim notation. A table value is converted by a typed helper before it reaches the library; a helper returning several values returns an object with typed readers.

Wiring: the program and a snapshot equal to its output (generator); its `require_relative` and `when` lines in the shard of `test/runner/` with the fewest tests (generator); its entry in the map group (generator); the real rows, then `make test-one T=test/NAME.rb` and `make snapshots` with the diff reviewed (by hand). A Neovim command's rows also go into `docs/compatibility.md`.

## Configuration

Carat reads its settings from plain text files of one setting per line, `scope.name value`: the first word is a dotted key, and the rest of the line is the value, a word, a number, `true` or `false`, or a list of words separated by spaces. A word containing spaces goes in double quotes (`\"` and `\\` inside them stand for a quote and a backslash), `#` starts a comment, and blank lines are ignored.

```
# ~/.config/carat/caratrc
option.number true
option.tabstop 2
option.theme carat-dark
keymap.normal <leader>e plugin.explorer.toggle
keymap.normal <leader>w :w<CR>
keymap.normal Q none
plugin.explorer.enabled true
plugin.explorer.width 30
plugin.explorer.ignore .git build tmp
plugin.finder.ignore .git build tmp node_modules
```

- `option.<name>` sets an option by its Vim name (`number`, `relativenumber`, `tabstop`, `shiftwidth`, `expandtab`, `autoindent`, `scroll`, `scrolloff`, `timeoutlen`, `undolevels`, `cursorline`, and the others), plus Carat's `icons`, `theme`, `background`, `startscreen`, `reducedmotion`, `breadcrumbs` (`auto`, `always`, or `never`), `jumptab` (`replace` as shipped or `keep`), `showtabline` (Neovim's 0, 1, or 2: the tab row never shows, shows only with two or more tab pages or files, or, as shipped, always), `winborder` (the border of floats and the lines between split windows, Neovim's `none`, `single`, `double`, `rounded` as shipped, or `solid`, drawn with `+`, `-`, and `|` under `option.icons ascii`, the lines between split windows `─` and `│` where the style draws none; every float has a column of padding on each side and its title at the left of the top edge with a dim count, as a notification's severity is, a float placed from the screen's corner keeps one cell from its edges and bars, the palette is centered again after a resize, and a float's text is never wider than the screen less its margin, padding, and border, so no row is cut), `indentguides` and `indentguides.char` (the indent guides of file windows: `true` for every guide, `false` for none, `scope` as shipped for the cursor's block alone, a solid `│`, drawn with `┊` for the others, both `|` with `option.icons ascii`), Neovim's `hidden` (on as shipped: `:e` and the buffer commands leave a modified buffer hidden instead of refusing it with `E37`, `false` keeps the refusal) and `list` and `listchars` (the marks of tabs, trailing spaces, and no-break spaces in file windows, off as shipped, `tab:→ ,trail:·,nbsp:␣` drawn in the indent guides' quiet color, Neovim's `>`, `-`, and `+` with `option.icons ascii`), and the slot sizes `layout.left_width`, `layout.right_width`, and `layout.panel_height` (0, the default, keeps the size a view asks for); `tabstop` takes 1 to 9999 and `shiftwidth` 0 to 9999, as in Vim, `scroll` and `scrolloff` 0 to 9999 lines, and `timeoutlen` and `undolevels` 0 to 10000. `:set` changes all of these but `jumptab`, `gt`, `keyhints.delay`, `indentguides`, and the slot sizes while the editor runs, with Vim's forms and the same checks: `:set nonu`, `:set invlist`, `:set ts=4`, `:set sw+=2`, `:set lcs=tab:>-`, `:set winborder?`, `:set ts&` for the shipped value, a bare `:set` for the options you changed, and `:set all` for every one; `startscreen` is read only at startup.
- `keymap.<mode> <keys> <action>` binds keys in Vim notation in `normal`, `insert`, `visual`, `visual_line`, `visual_block`, `operator_pending`, or `cmdline` mode, or in the `completion` layer that answers first while the completion popup shows, to an action from `docs/actions.md` or to keys to replay, such as `:w<CR>`; the action `none` removes a binding. `keymap.pick <keys> <action>` binds in a pick list instead, as the definition pick list's `keymap.pick <CR> definition.choose` and its `keymap.pick q float.close`. `keymap.reading <keys> <action>` binds in a Markdown reading view instead, as `keymap.reading q docs.toggle_reading` and its heading keys `keymap.reading ]] docs.next_heading`. `keymap.logs <keys> <action>` binds in a container's log buffer instead, as `keymap.logs q buffer.delete` and its jumps `keymap.logs ]e logs.next_error`. `keymap.leader <Space>` sets what `<leader>` stands for.
- `container.command` names the program the containers panel runs, with its leading arguments (`container.command nerdctl --namespace k8s.io`); with none set, the first of `docker` and `podman` on an absolute `PATH` entry runs. Like a language command it is read from the defaults and the user file only, a project's line being reported and not kept.
- `plugin.<name>.enabled` turns a plugin on or off, and `plugin.<name>.<option>` sets one of its options.
- `language.<name>.lsp` names the command a language server runs, and `language.<name>.lsp.root ROOT COMMAND...` the one run instead when Carat runs in ROOT or under it, such as `language.ruby.lsp.root ~/work docker compose exec app ruby-lsp`, its words run as written with no shell, the later covering line winning, a ROOT that is not absolute or under `~`, or that holds a `.` or `..` segment, reported (a `language.<name>.formatter` line is reported as not supported yet, since formatting has not landed): opening a file of a language whose `lsp` command is installed starts that server when Carat runs in a directory under a root of `language.trusted_roots` (for example `language.trusted_roots ~/src`, set in the user file, none by default), since a server such as ruby-lsp runs the project's own code; anywhere else the status bar reads `untrusted :LspStart` and `:LspStart` starts it. The bar shows the server's name and its state as one dot after it, colored by the state (starting or indexing, ready, stopped, or crashed, whose dot is followed by `crashed :LspRestart`, the command that restarts it); quitting and `:LspRestart` end the server process Carat started, and no other, and the server is told about the open files. Its diagnostics show as signs in a one-cell column before the line numbers, the cursor line's message after its code in any mode, cut with an ellipsis at the window's edge, the code of the other lines' errors and warnings underlined from the diagnostic's column, and the counts of errors, warnings, infos, and hints on the bar. A server's messages show as notifications at the top right, at most three, leaving after 3, 5, or 8 seconds by severity, and its long work (indexing) as a label, a dim ellipsis, and one spinner cell on the status bar, shown after 0.3 seconds and still with `option.reducedmotion true`; with `NO_COLOR` set both are drawn in ASCII without color. `:messages` shows the messages and notifications shown so far, and `:messages clear` forgets them. They are read from the defaults and the user file only, never from a project's file, so opening a directory cannot choose a program to run. For the same reason a project's file may bind keys only to `none` and to the actions that move, edit, select, search, scroll, fold, complete, or switch buffers, tabs, and windows (the families of `Config::PROJECT_BINDABLE`), not to keys to replay, an action that writes or quits (`file.save`, `quit.*`, `window.quit`), the command line's own actions (`cmdline.*`), or any plugin's action, such as the explorer's delete, in any mode, nor, in insert, replace, or command-line mode or the completion popup, any action but one that edits, moves by arrow, scrolls a page, or completes there (`Config::TEXT_BINDABLE`), so insert-mode `<CR>` cannot leave insert mode and turn the next letters typed into commands, nor `mode.cmdline` or `palette.open` outside the normal and visual modes or on keys typed while editing text, letters, arrows, and the other editing keys, such as `;`, `<Space>x`, or `<Up>` (`<F4>`, `<C-k>p`, or `<M-p>` work); it may not unbind or rebind a key the defaults or your file bind to one of those, to `:` for the command line, or to `<Esc>` that leaves insert mode or the completion popup, so `keymap.normal : none` there is reported and `:` still works, nor bind keys that start with such a key or begin one, such as `:w`; and it may not set `keymap.leader`, which would move the `<leader>` write and quit bindings onto keys such as `d`.

The files load in order, and a later line wins: the built-in defaults (`config/default.caratrc`, every option and binding Carat ships, built into the binary), then `~/.config/carat/caratrc`, then `.caratrc` in the directory Carat starts in. Every line is checked when the files load; a mistake is reported as `file:line: message`, that line is skipped and the rest still applies, and the first problem shows in the message row when Carat starts, with the number of the others. A line holding a byte that is not UTF-8 is such a mistake. A configuration file that is not a regular file (a FIFO, a device) or holds more than 1 MiB, and a project's `.caratrc` that is a symbolic link, also when it becomes one between the check and the open, is reported and not read, so a cloned repository cannot hang or exhaust Carat at startup.
