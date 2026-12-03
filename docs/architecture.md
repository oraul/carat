# Carat architecture

Carat is a terminal IDE written in Ruby whose editing model is Neovim's: modal editing, the `[count][operator][motion]` grammar, text objects, registers, and `:` ex commands. It is built, tested, and shipped with Spinel, Matz's ahead-of-time Ruby-to-C compiler, at the Ruby 4 language level. No CRuby installation is required at any point, not even to build Spinel (section 2). This document fixes the architecture that every OpenSpec change builds on. It describes the target system; a piece not built yet is marked planned, and the roadmap at the end says in what order the pieces land.

## 1. Goals and non-goals

Goals:

- Feel like Neovim to the hands. Normal, insert, visual, replace, operator-pending, and command-line modes behave as a Neovim user expects, for the subset of commands Carat implements.
- Be an IDE, not only an editor: syntax highlighting, diagnostics, go-to-definition, completion, formatting, a file explorer, and a fuzzy finder, with Ruby as the first-class language.
- Spinel does everything. Building, running, and testing all go through `spin`; the result is one binary; nobody needs CRuby.
- Be plain Ruby. Readable, testable, no native extensions, no metaprogramming tricks.
- Follow Clean Architecture. Business rules at the center, frameworks and devices at the edge, dependencies pointing inward only.
- Every key binding comes from the configuration files (section 7). There are no bindings hard-coded in Ruby.
- Be extensible with plugins. Anything beyond core modal editing is built on one plugin API, and the same API is open to third parties.

Non-goals:

- Vimscript or Lua compatibility. Configuration is `.caratrc` lines of `scope.name value`.
- Loading Ruby source at run time. A Spinel binary is fixed at compile time, so plugins are either compiled in as packages or run as separate processes (section 9). There is no `require` of a user file.
- Byte-for-byte Neovim parity. Where Neovim behavior is obscure, Carat picks the simple, documented behavior and records it in a spec.
- GUI front ends. The only front end is a terminal.
- Ractor, which has no runtime in Spinel at 13ec4862 (only builtin method-table names, no `Ractor.new`, no test) and which CRuby 4.0 still marks experimental. Carat's async work runs behind the async port (section 8.4); threads and queues carry the language servers, and a Ractor adapter may come behind the same port.

Design principles, binding:

- Deep modules (John Ousterhout, A Philosophy of Software Design): a module's interface is much simpler than the work it hides, so a class or port earns its interface by the complexity it absorbs; a constructor or interface that widens with every feature is a shallow-module smell, as the architecture review's H2 and M5 found (`openspec/changes/archive/2026-11-15-architecture-review/design.md`).
- No broken windows (The Pragmatic Programmer): a defect, shortcut, or rule break found is fixed in the change that finds it when it is in that change's lines, or else queued at once, never left to spread.

## Layers

Carat follows Clean Architecture: business rules at the center, devices and frameworks at the edge, and source dependencies pointing inward only. Each layer is a namespace and a directory; a feature subdirectory such as `use_cases/windows/` groups files and adds no namespace.

| Layer | Namespace | Directory | Rank |
| --- | --- | --- | --- |
| Entities | `Carat::Domain` | `carat/domain/` | 0 |
| Plugin API, a ring beside the entities | `Carat::PluginApi` | `carat/plugin_api.rb` | 0 |
| Ports | `Carat::Ports` | `carat/ports/` | 1 |
| Use cases | `Carat::UseCases` | `carat/use_cases/` | 2 |
| Interface adapters | `Carat::Adapters` | `carat/adapters/` | 3 |
| Frameworks and drivers | `Carat::Drivers` | `carat/drivers/` | 4 |
| Test doubles, at the edge beside the drivers | `Carat::Doubles` | `carat/doubles/` | 4 |
| Compiled plugins | `Carat::Plugins::<Name>` | `carat/plugins/<name>/` | 9 |

The rank is the one of `test/lint.rb`. Entities know nothing outside themselves. Use cases know entities and the ports they need, never an adapter. Adapters implement ports and translate between the outside world and the use cases. Drivers are the only place that names a concrete device.

