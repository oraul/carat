# Carat architecture

Carat is a terminal IDE written in Ruby with Neovim's editing model: modal editing, the `[count][operator][motion]` grammar, text objects, registers, and `:` ex commands. It is built, tested, and shipped with Spinel alone. This document holds each layer's concept and its hard rules, and no class description: the code map lists the files and a class's header comment says what it is. A rule is tagged `lint-checked` when a test or a gate fails on a break and `review` when the reviewer holds it. It describes the target system; a piece not built yet is marked planned.

## Principles

Carat feels like Neovim to the hands and is an IDE rather than only an editor: highlighting, diagnostics, go-to-definition, completion, formatting, a file explorer, and a fuzzy finder, with Ruby first. It is plain Ruby, readable, with no native extension and no metaprogramming trick.

Non-goals: Vimscript or Lua (configuration is `.caratrc` lines of `scope.name value`); loading Ruby source at run time (no `require` of a user file, plugins being compiled in or run as processes); byte-for-byte Neovim parity (where Neovim behavior is obscure, Carat picks the simple, documented behavior and records it in a spec); a GUI front end; and Ractor, which has no runtime in Spinel at d6d4a5f0, as at 13ec4862 (only builtin method-table names, no `Ractor.new`, no test) and which CRuby 4.0 still marks experimental. Async work runs behind the async port, threads and queues carry the language servers.

- review: deep modules (Ousterhout): a module's interface is much simpler than the work it hides, so a class or port earns its interface by the complexity it absorbs; a constructor or interface that widens with every feature is a shallow-module smell (`openspec/changes/archive/2026-11-15-architecture-review/design.md`).
- review: no broken windows (The Pragmatic Programmer): a defect, shortcut, or rule break found is fixed in the change that finds it when it is in that change's lines, or else queued at once, never left to spread.
- review: source dependencies point inward only (Layers), every key binding comes from configuration (Configuration), and everything beyond core modal editing is a plugin on the one API, open to third parties (Plugins).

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

Pure Ruby objects with no I/O: the editor's state and the rules of modal editing. They are text, positions, ranges, cursors, selections, registers, the undo history, options, keys and keymaps, the command grammar, motions and operators, windows and layouts, floats, the frame the presenters share, themes, and the JSON library the gateways use.

- review: entities do no I/O and name nothing outside the domain.
- review: a position is a (row, col) pair in code point columns; display width is a presenter concern.
- review: motions, text objects, and operators are pure functions of their inputs, one implementation serving cursor movement and operator ranges; the grammar produces a command value and never touches a buffer.
- review: one owner per piece of state: the buffer list owns the buffers and the buffer feed, the tab list the tab pages and the window ids, a window its cursor, scroll, and selection; the editor state only aggregates, and the composition root hands each record to the holders that need it.
- review: a constant or a rule several use cases share lives in the domain, unless it needs a port.
- review: a float is a window with a placing spec, kept in its tab page's drawing order and never in the layout tree; the frame presenter paints floats last, over the windows and bars, in the `FLOAT_LAYER` group layer, so an overlay is a float, not a new painting path.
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
- review: logic several use cases share that needs a port stays a use case the others call.
- review: the plugin host under `use_cases/plugins/` is host infrastructure and a recorded exception: the one-call rule skips that directory until it moves behind a port to `adapters/plugins/` (`docs/backlog/`); every call into a plugin goes through the guarded concern.
- review: a port reporting no service yields an empty response and a message, never an error.

## Ports

Ports are the interfaces use cases depend on, each a Ruby class whose methods raise `NotImplementedError`, so Spinel sees one concrete method table per port. The input ports are the handlers of the use case layer; the output port is the outcome every handler returns, shown on the message row after the command; the table lists the ports to the outside world, with the driver and the test double of each.

- lint-checked: the table below names every method of every port under `carat/ports/`, and only those, method by method.
- review: three bases answer a failure value instead of raising, for Spinel f34005bf (`docs/spinel-notes.md`, Known miscompilations): `FilePort#stat` answers `PathInfo.missing`, `PluginApi::Host#stat` a missing `FileInfo`, and `Host#icon` a failed `TextResponse`.
- review: a handler table keeps its handlers as `Array[untyped]` behind a `find` declared to return the base class, never in a literal array, which Spinel cannot resolve; the dispatcher and the ex runner depend only on their table.
- review: the action table's names are what a configuration binding may name, besides the plugins' actions.
- lint-checked: the editor never knows which container tool runs: no use case, plugin, or value (the domain, the use cases, the plugins, and the plugin API) names docker, podman, or nerdctl in code, the one adapter of the `ContainerPort` being the place that does.