- lint-checked: a file requires only files of its own rank or a lower one.
- lint-checked: a line of code names only layers of its own rank or a lower one (`Domain::`, `PluginApi::`, `Ports::`, `UseCases::`, `Adapters::`, `Doubles::`, `Drivers::`, `Plugins::`), strings and comments aside; the require graph and the namespaces are both checked.
- lint-checked: the doubles and the drivers never name each other.
- lint-checked: the test doubles are not in the production require graph: `carat.rb` leaves them out, and only `carat/test_support.rb` and `carat/doubles/` require them.
- lint-checked: the plugin API requires nothing and names no layer; every layer may name it.
- review: plain values cross a boundary (integers, strings, symbols, arrays, small immutable value objects); no layer hands another a live object from a lower layer that it would have to understand.
- review: waiting work starts only through the async port, and a task never makes a blocking call directly (Concurrency).
- review: an exception to a rule is recorded where it lives, in the code map or the backlog, with its reason; none is silent.

## Entities

Pure Ruby objects with no I/O: the editor's state and the rules of modal editing. They are text, positions, ranges, cursors, selections, registers, the undo history, options, keys and keymaps, the command grammar, motions and operators, windows and layouts, the frame the presenters share, themes, and the JSON library the gateways use.

- review: entities do no I/O and name nothing outside the domain.
- review: a position is a (row, col) pair in code point columns; display width is a presenter concern.
- review: motions, text objects, and operators are pure functions of their inputs, one implementation serving cursor movement and operator ranges; the grammar produces a command value and never touches a buffer.
- review: one owner per piece of state: the buffer list owns the buffers and the buffer feed, the tab list the tab pages and the window ids, a window its cursor, scroll, and selection; the editor state only aggregates, and the composition root hands each record to the holders that need it.
- review: a constant or a rule several use cases share lives in the domain, unless it needs a port.
- review: the frame is a view model of flat integer arrays with no terminal knowledge, which keeps cell reads unboxed under Spinel.
- review: `Carat::Json` lives with the entities because use cases and adapters both need it and it has no I/O; the configuration is not JSON.

## Edit path

Every change to a buffer's text passes through one place, so undo, highlighting, plugin events, and language services all follow it.

- lint-checked: only `Buffer` changes its line array: an assignment to `lines` or one of its elements, or a mutating call on it, is refused anywhere else, tests included.
- review: `Buffer` has five primitives (`insert`, `delete`, `replace`, `set_lines`, `reload`), each ending in one private splice that clamps the rows, keeps at least one line, applies `LineSplice`, counts one change, and records a change record; no edit allocates in proportion to the buffer.
- review: lines are never mutated in place, so change records, line caches, and syntax tables share line strings by identity.
- review: change records are grouped into transactions in three places only: the dispatcher around every command, the end of an insert session, and the plugin host around an edit request or a scratch refresh; opening one that is open joins it, a primitive outside any is a transaction of its own, and one without records is dropped.
- review: a closed transaction goes to the buffer's undo tree (a history transaction and a plugin's scratch buffer excepted) and to the buffer feed, from which the plugin host makes events.
- review: undo and redo replay a state's records through the same splice, inside a history transaction, so rendering, cursor clamping, signs, syntax, and plugins follow them like any edit.
- review: per-row integer tables (sign marks, syntax end states) move with the rows through the splice's own shift, and the modified flag is derived from the change counter, never set by hand.

## Syntax path

Highlighting follows the edit path instead of rescanning. A tokenizer, which a plugin provides per filetype, takes one line and the state at its start, an integer, and gives the line's tokens and the state at its end.

- review: every splice moves the buffer's syntax cache with the rows, marks the inserted rows unknown, and lowers the valid frontier to the first changed row; advancing stops where a row's end state equals the one stored, so an edit is tokenized again only until the state settles.
- review: only the rows a window shows and the rows above them are ever tokenized; a cursor move or a redraw tokenizes nothing, the tokens of the visible lines being kept by line identity in two generations turned once per frame.
- review: tokens are flat integer triples (start column, length, group id) in code point columns, and the state is a non-negative integer the host only compares; no per-token object crosses the plugin boundary.
- review: a tokenizer that raises is disabled and its buffer drawn plain or by the next plugin declaring the syntax.

## Use cases

Each use case is one class named by a verb phrase for one operation. Use cases orchestrate entities and are the core's only caller of ports; `docs/examples.md` holds the golden one and its wiring.

- lint-checked: a use case has one public method, `call`, which takes the state and the operation's inputs and returns a response value; everything else is private, its constants are in `private_constant`, and no other file names `UseCase::CONSTANT`, a run-time check in Spinel.
- lint-checked: a constructor takes required keyword arguments, built once in the composition root; a default is allowed only for a collaborator with no arguments, state, or I/O.
- lint-checked: a concern holds behavior only: a module under `<layer>/concerns/` with no instance variables, constructor, `extend`, `included` hook, or `define_method`, its methods `# @rbs skip`, its readers listed at its top.
- review: each real operation with its own inputs is a use case (`u` is `UndoStep`, `:undo N` is `UndoToState`); variants of one operation go through the one `call` as a symbol, a flag, or a small `Data` request.
- review: input ports live in `use_cases/`: the action handlers and the ex handlers are how the core reaches use cases, one handler class per feature with a `register` class method taking the feature's use cases as keywords; handlers, tables, the command runner, outcomes, and requests are not use cases.
- review: logic several use cases share moves into the domain, unless it needs a port, and then it stays a use case the others call.
- review: the plugin host under `use_cases/plugins/` is host infrastructure and a recorded exception: the one-call rule skips that directory until it moves behind a port to `adapters/plugins/` (`docs/backlog/`); every call into a plugin goes through the guarded concern.
- review: a port reporting no service yields an empty response and a message, never an error.

## Ports

Ports are the interfaces use cases depend on, each a Ruby class whose methods raise `NotImplementedError`, so Spinel sees one concrete method table per port. The input ports are the handlers of the use case layer; the output port is the outcome every handler returns, shown on the message row after the command; the table lists the ports to the outside world, with the driver and the test double of each.

- lint-checked: the table below names every method of every port under `carat/ports/`, and only those, method by method.
- review: three bases answer a failure value instead of raising, for Spinel f34005bf (`docs/spinel-notes.md`, Known miscompilations): `FilePort#stat` answers `PathInfo.missing`, `PluginApi::Host#stat` a missing `FileInfo`, and `Host#icon` a failed `TextResponse`.
- review: a handler table keeps its handlers as `Array[untyped]` behind a `find` declared to return the base class, never in a literal array, which Spinel cannot resolve; the dispatcher and the ex runner depend only on their table.
- review: the action table's names are what a configuration binding may name, besides the plugins' actions.

| Port | Methods | Driver | Test double |
| --- | --- | --- | --- |
| `TerminalPort` | `size`, `read_key(timeout)`, `write(bytes)`, `colors`, `no_color?`, `background`, `enter`, `leave` | `AnsiTerminal`, which reads `COLORTERM` and `TERM` for `colors` and `NO_COLOR` for `no_color?` once | `FakeTerminal` with scripted keys, captured output, 256 colors, a `no_color` writer (default false) |
| `ClockPort` | `now`, `sleep(seconds)` | monotonic clock | manual clock |
| `FilePort` | `read(path, limit)` (a regular file of at most `limit` bytes, non-blocking), `read_no_link(path, limit)` (no link), `write(path, text)`, `create(path)` (exclusive, no link), `create_private(path, text)` (0600), `exist?`, `list(dir)`, `list_first(dir, limit)`, `stat(path)` (a `PathInfo`, `PathInfo.missing` for nothing there), `real_path(path)` (no links), `mkdir(path)`, `mkdir_private(path)` (0700), `rename(from, to)`, `delete(path)` (a file or empty directory), `cwd`, `home` (`""` for none; `DiskFiles` reads `HOME`) | `DiskFiles` | `MemoryFiles` |
| `ConfigPort` | `load` returning the `Domain::Config` of every configuration file in load order, each line carrying its file and line number | `RcConfigGateway` | `FixedConfig`, the shipped defaults with lines a test gives |
| `SignalPort` | `install`, `terminated?`, `resized?`, `acknowledge_resize` | `Signals` | `ManualSignals`, which a test trips |
| `LanguageServicePort` | `poll(state)` when idle, `start(state)`, `restart(state)`, `saved(buffer)`, `waiting?`, `stop` | `JsonRpcLanguageGateway` | `FakeLanguageServices` |
| `CompletionPort` | `ready?`, `candidates`, `documentation`, `request`, never waits | `ServerCompletions` | `FixedCompletions` |
| `ProcessPort` | `spawn(argv)` returning a handle (0 if none), `write(handle, bytes)`, `stop(handle)`; output on the queue; one-shot `capture(argv, environment)`, `timed_out?`, `begin_capture`, `end_capture`, `begin_job`, `job_status`, `end_job` | `ProcessRunner` | `FakeProcesses` |
| `AsyncPort` | `submit(task)`, `cancel(id)`, `running`, `pass`, `wait_readable(io)`, `read_all(io)`, `read_within(io, limit, seconds)`, `sleep(seconds)`, `tick(timeout)`, `take_applied`, `overrun` | `FiberRunner` | `ManualAsync` |
| `MessageQueuePort` | `push(message)`, `pop` (nil at once when empty) | `RuntimeQueue` | `MemoryQueue` |

## Adapters