| Port | Methods | Driver | Test double |
| --- | --- | --- | --- |
| `TerminalPort` | `size`, `read_key(timeout)`, `write(bytes)`, `colors`, `no_color?`, `background`, `enter`, `leave` | `AnsiTerminal`, which reads `COLORTERM` and `TERM` for `colors` and `NO_COLOR` for `no_color?` once, and asks OSC 11 at its first read for `background` | `FakeTerminal` with scripted keys, captured output, 256 colors, a `no_color` writer (default false), `background` unknown until a test answers |
| `ClockPort` | `now`, `sleep(seconds)` | monotonic clock | manual clock |
| `FilePort` | `read(path, limit)` (a regular file of at most `limit` bytes, non-blocking), `read_no_link(path, limit)` (no link), `write(path, text)`, `create(path)` (exclusive, no link), `create_within(root, dir, name, directory)` (in a held `dir`), `create_private(path, text)` (0600), `exist?`, `list(dir)`, `list_first(dir, limit)`, `stat(path)` (a `PathInfo`, `PathInfo.missing` for nothing there), `real_path(path)` (no links), `mkdir(path)`, `mkdir_private(path)` (0700), `rename(from, to)`, `delete(path)` (a file or empty directory), `cwd`, `home` (`""` for none; `DiskFiles` reads `HOME`) | `DiskFiles` | `MemoryFiles` |
| `ConfigPort` | `load` returning the `Domain::Config` of every configuration file in load order, each line carrying its file and line number | `RcConfigGateway` | `FixedConfig`, the shipped defaults with lines a test gives |
| `SignalPort` | `install`, `terminated?`, `resized?`, `acknowledge_resize` | `Signals` | `ManualSignals`, which a test trips |
| `LanguageServicePort` | `poll(state)` when idle, `start(state)`, `restart(state)`, `saved(buffer)`, `waiting?`, `stop` | `JsonRpcLanguageGateway` | `FakeLanguageServices` |
| `CompletionPort` | `ready?`, `candidates`, `documentation`, `shared_request`, never waits | `ServerCompletions` | `FixedCompletions` |
| `ProcessPort` | `spawn(argv)` returning a handle (0 if none), `write(handle, bytes)`, `stop(handle)`; output on the queue; one-shot `capture(argv, environment)`, `timed_out?`, `installed?(name)` (an executable file on an absolute PATH entry), `begin_capture`, `end_capture`, `begin_job`, `job_status`, `end_job` | `ProcessRunner` | `FakeProcesses` |
| `AsyncPort` | `submit(task)`, `cancel(id)`, `running`, `pass`, `wait_readable(io)`, `read_all(io)`, `read_within(io, limit, seconds)`, `sleep(seconds)`, `tick(timeout)`, `take_applied`, `overrun` | `FiberRunner` | `ManualAsync` |
| `ContainerPort` | `list(listener)`, `start(id, listener)`, `stop(id, listener)`, `restart(id, listener)`, `logs(id, listener)`, each a task on the async port answering plain values to the listener and the task's id (0 for a request refused before any task) | `CommandContainers` | `FakeContainers` over the manual async port |
| `MessageQueuePort` | `push(message)`, `pop` (nil at once when empty) | `RuntimeQueue` | `MemoryQueue` |

## Adapters

Interface adapters translate between the outside world and the use cases: they read keys, draw frames, and wrap the services behind ports.

- review: the input controller owns the path from key to use case, including the `timeoutlen` wait for an ambiguous prefix, which uses the clock port; the key decoder turns terminal bytes into key codes, telling a lone `Esc` from an escape sequence by a short timeout.
- review: presenters read the editor state only, and what they draw follows `docs/design.md`; the frame presenter paints into one of two preallocated frames and swaps them, repainting a window row segment only when what it shows changed, and the screen presenter writes only the changed cells as ANSI bytes, one write per frame.
- review: every frame is bracketed in synchronized output (CSI ? 2026 h first, CSI ? 2026 l last, and leave ends with it), never queried: no DECRQM or other mode query, no option.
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
- lint-checked: `Thread.new` appears only in drivers and `Fiber.new` only in the fiber runner.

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