Interface adapters translate between the outside world and the use cases: they read keys, draw frames, and wrap the services behind ports.

- review: the input controller owns the path from key to use case, including the `timeoutlen` wait for an ambiguous prefix, which uses the clock port; the key decoder turns terminal bytes into key codes, telling a lone `Esc` from an escape sequence by a short timeout.
- review: presenters read the editor state only, and what they draw follows `docs/design.md`; the frame presenter paints into one of two preallocated frames and swaps them, repainting a window row segment only when what it shows changed, and the screen presenter writes only the changed cells as ANSI bytes, one write per frame.
- review: gateways give use cases plain values, never JSON or bytes; the language gateway speaks JSON-RPC over stdio to one server per language through the process port, only on idle reads, and treats a server's output as untrusted.
- review: the configuration gateway reads the embedded defaults, then the user file, then the project file, which is untrusted, into one configuration; a file that is not regular or is over 1 MiB is reported and not read.
- review: tokenizers are plugins, never adapters, and Tree-sitter is excluded because it needs a native extension.

## Drivers

Frameworks and devices at the edge: the terminal, the files, the clock, the processes, the signals, the main loop, and the async runner. `bin/carat.rb` is the composition root of the binary.

- review: drivers are the only place that names a concrete terminal, file system, process, or thread, and they are built only in `bin/carat.rb`; the editor assembly is the composition root shared by the binary and the test harness.
- review: the assembly reads the configuration once, builds every record and use case once, and hands each by keyword to its holders, keeping a reader or a ledger entry for each so a test checks that every holder got the same object; a value the configuration leaves out falls back to Vim's default in the domain, never in the assembly.
- review: `STDIN.raw` holds a single call in `bin/carat.rb`; signal handlers set a flag only, and a resize is a flag the main loop checks and acknowledges each iteration.
- review: the terminal driver reads bytes with `readpartial`, so no bytes hide in a buffer `IO.select` cannot see.
- review: a child runs by `Process.spawn` over `IO.pipe` pairs, never `IO.popen`; stopping it sends TERM, then KILL after a timeout, and `PIPE` is trapped.
- review: `Thread.new` appears only in drivers and `Fiber.new` only in the fiber runner (Concurrency).

## Plugins

Everything beyond core modal editing is a plugin: the file explorer, the fuzzy finder, git signs, the tokenizers. A Spinel binary cannot load code at run time, so there are two kinds with one API between them: compiled plugins, `spin` packages built in and listed in `config/plugins.caratrc`, from which the registry is generated, and process plugins, executables that speak the plugin protocol over stdio and that the host does not wait on. `docs/plugins.md` is the guide.

The API, `carat/plugin_api.rb`, is a set of plain values and port methods the host implements. A manifest declares the name, the versions, actions, ex commands, default key bindings, filetypes, event subscriptions, and options. Through its host a plugin reads and edits buffers (an edit is a validated batch, one undo state), moves the cursor, opens scratch buffers and floats, sets status segments and signs, asks for input, works on files inside a root, runs a program, tokenizes, and submits async tasks. Every call is a request value in and a response value out, with no callbacks; buffers and windows are addressed by stable ids and every string crossing is a copy. Events are delivered after the key that caused them, queued during plugin calls and delivered in at most eight rounds.

- lint-checked: a compiled plugin requires only `carat/plugin_api.rb` and files of its own directory, the generated `registry.rb` that requires every plugin being the one exception, and names no `Domain::`, `Ports::`, `UseCases::`, `Adapters::`, `Drivers::`, or `Doubles::` constant outside comments.
- lint-checked: every request of `PluginApi::Host` has its `PluginLink` override, and the registry is rendered again from the plugin list to catch a stale generated file.
- review: the editor starts, edits, saves, and quits with every plugin disabled; core editing never depends on a plugin.
- review: a plugin that raises is disabled: anything it raises, its manifest included, is reported and disables it with its windows, signs, status, prompt, and bindings, and never ends the editor or corrupts a buffer, since every edit request is validated item by item and applied as one transaction, rolled back if it still fails; an ex command a plugin runs four calls deep is refused.
- review: a plugin's bindings never override a user's, `config/default.caratrc` never holds a plugin's bindings, and a plugin activates on its first trigger.
- review: the API is versioned (`PluginApi::VERSION`, its history in `docs/plugins.md`): a minor version adds, a major version changes what a plugin writes, and the host refuses a manifest of another major version or a newer minor, and a second plugin with a registered name.
- review: a process plugin starts only from a command the user's configuration names, never the project's.

## 7. Configuration and key maps in .caratrc files