## Configuration

All key bindings and options come from `.caratrc` files in one line format, `scope.name value`, read by one parser; the keymap is built only from it. The sources, in load order: the shipped defaults, `config/default.caratrc` (complete: every key Carat responds to is listed there), embedded in the binary as the generated `carat/domain/default_config.rb`; the user file, `~/.config/carat/caratrc`, under the home the file port reports; and the project file, `.caratrc` in the working directory. A later line of a setting wins, a missing file is skipped, and an unreadable one is reported. A plugin's manifest defaults, applied before these, and `config/plugins.caratrc`, the list of compiled plugins, are written in the same format.

A value is one word, a number, `true` or `false`, a list of words, or empty; a word starting with a double quote runs to the next unescaped one, and a `#` at the start of a word starts a comment. The scopes are `option.<name>` (Vim's option names, and Carat's own), `keymap.leader`, `keymap.<mode> <keys> <action>` (an action name of `docs/actions.md`, a key sequence to replay, or `none` to unbind), `keymap.group`, `keymap.pick` and `keymap.reading`, `plugin.<name>.enabled` and `plugin.<name>.<option>`, `language.<name>.lsp` with `lsp.root`, and `container.command` (the program that lists and controls containers); keys are in Vim notation (`<CR>`, `<C-w>`, `<leader>`). `docs/compatibility.md` lists the option values.

- lint-checked: no key binding is written in Ruby: a `keymap.<mode>` literal outside `carat/plugins/` is refused, every default is a line of `config/default.caratrc`, and the `config_sync` test fails when the generated file is stale or the defaults do not read cleanly.
- lint-checked: every bound action has a handler registered by its feature and a row in `docs/actions.md`, which a test compares.
- review: every line is checked when the files load and each problem is reported as `file:line: message`, the line skipped and the rest loaded; a control character other than tab makes a line malformed, so no escape sequence from a file reaches the screen.
- review: the project file is not trusted to name a program or type keys: a `language.*`, `container.*`, or `keymap.leader` line, a binding to a replay or to an action outside `PROJECT_BINDABLE`, and a rebinding of a key trusted files bind are refused; servers start, and a plugin's `run_program` runs, only under a `language.trusted_roots` root.
- review: a plugin's default bindings and option defaults live in its manifest, applied before the configuration's, so the user file wins.

## Spinel rules

Carat is built, tested, and shipped with Spinel, an ahead-of-time Ruby-to-C compiler at the Ruby 4 language level, and with nothing else: no CRuby anywhere, not even to build Spinel. Spinel parses the program with Prism, infers types across all of it, and emits C, so what it cannot compile is a bug that fails `spin build`. A binary is fixed at compile time, which is why plugins are compiled in or run as processes and no user file is ever required. These rules bind all production code; `docs/spinel-notes.md` holds each with its reason, its symptom, and what enforces it, and is binding with this section.

- lint-checked: standard library only, and only the parts Spinel bundles: no gems, no `json` library (Carat ships `Carat::Json`), no `minitest` (tests use `Carat::Testing`).
- lint-checked: no `IO.popen`, `eval`, `instance_eval`, `class_eval`, `method_missing`, `define_method`, computed instance variable or constant access, and no `Ractor`, which has no runtime in Spinel at d6d4a5f0; child processes use `Process.spawn` with `IO.pipe`.
- review: no computed `send`, no custom `hash` or `eql?` on hash keys, no arrays as keys; string literals are frozen and line arrays hold only strings; every instance variable is assigned in `initialize`; `require_relative` is inlined, so the require graph is the module graph; only UTF-8 and binary encodings exist.
- review: `SIGINT` and `SIGTERM` are trapped before the first thread.
- review: threads, checked at d6d4a5f0 against Spinel's sources and its `docs/limitations.md` (as at 13ec4862), run in parallel with no global lock on an M:N scheduler with work stealing and preemption, and share state only through `Mutex` or `Queue`; the editor core starts none, its waiting work running as fibers on the fiber runner of the async port (Concurrency).
- lint-checked: immutable values are `Data` subclasses and mutable records `Struct` subclasses with `keyword_init: true`, in the subclass form and built with keywords; behavior classes are plain classes.
- lint-checked: every method and attribute carries an inline RBS signature in Spinel's comment form, trusted unverified, with required parameters only.
- review: `docs/spinel-notes.md` is read before code is written, and a pitfall found is added to it with its reason and its check; the compiler, `lint`, and `spinel-doctor` enforce the rest.