All key bindings and options come from configuration files in one line format, the `.caratrc`. The shipped defaults, the user's file, the project's file, a plugin's manifest defaults, a plugin's scratch keymap, and the list of compiled plugins are all written in it and read by one parser, and the keymap entities are built only from it.

- `config/default.caratrc` in the repository is the single source of truth for default bindings and default options. It is complete: every key Carat responds to is listed there, including `h j k l` and `:`.
- The user file is `~/.config/carat/caratrc`, under the home directory the file port reports, and the project file is `.caratrc` in the working directory. Loading order is the defaults, the user file, the project file; their lines are applied in that order, so a later line of the same setting wins, within one file too. A missing file is skipped; a file that is there but cannot be read is reported.
- A native binary cannot read `config/default.caratrc` from the repository at run time, so `spin run carat-gen-config` generates `carat/domain/default_config.rb` from it, the text embedded as `DEFAULT_CARATRC` and read at startup like any other file. The generator refuses a line that does not read before writing anything. The generated file is committed, and the `config_sync` test fails when it is out of date. The `.caratrc` file is edited; the Ruby file never is.

The format:

```
# Every line is "scope.name value"; # starts a comment.
option.number true
option.tabstop 2
option.theme carat-dark
keymap.leader <Space>
keymap.normal <leader>e plugin.explorer.toggle
keymap.normal <leader>w :w<CR>
keymap.normal Q none
keymap.group <leader>w windows
keymap.normal "\"" register.select
plugin.explorer.enabled true
plugin.explorer.width 30
plugin.explorer.ignore .git build tmp
language.ruby.lsp ruby-lsp
```

- A line is a key, two or more segments of lowercase letters, digits, and underscores joined by dots, and a value, the rest of the line split into words at spaces and tabs: one word is a word, a number, or `true` or `false`; several are a list; none is the empty list. A word that starts with a double quote runs to the next unescaped one, keeping its spaces, with `\"` and `\\` as escapes; a quote inside any other word is an ordinary character, so `i"` needs no quoting. A `#` at the start of a word starts a comment. A carriage return before the newline is ignored, and a control character other than tab makes the line malformed, so no escape sequence from a file reaches the screen.
- `Domain::RcParser` reads a line by walking its bytes into an `RcParse` (key, words, error); `Domain::Config` holds the `RcLine` values of every file in load order, each with its file label, file ordinal, and line number, and the problems noted on them; `Domain::RcValue` holds the four value kinds, bool, integer (one to nine digits), string (one word), and list, with their messages.
- Scopes: `option.<name>` sets an option by its Vim name, of `:set`'s kinds: `number`, `relativenumber`, `expandtab`, `autoindent`, `ignorecase`, `smartcase`, `hlsearch`, `incsearch`, `cursorline`, `list`, `hidden`, and `wrap` take a flag; `tabstop`, `shiftwidth`, `scroll`, `scrolloff`, `timeoutlen`, `undolevels`, and `showtabline` a number; `clipboard`, `icons` (`nerd`, `unicode`, or `ascii`), `theme` (`docs/compatibility.md`, Themes), `background` (`terminal` or `theme`), `listchars`, and `winborder` one word; Carat's own `keyhints.delay`, `layout.*`, `breadcrumbs`, and `indentguides` take the values `docs/compatibility.md` lists. `keymap.leader <keys>` sets what `<leader>` stands for, one key, Vim's backslash when no line sets it. `keymap.<mode> <keys> <action>` binds in a `Mode` but `replace`; the action is an action name of `docs/actions.md`, a key sequence to replay, such as `:w<CR>`, or `none` to unbind. `keymap.group <keys> <name>` names a normal-mode prefix for the key hints. `keymap.pick <keys> <action>` binds only in a pick list's buffer. `plugin.<name>.enabled` and `plugin.<name>.<option>` configure a compiled plugin. `language.<name>.lsp` names a server's command, `lsp.root ROOT COMMAND...` the one under ROOT; `formatter` is not supported yet (item 14).
- Keys are written in Vim notation: plain characters, `<CR>`, `<Esc>`, `<Tab>`, `<BS>`, `<Space>`, `<Up>`, `<C-x>`, `<A-x>`, `<F1>` to `<F12>`, `<leader>`.
- Every line is checked when the files load, each problem reported as `file:line: message` under its path above; the line is skipped, the rest loads. `Config#read` checks the form, the scope, and the language settings; `Options.from_config` the option names, kinds, icon sets, and themes; `Keymap#add_checked` the modes, the word counts, the key notation, and the action names, which the action table or a registered plugin must declare; the plugin host the plugin names (except in the shipped defaults, which name every compiled plugin and which `config_sync` checks against the registry), `enabled`, and the options and kinds each manifest declares. Each notes its problems on the `Config`, which reports them in file and line order, the first shown in the message row after startup with the count of the others.
- The project file is not trusted to name a program or type keys: a `language.*` or `keymap.leader` line, a binding to a replay or an action outside `PROJECT_BINDABLE` (no write, quit, `cmdline.*`, `plugin.*`; text modes `TEXT_BINDABLE`; prompts in normal, visual, off typed keys), and one of or around a key trusted files bind so or to `mode.cmdline` (`none` too) are refused, so a directory never picks what Carat runs or writes. Servers start on their own, and a plugin's `run_program` runs, only under a `language.trusted_roots` root. Later program or replay settings follow it.
- A plugin's own default bindings and option defaults live in its manifest as lines of the same format and are applied before the configuration's, so the user file wins.
- `config/plugins.caratrc` lists the compiled plugins, one `plugin.<name> <path> <class>` line each, a file of its own so the runtime configuration holds only settings; section 9.2.

## Spinel rules

Carat is built, tested, and shipped with Spinel, an ahead-of-time Ruby-to-C compiler at the Ruby 4 language level, and with nothing else: no CRuby anywhere, not even to build Spinel. Spinel parses the program with Prism, infers types across all of it, and emits C, so what it cannot compile is a bug that fails `spin build`. A binary is fixed at compile time, which is why plugins are compiled in or run as processes and no user file is ever required. These rules bind all production code; `docs/spinel-notes.md` holds each with its reason, its symptom, and what enforces it, and is binding with this section.

- lint-checked: standard library only, and only the parts Spinel bundles: no gems, no `json` library (Carat ships `Carat::Json`), no `minitest` (tests use `Carat::Testing`).
- lint-checked: no `IO.popen`, `eval`, `instance_eval`, `class_eval`, `method_missing`, `define_method`, computed instance variable or constant access, and no `Ractor`, which has no runtime in Spinel at 13ec4862; child processes use `Process.spawn` with `IO.pipe`, or `Open3`.
- review: no computed `send`, no custom `hash` or `eql?` on hash keys, no arrays as keys; string literals are frozen and line arrays hold only strings; every instance variable is assigned in `initialize`; `require_relative` is inlined, so the require graph is the module graph; only UTF-8 and binary encodings exist.
- review: `STDIN.raw { }` holds a single call; signal handlers set a flag only, and `SIGINT` and `SIGTERM` are trapped before the first thread.
- review: threads, checked at 13ec4862, run in parallel with no global lock on an M:N scheduler with work stealing and preemption, and share state only through `Mutex` or `Queue`; the editor core starts none.
- lint-checked: immutable values are `Data` subclasses and mutable records `Struct` subclasses with `keyword_init: true`, in the subclass form and built with keywords; behavior classes are plain classes.
- lint-checked: every method and attribute carries an inline RBS signature in Spinel's comment form, trusted unverified, with required parameters only.
- review: `docs/spinel-notes.md` is read before code is written, and a pitfall found is added to it with its reason and its check; the compiler, `lint`, and `spinel-doctor` enforce the rest.

## 11. Repository layout

The layout is the one `spin` expects: a manifest, a library file with a directory of the same name, `bin/` compile roots, and `test/` programs. The tree names the directories and the files outside them; `docs/codebase-map.md` places every file.