## Concurrency

One editor thread runs everything that touches the editor state; work that waits goes through the async port. `AsyncPort` submits a task, cancels it, and has its result applied on the editor thread. Its first adapter, `FiberRunner`, runs each task as a `Fiber` on the editor thread, which yields, parks until a handle is readable, or sleeps; `tick(timeout)` resumes the ready fibers and due timers, then waits on `IO.select` on the parked handles and the keys, and `MainLoop` ticks it in every iteration before it handles the ready keys or polls the language services and presents what is dirty. Spinel has no fiber scheduler (`Fiber.scheduler` is always nil), so the runner is Carat's own; a thread adapter may follow behind the same port, and a Ractor adapter only once Spinel gives Ractor a runtime, which it has not at d6d4a5f0 (a probe of `Ractor.new` raised `NameError`: Ractor has no runtime). The threads `ProcessRunner` starts are the reader and writer per child, one escalate thread per cancelled job, and the `Process.detach` waiters, and no others so far; at d6d4a5f0 (as at 13ec4862) they run in true parallelism on Spinel's M:N scheduler, with scheduler-aware sleep and blocking IO, and share only queues with the editor thread.

- review: there is one editor thread.
- review: a task never makes a blocking call directly; one that never yields stalls the editor thread, so `tick` times each step and `overrun` reports the longest past 50 ms.
- review: a thread hands work to the editor thread only through a queue port, and a result is applied on the editor thread.

## Decisions

| Decision | Chosen | Alternatives | Why |
| --- | --- | --- | --- |
| Toolchain | Spinel and `spin` for everything | CRuby for development | One runtime, no drift between tests and the shipped binary |
| Tests and lint | Own `Carat::Testing` with snapshots, and a Spinel-compiled `test/lint.rb` | `minitest`, RuboCop | Neither compiles with Spinel or runs without CRuby |
| Architecture | Clean Architecture, the dependency rule | Layered MVC | Entities and use cases are testable with no terminal |
| Configuration | `.caratrc` lines, defaults embedded; one format for files, manifests, and the plugin list | JSON, a Ruby file, bindings in code | Easy to diff, reports problems by file and line, one parser |
| JSON | Own reader and writer, for JSON-RPC | stdlib `json`, a gem | Spinel bundles no JSON library |
| Concurrency | One editor thread; async work behind the async port, whose first adapter is a cooperative fiber runner on `IO.select`; reader and writer threads per server with a queue between, plus the escalate and `Process.detach` threads of the process runner | A thread adapter or a Ractor adapter first; one thread | At d6d4a5f0 (as at 13ec4862) Ractor has no runtime in Spinel and `Fiber.scheduler` is always nil, blocking IO and sleep parking the green thread on its M:N scheduler, so the runner is Carat's own |
| Child processes | `Process.spawn` with `IO.pipe`; the process port's `capture` for one-shot tools | `IO.popen` | Spinel refuses `IO.popen` |
| Text storage | Line strings behind five primitives and one in-place splice | Rope, piece table | Simplest for the target sizes |
| Commands | The grammar produces a value, a use case executes | Handlers mutating state while parsing | The dot register, macros, and tests stay simple |
| Rendering | Two flat integer frames painted in turn, only changed runs written | A frame of cell objects, every row diffed | Tens of microseconds and a few dozen allocations per key |
| Highlighting | Line tokenizers in plugins, an integer state per line, a cache the change records invalidate | Tree-sitter, tokenizers in the core | No native extension; an edit tokenizes only what it changes |
| Plugins | Compiled packages and processes over one value-based API | Runtime Ruby loading, Lua | A Spinel binary cannot load code |

## Roadmap

Each item is one OpenSpec change and one pull request, in this order; a proposal names its item, and the code map's delivered changes cite it. Delivered: 1 `project-skeleton`, 2 `editor-foundation`, 3 `command-grammar`, 4 `undo-and-registers`, 5 `visual-modes`, 6 `search-and-substitute`, 7 `buffers-windows-tabs`, 8 `syntax-highlighting`, 10 `language-services`, 11 `plugin-host`, 12 `plugin-explorer-and-finder`. Partly delivered: 9 `options-and-config` (local options are left). Planned: 13 `plugin-protocol`, 14 `plugin-git-and-formatting`, 15 `release-build`.