```
spin.toml                       manifest: package name, version, no dependencies
Makefile                        command map over spin, spinel, OpenSpec, and tools/
.gitignore                      build/, dist/, and tmp/
tools/noruby/ruby               a ruby that refuses to run and exits 127, first on the PATH of every make target
tools/analysis_budget.sh        the analysis budget: Spinel's re-narrowing rounds per compile root, checked
tools/run_tests.sh              runs tests from a compiled runner and compares each with its snapshot
tools/ci_scope.sh               decides whether a CI run needs the checks
tools/spinel/                   the header Spinel generates with CRuby, vendored, and its port
tmp/                            .spinel, the Spinel checkout, and .toolchain, the installed toolchain; ignored by git, hidden from spin
bin/carat.rb                    entry point and composition root; builds to build/bin/carat
bin/carat-gen-config.rb         generates carat/domain/default_config.rb and the plugin registry from config/
config/default.caratrc          every default option and key binding
carat.rb                        require graph, innermost layer first; no test double
carat/test_support.rb           require graph of test and benchmark programs: carat.rb and the doubles
carat/version.rb
carat/testing.rb                assertion harness used by test/*.rb
carat/domain/                   entities, json.rb, and the generated default_config.rb
carat/use_cases/                use cases, with actions/ and ex/ (the handlers and their tables), feature directories, plugins/, and concerns/
carat/ports/                    the port interfaces of section 6
carat/adapters/                 controllers, presenters, and gateways (the plugin gateway planned)
carat/drivers/                  terminal, files, processes and their threads, clock, signals, the main loop
carat/plugin_api.rb             the only file a plugin may require; the innermost ring beside the entities
carat/plugins/
  registry.rb (generated)       explicit require and constructor per plugin
  explorer/ ruby/ finder/        built-in compiled plugins, git_signs/
  hello/                        the smallest example, a test fixture outside the registry
config/plugins.caratrc          the ordered list of compiled plugins
carat/doubles/                  the test doubles of section 10
bench/                          keys.rb, the key benchmark; run.sh, allocations and the budget; profile.sh
test/                           one module per file, each with a committed .expected
  domain_buffer.rb domain_motions.rb ... use_cases_*.rb adapters_*.rb
  editor_*.rb lint.rb config_sync.rb smoke_*.rb
  runner/run_all.rb             the test runner: every test in one program, run by name
build/                          spin output, ignored by git
docs/
  architecture.md compatibility.md actions.md plugins.md (plugin-protocol.md planned)
openspec/                       specs are the behavioral source of truth
```

## 12. Roadmap as OpenSpec changes

Each item is one OpenSpec change and one pull request, in this order. Each leaves the editor usable and `make check` green.

1. `project-skeleton`: `spin.toml`, the `carat.rb` require graph, `Carat::Testing`, the `Json` entity with its tests, the default configuration with the generator executable and the `config_sync` test, the `lint` test, continuous integration that builds Spinel and runs `spin build` and `spin test`, and a `bin/carat.rb` that opens a file and quits. This change proves the whole toolchain before any editing exists.
2. `editor-foundation`: ports and drivers, `Buffer` with the four primitives, `KeyDecoder`, `Keymap` from the configuration, `HandleKey`, `FramePresenter` and `ScreenPresenter` for one window, normal and insert modes with the foundation bindings, command-line mode with `:w :q :wq :e`, and the editor test harness.
3. `command-grammar`: `CommandGrammar`, counts, registers, the full motion set, the first operators, text objects. `docs/compatibility.md` starts here.
4. `undo-and-registers`: `Transaction`, `UndoTree`, `u`, `Ctrl-R`, the dot command, numbered and named registers. Delivered after `visual-modes`: the undo tree with `U`, `g-`, `g+`, and the undo ex commands, the dot command over every change including the visual operators, and the numbered, small delete, black hole, and read-only registers with `:registers`.
5. `visual-modes`: charwise, linewise, and blockwise selection with operators. Delivered ahead of item 4 at the user's request; the `'<` and `'>` marks arrive with the change that brings marks, set from the selection each window already keeps.
6. `search-and-substitute`: `/ ? n N * #`, `hlsearch`, `incsearch`, `:s`, `:g`, `:v`.
7. `buffers-windows-tabs`: buffer list, splits, `Ctrl-W` commands, tab pages, and their ex commands. Delivered in two changes: `windows-and-splits` brought the layout, the `Ctrl-W` commands, the tab pages, and the buffer list that windows share, ahead of the plugins that need a side window; `buffer-list` brought `:ls`, `:bn`, `:bp`, `:bd`, `:b N`, and the `E162` line of `:qa`, after the plugin items.
8. `syntax-highlighting`: tokenizer interface, Ruby tokenizer, themes, color output. Delivered with the engine in the core and each language a plugin: filetype detection, the highlight groups, the syntax cache that the edit path invalidates, the `ruby` plugin, the two themes, and truecolor, 256-color, and 16-color output, with `:syntax` and a `:set` limited to `filetype` and `syntax`.
9. `options-and-config`: `:set`, local options, user and project config files with merge and unbinding. The configuration files arrived first, outside the order, with `caratrc-config` at the user's request: the `.caratrc` format of section 7, the user file and the project file over the defaults, later lines winning, `none` to unbind, problems by file and line. `set-options` and its parts added `:set` and `:colorscheme`; left: local options.
10. `language-services`: `ProcessPort`, the service threads, `JsonRpcLanguageGateway`, `ruby-lsp` integration, diagnostics, go-to-definition, hover, completion menu. Delivered (map).
11. `plugin-host`: `carat/plugin_api.rb`, the manifest, the plugin host use cases, the generated registry from the plugin list, events, scratch buffers with plugin-owned keymaps, and the lint rule for plugin dependencies. Proven by a tiny built-in `hello` plugin that adds one action and one ex command.
12. `plugin-explorer-and-finder`: the file tree and the fuzzy finder as the first compiled plugins. Delivered: `plugin-explorer` (the tree, icons, file requests in a root, a prompt), `file-finder` (API 2.5), `buffer-picker` (API 2.14).
13. `plugin-protocol`: the protocol document docs/plugin-protocol.md, the JSON-RPC plugin gateway reusing the language service framing, and a sample process plugin written in CRuby to prove the protocol from outside the binary.
14. `plugin-git-and-formatting`: git signs and status as a plugin; RuboCop formatting through the language service.
15. `release-build`: reproducible builds for Linux and macOS with `spin build` and `spin pack`, release packaging, `spin install`, and the smoke tests against the released binary.

Before item 10 starts, a short spike verifies on Spinel that a subprocess with piped stdin and stdout can be read from a thread while the main thread sits in `IO.select`. The spike result is recorded in the change's design document.

## 13. Decisions and alternatives

| Decision | Chosen | Alternatives considered | Why |
| --- | --- | --- | --- |
| Toolchain | Spinel and `spin` for everything: build, run, test, package | CRuby for development with Spinel for releases; CRuby only | One runtime means no behavior drift between tests and the shipped binary, and no CRuby install anywhere |
| Test harness | Own `Carat::Testing` with snapshot output under `spin test` | `minitest`; `test-unit` | Neither framework compiles with Spinel; snapshot diffs make failures readable and the harness is tiny |
| Lint | A Spinel-compiled `test/lint.rb` | RuboCop | RuboCop needs CRuby; the rules Carat needs are few and specific |
| Architecture | Clean Architecture with four layers and the dependency rule | Layered MVC; hexagonal only | Entities and use cases are testable with no terminal; drivers and compilers can change at the edge |
| Configuration | `.caratrc` lines of `scope.name value`, defaults included, embedded in the binary; one format for files, manifests, and the plugin list | JSON (the first format, replaced at the user's request); Ruby config file; bindings in code | One line per setting is easy to write and diff, takes comments, and reports problems by file and line; no metaprogramming; one parser for every source |
| JSON | Own five-hundred-line reader and writer, for JSON-RPC | stdlib `json`; a gem | Spinel bundles no JSON library and refuses the pure one; the subset Carat needs is small |
| Concurrency | One editor thread; async work behind one async port (submit, cancel, a result applied on the editor thread) whose first adapter is a cooperative fiber runner on `IO.select`; a reader and a writer thread per server, a queue between | A thread adapter or a Ractor adapter first; everything on one thread | At 13ec4862 Ractor has no runtime in Spinel and its fiber scheduler is not supported (`Fiber.scheduler` is always nil, blocking IO and sleep park the green thread on its M:N scheduler), so the runner is carat's own on `IO.select`; a thread adapter or a Ractor adapter is allowed later behind the same port; one thread would block on slow servers |
| Child processes | `Process.spawn` with `IO.pipe`, `Open3` for one-shot tools | `IO.popen` | `IO.popen` is refused by Spinel at compile time |
| Text storage | Array of line strings behind five primitives and one in-place splice | Rope; piece table | Simplest structure for the target sizes; replaceable later |
| Command handling | Grammar produces a value, use case executes | Handlers mutate state while parsing | Pure parsing makes the dot register, macros, and tests simple |
| Rendering | Two flat integer frames painted in turn; rows repainted when what they show changed; changed runs and scroll regions written | A full frame of cell objects then a diff of every row | Measured at 200 by 60: rendering fell from about 0.9 ms and 8,000 allocations per key to tens of microseconds and a few dozen allocations, and a one-line scroll from 13 KB to a few hundred bytes |
| Highlighting | Hand-written line tokenizers in plugins, an integer state per line, and a cache invalidated by the change records | Tree-sitter; tokenizers in the core; tokenizing the visible rows every frame | No native extension, which Spinel cannot link; a language is a plugin anyone can add; the cache makes a cursor move tokenize nothing and an edit only what it changes |
| IDE features | Use cases over `LanguageServicePort` | Built into the editor loop | Optional, replaceable, and mockable |
| Plugins | Two kinds, compiled packages and processes, over one value-based API | Runtime Ruby loading; Lua; processes only | A Spinel binary cannot load code; compiled plugins give speed, process plugins give any-language freedom, and one API keeps both honest |
