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
- Byte-for-byte Neovim parity. Where Neovim is obscure, Carat picks the simple, documented one and notes it in a spec.
- GUI front ends. The only front end is a terminal.
- Ractor, which has no runtime in Spinel at 13ec4862 (only builtin method-table names, no `Ractor.new`, no test) and which CRuby 4.0 still marks experimental. Carat's async work runs behind the async port (section 8.4); threads and queues carry the language servers, and a Ractor adapter may come behind the same port.

Design principles, binding:

- Deep modules (John Ousterhout, A Philosophy of Software Design): a module's interface is much simpler than the work it hides, so a class or port earns its interface by the complexity it absorbs; a constructor or interface that widens with every feature is a shallow-module smell, as the architecture review's H2 and M5 found (`openspec/changes/archive/2026-11-15-architecture-review/design.md`).
- No broken windows (The Pragmatic Programmer): a defect, shortcut, or rule break found is fixed in the change that finds it when it is in that change's lines, or else queued at once, never left to spread.

## 2. Runtime and compiler

- Compiler: Spinel. It parses Ruby with Prism, infers types across the whole program, emits C, and calls the system C compiler. Its language level is Ruby 4. The project pins one exact Spinel commit in the Makefile, so every build uses the same compiler; bumping it is a deliberate change in its own pull request, which also regenerates the vendored header `tools/spinel/spinel_rt_responds_generated.h` at the new commit with `make spinel-header`.
- Toolchain location: `make toolchain` fetches the pinned commit into `tmp/.spinel`, copies the vendored header into it so no Ruby interpreter is needed, builds it, and installs `spinel`, `spin`, and `spinel-doctor` under `tmp/.toolchain`. Both directories are ignored by git and removed by `make toolchain-clean`; `SPINEL_SRC` and `PREFIX` override them. They are hidden because `spin` treats every visible directory under the repository as project source and skips hidden ones (`docs/spinel-notes.md`, Toolchain). The Makefile exports `PATH` with `tmp/.toolchain/bin` first, so every target finds the toolchain. A clone needs a C compiler, `make`, `git`, and `curl`.
- Project tool: `spin`, which ships with Spinel. It owns the manifest, dependency resolution, multi-file builds, test runs, packaging, and installation. The repository's `Makefile` is only a map: every target calls `spin`, `spinel`, OpenSpec, or a script under `tools/`.
- Development loop: `spin build` compiles every `bin/*.rb` into `build/bin/`, `spin run carat -- FILE` builds and runs the editor, and `make test` compiles every `test/*.rb` into one test runner with `spinel` and runs each test from it.
- Tests are Spinel programs too. Each test is judged by its exit status and by comparing its output (standard output and error together) with a committed `test/<name>.rb.expected` snapshot; `tools/run_tests.sh` does it for the tests of the one compiled test runner (section 10), and a test without a snapshot fails there. Every `make` target also puts `tools/noruby` first on its `PATH`, whose `ruby` refuses to run and exits 127, so `spin test`, which compares a program without a snapshot against `ruby`, fails with that refusal instead of reaching a CRuby on the machine; `make no-cruby` proves it. `--regen`, which runs the test under CRuby, is not used; `make snapshots` rebuilds the test runner with Spinel and rewrites every snapshot from its output, and the diff is reviewed before committing.
- One codebase, one runtime. Code that Spinel cannot compile is a bug and fails `spin build`.

### 2.1 Spinel rules for all production code

These come from Spinel's limitations document and from the notes gathered while building Carat; `docs/spinel-notes.md` holds each one with its reason, its symptom, and what enforces it, and is binding with this section. They are enforced by the compiler, by the `lint` test program (section 10), and by `spinel-doctor`.

- Standard library only, and only the parts Spinel bundles; no gems, no `json` library (Carat ships `Carat::Json`, section 5.4), no `minitest` (tests use `Carat::Testing`).
- No `IO.popen`, which the compiler refuses: `Process.spawn` with `IO.pipe`, or `Open3.capture2` and `capture3`. No `eval`, `method_missing`, computed `send`, `define_method` under a runtime condition, or computed instance variable or constant access. No custom `hash` or `eql?` on hash keys, and no arrays as keys.
- String literals are frozen; line arrays hold only strings. Every instance variable is assigned in `initialize`. `require_relative` is inlined, so the require graph is the module graph. Only UTF-8 and binary encodings exist.
- `STDIN.raw { }` holds a single call; signal handlers set a flag only, and `SIGINT` and `SIGTERM` are trapped before the first thread. Threads, checked at 13ec4862, run in parallel with no global lock on an M:N scheduler with work stealing and preemption, and share state only through `Mutex` or `Queue`; the editor core starts none, its waiting work running as fibers on the fiber runner of the async port.
- Immutable values are `Data` subclasses and mutable records `Struct` subclasses with `keyword_init: true`, in the subclass form and built with keywords (the notes' Records); behavior classes are plain classes.
- Every method and attribute carries an inline RBS signature in Spinel's comment form, trusted unverified; methods take required parameters only (the notes' Signatures and inference).

## 3. Clean Architecture layers

```
            +------------------------------------------------------+
            |  Frameworks and drivers                               |
            |  AnsiTerminal  DiskFiles  ProcessRunner  Signals      |
            |  MainLoop  bin/carat  Spinel build                    |
            |   +----------------------------------------------+   |
            |   |  Interface adapters                           |   |
            |   |  InputController  Presenters (Frame, Screen)  |   |
            |   |  RcConfigGateway  JsonRpcLanguageGateway      |   |
            |   |   +--------------------------------------+   |   |
            |   |   |  Use cases                            |   |   |
            |   |   |  HandleKey  Move  Operate  ExecuteEx  |   |   |
            |   |   |  UndoStep  FindMatch  OpenFile        |   |   |
            |   |   |  SplitWindow  ShowCompletion  ...     |   |   |
            |   |   |   +------------------------------+   |   |   |
            |   |   |   |  Entities                     |   |   |   |
            |   |   |   |  Buffer  Range  Cursor        |   |   |   |
            |   |   |   |  Selection  Registers  Window |   |   |   |
            |   |   |   |  UndoTree  Keymap  Command    |   |   |   |
            |   |   |   |  Options  Motions  Layout     |   |   |   |
            |   |   |   +------------------------------+   |   |   |
            |   |   +--------------------------------------+   |   |
            |   +----------------------------------------------+   |
            +------------------------------------------------------+
```

The dependency rule: source code dependencies point inward only. Entities know nothing outside themselves. Use cases know entities and the port interfaces they need, never an adapter. Adapters implement ports and translate between the outside world and use case inputs and outputs. Drivers are the only place that names a concrete terminal, file system, process, or thread.

Crossing a boundary uses plain values: integers, strings, symbols, arrays, and small immutable value objects. No layer hands another a live object from a lower layer that it would have to understand.

The async port (`AsyncPort`, section 8.4) is the one way work that waits starts: a use case or a plugin submits a task, may cancel it, and has its result applied on the editor thread. A task never makes a blocking call directly.

Module namespaces follow the layers exactly:

| Layer | Namespace | Directory |
| --- | --- | --- |
| Entities | `Carat::Domain` | `carat/domain/` |
| Use cases | `Carat::UseCases` | `carat/use_cases/` |
| Ports | `Carat::Ports` | `carat/ports/` |
| Interface adapters | `Carat::Adapters` | `carat/adapters/` |
| Frameworks and drivers | `Carat::Drivers` | `carat/drivers/` |
| Test doubles, at the edge beside the drivers | `Carat::Doubles` | `carat/doubles/` |

The plugin API, `Carat::PluginApi` in `carat/plugin_api.rb`, is not a layer of its own: it sits in the innermost ring beside the entities, requires nothing, names no layer, and may be named from every layer (section 9.1). Feature subdirectories of a layer, such as `use_cases/windows/`, group files and add no namespace; a compiled plugin's directory `carat/plugins/<name>/` is `Carat::Plugins::<Name>`.

The `lint` test program (section 10) enforces the dependency rule twice: a file requires only files of its own rank or a lower one, and a line of code names (`Domain::`, `Ports::`, `UseCases::`, `Adapters::`, `Doubles::`, `Drivers::`, `Plugins::`) only such layers, strings and comments aside. The ranks are the entities and the plugin API 0, ports 1, use cases 2, adapters 3, and the doubles and drivers 4, which never name each other.

## 4. Entities

Pure Ruby objects with no I/O. They hold the editor's state and the rules of modal editing.

- `Buffer`: the text of one file as an array of line strings without newlines, plus `path` and `line_ending`, a `Struct` record. All edits go through five primitives: `insert(pos, text)`, `delete(range)`, `replace(range, text)`, `set_lines(from, to, lines)`, and `reload(lines)`, which replaces the whole text and leaves the buffer unmodified. Each primitive ends in one private splice (section 4.1) that counts one change in `changes`, which the plugin host reads, and hands a `ChangeRecord` to the open `Transaction`. `modified` is derived: the change counter differs from the counter at the last load, reload, or save. Every buffer has an integer `id` the buffer list gives it when it first enters the list. A scratch buffer, one a plugin owns, carries the plugin name in `owner`, a `title` shown in place of the path, and a `keymap` of its own; every buffer carries its `sign_layers`, one `SignLayer` per plugin in priority order with one mark per line that the splice moves with inserted and deleted lines, and, while it is listed, the editor's `BufferFeed`, where its renames and closed transactions are recorded for the plugin host. It carries its `filetype`, detected by `Filetype` when the buffer is made and when it is renamed, its `syntax`, the name that chooses the tokenizer (set with the filetype, changed alone by `:set syntax`), and its `SyntaxCache`, which every splice moves with the rows.
- `Position`: a `(row, col)` pair in code point columns, a `Data` value. Display width is a presenter concern.
- `Range`: two positions plus a kind: `charwise`, `linewise`, or `blockwise`, and an inclusive flag, a `Data` value. Every operator receives a `Range`.
- `Cursor`: the current position plus `want_col`, the column aimed for when moving vertically through shorter lines, as Vim's `curswant`, a `Struct` record.
- `Selection`: anchor and head of a visual selection with its kind (charwise, linewise, or blockwise) and whether `$` made a block reach every row's end, a `Data` value. It resolves to a charwise `Range` that includes the line break when its end rests on the end of a line, a linewise `Range`, a `Span` of code point columns per row, or a `Block` of display columns, so a block over tabs and wide characters is measured as it is drawn. The window owns the anchor (the cursor is the other end, the mode the kind) and the last selection it left, which `gv` restores; `BlockInsert` records the repetition a blockwise `I`, `A`, or `c` owes when insert mode is left.
- `BufferFeed` and `BufferNotice`: the one sink of buffer events, owned by the `BufferList`, which also carries the time of the command being run and `undolevels` to the buffers that close transactions: the list records a buffer opening and closing, a buffer its renames and its closed transactions with their row span, each with its cause, the plugin whose call was running (`""` for the editor), which the plugin host turns into events. The feed reports every closed transaction to the `TabList`, which keeps the cursors of the windows showing that buffer inside the text from the first changed row on, so the change records drive cursor clamping for every edit.
- `PathPolicy` and `PathInfo`: the rules a path or a name given for a file operation obeys without touching the disk (containment in a root, a usable name), and what the file port says about a path.
- `ChangeRecord`: what one primitive changed, a `Data` value: the buffer's id, the first row, the lines removed, and the lines inserted, sharing the line strings with the buffer, which is sound because lines are never mutated in place. A record whose removed rows lie inside the rows the record before it inserted is merged into that one, so typing on one line keeps one record per undo state.
- `LineSplice`: the function that changes a line array in place without copying the rest of it (section 4.1); per-line integer arrays, the sign marks and the syntax end states, use its sibling `shift_marks`.
- `Filetype`: the filetype of a path (extensions such as `.rb`, `.rake`, `.gemspec`, `.ru`, whole names such as `Gemfile`, `Rakefile`, `config.ru`) or, when the name says nothing, of a `#!` first line naming the interpreter directly or through `env`; `""` for none.
- `Highlight`: the group ids a frame cell carries: 69 UI groups with Neovim's names (`Normal`, `LineNr`, ... `NormalFloat`, ...), from `SYNTAX_FIRST` thirty syntax groups (`Comment`, ...), from `ICON_FIRST` thirteen file-icon groups (`DevIconRb`, ...), and from `MARKUP_FIRST` six markup groups (`@markup.heading`, ...), `NAMES` by id; a plugin token carries any but a UI group; ids repeat on the cursor-line, float, and sidebar layers. Integers, so a frame is three arrays.
- `Theme`, `Themes`, and `ColorDepth`: a theme gives each group a 24-bit foreground and background, a 256-color index for each where the palette gives one, a foreground and background among the 16 basic colors given by hand, and attribute bits (bold, italic, underline, reverse) at full color and at 16 colors, a `Data` value of integer arrays by group id. `Themes` holds the palettes `carat-dark` (the default), `carat-light`, `one_dark`, `one_light`, `dark_plus`, and `light_plus` as colors per role, and one table naming each group's roles, so every palette reaches every group; it builds the theme of the `option.theme` palette for the `option.background` choice, the terminal's background or the palette's. They are Ruby rather than configuration lines because they are not key bindings and the configuration only names one until user themes arrive. `ColorDepth.detect(colorterm, term)` decides truecolor, 256, or 16 colors from the environment the terminal driver reads.
- `SyntaxLine`, `SyntaxTable`, and `SyntaxCache`: what a tokenizer said about a buffer (section 4.2). A syntax line is one line's tokens for one start state, flat (start column, length, group id) triples in code point columns, with its end state; the table holds them by the identity of the line string, a sibling of `IdentityTable`; the cache, one per buffer, holds the end state of every row reached so far and two generations of tables for the visible lines.
- `Transaction` and `UndoTree`: a transaction groups the change records of one command with the cursor before and after (the cursor before is moved to where an operator starts, as Vim records it at the first change) and the cause of its records, a `Struct` record; its span merges the records into one row range over the text before it, and a history transaction, the one an undo or a redo runs in, is seen by observers but kept as no state. Insert mode continues the transaction of the command that entered it and closes it on `Esc`, or on an arrow key, which starts the next. The undo tree, one per buffer and a `Struct` record, keeps every closed transaction of a file buffer as a state numbered in time order, made on the state the text showed then, so branches stay reachable and `u`, `Ctrl-R`, `g-`, `g+`, `:undo N`, `:earlier`, and `:later` behave like Vim. It is a flat table of integer arrays indexed by state number (parent, redo head, child count, depth, write number, time) with the transactions behind a typed accessor, the root standing for the text before the oldest state kept; `undolevels` trims the oldest states, merging one on the way to the current state into the root and dropping any other with its branch. It tracks the state of the last write, so undo back to it clears the modified flag, and the line `U` restores.
- `Registers`: named `a` to `z` with uppercase append, numbered `0` to `9` with shifting, the small delete register `-`, unnamed, black hole, and the read-only `%`, `:`, and `.` (and `/`, empty until search). Writes are named by what made them, a yank or a delete, and follow Neovim's `op_yank` and `op_delete`. Each entry stores text and a kind, charwise, linewise, or blockwise, so a linewise yank pastes as lines and a block yank as a block.
- `LastChange`: the last change the dot command repeats, a `Struct` record: its `Command`, the size of the visual selection it acted on, and the steps of its insert session (typed text and insert actions), with the text of the session for the `.` register.
- `Marks` (planned): per-buffer lowercase, global uppercase, and the automatic `'`, `.`, `^`, `[`, `]`, `<`, `>`, adjusted on line insert and delete.
- `Options`: typed options by Vim name, a `Struct` record: `number`, `relativenumber`, `tabstop`, `shiftwidth`, `expandtab`, `autoindent`, `ignorecase`, `smartcase`, `hlsearch`, `incsearch`, `cursorline`, `list`, `listchars`, `hidden`, `wrap`, `scroll`, `scrolloff`, `timeoutlen`, `clipboard`, `undolevels`, `showtabline`, plus Carat's own `keyhints_delay`, three slot sizes, `breadcrumbs`, `indentguides`, `jumptab`, `winborder`, and `icons`, the set `Icons` serves plugins by name (Nerd Font glyphs one cell to `DisplayWidth`).
- `Key`: an integer code. Printable code points are themselves, control characters are their byte, special keys (arrows, function keys, Home, End, Delete, Page Up and Down) are codes above the Unicode range, and Alt is a flag bit. `KeyNotation` converts between codes and the Vim spelling used in the configuration files: `<CR>`, `<Esc>`, `<C-w>`, `<A-x>`, `<leader>`, `<Up>`, `<F5>`.
- `Mode`: `normal`, `insert`, `replace`, `visual`, `visual_line`, `visual_block`, `operator_pending`, `cmdline`, and `completion`, the completion popup's keymap layer.
- `Keymap`: one trie per mode from key sequences to action names, built from keymap lines (section 7); the keymap and its `KeymapNode` are `Struct` records. When a prefix waits for its next key and when `timeoutlen` resolves it is the `keymap-config` spec.
- `Command`: the value the parser produces: register, count, operator, motion or text object, and the keys that formed it for the dot register.
- `CommandGrammar`: the state machine over keys that implements

  ```
  [register] [count] operator [count] (motion | text-object)
  [register] [count] action
  ```

  Counts multiply. A doubled operator (`dd`, `yy`, `cc`, `>>`) is linewise over `count` lines. The grammar produces a `Command` and never touches a buffer. It knows no action name: `HandleKey` hands it each action with the kind its handler declares in the action table (section 6), a motion, a find motion, an operator, a text object, the register prefix, an action reading a character, or a plain action.
- `Motions` and `TextObjects`: pure functions from `(state, count)` to a `Range`. Left-right (`h l 0 ^ $ f F t T ; ,`), up-down (`j k G gg + - _`), word (`w W b B e E ge gE`), object (`( ) { }`), search (`n N * #`), marks (`'x` and backtick), screen (`H M L`); text objects `iw aw iW aW is as ip ap` and the pair objects for brackets, quotes, and tags. One implementation serves both cursor movement and operator ranges.
- `Operators`: `d c y p P > < = ~ g~ gu gU gc gq J r x s S C D Y`, each a function from a `Range` to buffer primitives inside one transaction. `c` ends by requesting insert mode so the dot register can replay typed text.
- `ExCommand`, `ExGrammar`, and `ExName`: a parsed command line as `range`, `name`, `bang`, `args`. Addresses are `.`, `$`, `%`, a number, a mark, a pattern, or arithmetic on those, joined by `,` or `;`. A command's name is an `ExName` in Vim's `name[suffix]` notation, whose `match?` accepts every spelling from the abbreviation to the full name (`w`, `wr`, `write`); the use case layer's ex table resolves a typed name with it, for core and plugin commands alike.
- `Window`, `Layout`, `TabPage`: a window is a viewport over a buffer, a `Struct` record: a stable `id` from the `TabList`, never reused, its cursor, scroll offsets, its last rectangle, fixed width and height flags (slots), its visual anchor and last selection, its jump list, alternate buffer, and folds, copied by a new window. A layout is the tree of splits of one tab page, kept as a flat table of `LayoutNode` records addressed by integer ids (leaf, column of stacked children, row of side-by-side children), with `split`, `close`, `neighbour`, `equalize`, and `arrange`, which assigns every window its rectangle inside an area; the flat table keeps walks over integers under Spinel. A tab page holds one layout, its current window, the previously used one, and three `Slot`s (the `layout-slots` spec).
- `Frame` and `Cell`: the view model. A frame is a `Struct` record holding a grid of cells in three flat `Array[Integer]` arrays indexed `row * cols + col` (code point, display width, highlight group id), plus the cursor position and shape, and what the screen presenter needs to send only changes: a dirty flag per row, the row of the previous frame each row's content comes from after a scroll, the scrolls, and the serials of the frame and of the frame it was diffed against. It is an entity because presenters and tests both reason about it, and it contains no terminal knowledge. Integer arrays keep every cell read unboxed under Spinel, which applies no `Array[Array[T]]` pin. `Cell` is a value view of one cell that `Frame#cell` builds on demand for tests.
- `DecodedLine` and `LineCache`: a line decoded once into its code points and the display column where each starts (tabs, `^X`, `<xx>`, and `<xxxx>` markers, and wide characters included), and the cache of the decoded lines of the visible rows of every window, keyed by the identity of the line string, which is sound because lines are never mutated in place. Two generations bound it to what is on the screen: a line no frame fetched since the last turn is dropped at the next. `Utf8` decodes a character by walking bytes, so nothing on the paint path or in `DisplayWidth` slices one-character strings.
- `BufferList`: the listed buffers in order, the ids it gives them, the buffer feed, and the keep or release policy, a `Struct` record built over the tab list: a file buffer stays in the list, hidden when no window shows it, until `:bd` removes it, and a scratch buffer leaves as soon as no window shows it. Showing a buffer in a window (`load`) remembers the cursor of the buffer left and restores the one of the buffer shown, `enter` first adding the position left to the window's jump list, and a file opened over the unnamed empty buffer takes its number, as Neovim reuses it.
- `TabList`: the tab pages, the current and last accessed ones, the alternate tab rule of Neovim's `alt_tabpage` when one closes, the window ids, and cursor clamping, a `Struct` record.
- `InputState`: the keys the keymap is waiting on and the `CommandGrammar` with what it has taken, a `Struct` record `HandleKey` owns; the presenter reads it for the pending-keys display.
- `LastFind`: the last `f`, `F`, `t`, or `T`, which `;` and `,` repeat, a `Struct` record `Move` and `Operate` share.
- `PluginUi`: the plugins' status bar segments and the prompt one of them opened on the command line, the plugin host's own state, a `Struct` record the presenter draws.
- `EditorState`: the current view the use cases and the presenter share, a thin `Struct` record aggregating the tab list, mode, options, command line, message, quit flag, the pending blockwise insert, and the screen size; the current window, its buffer, its cursor, and its visual selection are reached through the current tab page. Everything else is in the focused records above, each handed by the composition root to the use cases that need it; the buffer list is not part of the aggregate, so a use case that lists, releases, or finds buffers receives it.

### 4.1 The edit path

Every change to a buffer's text passes through one place, so undo, highlighting, plugin events, and language services can all follow it.

- The line array is changed only inside `Buffer`. Its primitives compute the new lines of the rows they touch and call one private `splice(from, to, lines)`, which clamps the rows, keeps at least one line, applies `LineSplice.apply`, increments `changes`, and records a `ChangeRecord`. The `lint` test refuses an assignment to `lines`, or a mutating call on it, anywhere else, tests included.
- `LineSplice.apply` overwrites the rows both sides have in common and makes up the difference with one `insert` or `delete_at` per line up to eight lines, and with one pass that moves the tail above that, the faster choice measured on Spinel. A slice assignment that changes the length copies the whole tail into a new array under Spinel, so it is not used; no edit allocates in proportion to the buffer.
- Records are grouped into transactions in three places: the dispatcher opens one on the current buffer around every command it runs and closes it afterwards, unless the command left insert mode open on that buffer; `LeaveInsert` closes that insert session; and the plugin host opens one around an edit request or a scratch refresh. Opening when one is already open joins it, so a plugin edit made from a key belongs to that key's transaction. A primitive called outside any transaction is a transaction of its own, and a transaction without records is dropped.
- A closed transaction is kept as the buffer's `last_transaction`, counted in `closed_count`, and, unless it is a history transaction or the buffer a plugin's scratch buffer, pushed into the buffer's `UndoTree` with the time and `undolevels` from the feed; its span goes to the buffer feed as a change notice, from which the plugin host makes `buffer_change`. Undo and redo apply a state's records backwards or forwards through the same splice, inside a history transaction, so the render, cursor clamping, signs, and plugins follow them like any edit. The sign layers of a buffer are moved by every splice through `LineSplice.shift_marks`, the integer sibling of `LineSplice.apply`, which keeps the marks of the rows both sides have in common.

### 4.2 The syntax path

Highlighting follows the edit path. A tokenizer, which a plugin provides per filetype (section 9.1), takes one line and its start state, an integer, and gives the tokens and the end state. The `SyntaxCache` of a buffer keeps `ends`, the end state of every row reached so far (its length is the frontier), and `valid`, the rows whose end states are known to be right. Every splice calls `shift`, which moves `ends` with the rows through `LineSplice.shift_marks`, marks the inserted rows unknown, lowers `valid` to the first changed row, and extends `dirty_to` past the last one; an edit that reaches the frontier cuts it there. Advancing the row at `valid` stores its new end state; when it equals the state stored before for a row at or after the last change, every row up to the frontier is consistent again and `valid` jumps there, so an edit is re-tokenized only until the state settles. Undo and redo go through the same splice. Only the rows a window shows and those above them are tokenized: opening a file tokenizes one screen, and a jump down tokenizes from the last known row once. The tokens of the visible lines are kept by line identity in two generations turned once per frame, like the line cache, so a cursor move or a redraw tokenizes nothing.

## 5. Use cases

Each use case is one class, named by a verb phrase, for one operation: its one public instance method is `call`, which takes the state and the operation's inputs and returns a response value, an `Outcome` for everything a key or an ex command runs. Everything else in it is private, its constants listed in `private_constant`; `lint` checks the one public method (readers aside, outside the exemptions below, none public under `READERLESS_DIRS`), the private constants, and that no other file reads `UseCase::CONSTANT`, a run-time check in Spinel (`docs/spinel-notes.md`). The golden use case, the handlers, and their wiring are `docs/examples.md`. A constant several use cases or handlers need lives in the domain (`Domain::Messages` for messages such as `E36` and `E37`, `Domain::OperatorKind` for the five operator names). Use cases receive their ports and collaborators through the constructor, as required keyword arguments built once in the composition root. They are the only layer that orchestrates entities and the core's only caller of ports; adapters drive the ports they wrap (section 8). The core reaches them through two input ports, the action handlers and the ex handlers, and reports through one output port, the `Outcome` the `Reporting` concern shows (section 6).

Four rules shape the classes. Each real operation with its own inputs is a use case of its own (`u` is `UndoStep`, `:undo N` is `UndoToState`). Variants of one operation go through the one `call` as an argument: a symbol or a flag when the variant is a name (`Quit#call(state, way)` with `:quit`, `:force`, or `:written`; `EraseCharacter#call(state, forward)`), a small `Data` request when it carries a count (`FocusWindow` takes a `FocusRequest`, `SwitchTab` a `TabRequest`). A handler that only forwarded to a stateless use case nothing else called holds the operation itself (`InsertModeHandler` enters insert mode, `WindowHandler` equalizes). Logic several use cases share moves into the domain (`UndoTree#undo_path` and `#redo_path`, `SelectionCut`, `Selection#lines_or_block` and `#numbered_delete?`, `Block#reaching_rows`, `BufferList#close_window` and `#close_tab`, `EditorState#clamp_col`), unless it needs a port: then it stays a use case the others call (`WalkHistory` reads the clock, `ProbePath` the file port, `SaveFile` writes for `SaveAll`). The handlers and their bases, the action and ex tables, `CommandRunner`, `Outcome`, records such as the requests, and concerns are not use cases and keep their shape; the plugin host under `use_cases/plugins/` is host infrastructure (section 5.3).

### 5.1 Editing

- `HandleKey`: the central use case. Feeds a key through the current mode's keymap and the grammar, with each action's kind from the action table; when a `Command` completes, dispatches it. Returns what changed so the presenter can redraw only what is needed.
- `Dispatcher`: runs a completed command inside a transaction on the current buffer: it finds the handler of the pending operator, or of the action, in the action table, runs it, and reports its outcome. It knows no action name.
- `Move`, `Operate`, `ReplaceChars`, `ToggleCase`, `PutRegister`, `JoinLines`: the normal mode operations behind the actions the keymap names; the standalone `x s S C D Y` are `Operate` over a fixed operand their handler builds.
- `InsertText`, `BreakLine`, `EraseCharacter`, `InsertTab`, `LeaveInsert`: typed text, Enter, Backspace and Delete, Tab, and leaving insert mode with the block repeat; entering insert mode at `i a I A o O` is `InsertModeHandler`'s.
- `EnterCommandLine`, `EditCommandLine`, `EraseCommandLine`, `CancelCommandLine`, `ExecuteCommandLine`: `:`, typed text, Backspace (which cancels on an empty line), Escape, and Enter, which runs the line through the `CommandRunner` or hands it to a plugin's prompt.
- `UndoStep`, `RedoStep`, `UndoToState`, `TravelHistory`, `RestoreLine`, `ListUndo`, `WalkHistory`, and `RepeatLast`: `u`, `Ctrl-R` and `:redo`, `:undo N`, `g-`, `g+`, `:earlier`, and `:later` each build a path through the buffer's undo tree and hand it to `WalkHistory`, which replays it inside a history transaction with Neovim's cursor rule and messages (the `undo-history` spec); `U` is `RestoreLine` and `:undolist` is `ListUndo`. `RepeatLast` runs the last change again for `.`, its handler, insert steps, and visual region rebuilt from `LastChange`. The dispatcher records the last change: a command of a handler that declares itself a change (`ActionHandler#repeat`) that changed the text or entered insert mode.
- `StartVisual`, `ReselectVisual`, `ExtendVisual`, `SwapVisualEnds`, and the selection operations `DeleteSelection`, `YankSelection`, `ChangeSelection`, `ShiftSelection`, `JoinSelection`, `RecaseSelection`, `CommentSelection`, `InsertAtSelection`, `PutOverSelection`: entering, switching, and leaving the visual modes and `gv`; the text objects, `o`, and `O` on a selection; and every operator on the selection, with the uppercase keys as a shape or a flag of its call. Visual keys go through the same keymap and `CommandGrammar` as normal keys, with operators completing at once on the selection, and every operator leaves visual mode first so the window keeps the selection for `gv`; `Escape` leaves through `NormalModeHandler`.
- `ShowCompletion`, `ShowCompletionDocs`, `SelectCompletion`, `AcceptCompletion`, `CloseCompletion`, `CompleteWord`: the popup over `CompletionPort` or buffer words and its docs (the `completion` spec); `K` is in 5.3.
- `OpenSearchPrompt`, `PreviewSearch`, `FindMatch`, `JumpToMatch`, `SubstituteLines`, `GlobalCommand`, `DeleteLines`: the `/` and `?` prompt, `incsearch`, pattern work, `:s`, `:g`, and `:d`; `Domain::VimPattern` translates Vim's patterns for Spinel's engine. `RecallHistory` is `<Up>` and `<Down>` on the command line.

### 5.2 Files and ex commands

- `OpenFile`, `SaveFile`, `SaveAll`, `Quit`, `QuitAll`: through `FilePort`, with the Vim error codes `E37`, `E212`, `E492` as response values. `SaveAll` calls `SaveFile` per modified buffer.
- `ProbePath`, `MakePath`, `RenamePath`, `DeletePath`: the file operations inside a root that the plugins request, with every check; `ProbePath`, built once by the assembly, is the one place a use case asks the port about a path, `OpenFile`'s refusals included, but for `ResolveInside`'s `real_path` of the root and an entry's directory, so no create, rename, or delete goes through a link out of the root.
- `ExecuteEx` (`use_cases/ex/`): parses a command line with `ExGrammar` and runs the first handler of the ex table, in registration order, whose name matches the typed one, `E492` when none does. It implements `CommandRunner`, the interface the command line and the plugin host's `run_ex` request depend on; the plugin host receives the runner already built; the ex table is filled after it. Each feature registers its ex handlers there: files (`e w wq x q qa wa`), buffers, windows, and tabs (`ls b bn bp bd sp vs new only close tab*`), editing (`s & g v d m co t j > < normal p noh`), `normal` feeding its keys to `HandleKey`, which `EditorAssembly` builds before the ex commands are registered, `registers display` and a bare line number, history (`undo redo undolist earlier later`), `syntax`, `set`, `messages`, `LspStart LspRestart`; `sort marks jumps setlocal saveas` are planned.

### 5.3 Windows and services

- `SplitWindow`, `OpenSideWindow`, `ToggleSlot`, `CloseWindow`, `CloseOtherWindows`, `FocusWindow`, `OpenTab`, `CloseTab`, `CloseOtherTabs`, `SwitchTab`, `ScrollWindow` (`<C-f>`, `zt`, and the rest); `WindowHandler` equalizes the sizes itself, and removing a window or a tab page is `BufferList#close_window` and `#close_tab`, which `Quit` applies for the `:q` rule: close the window when another exists anywhere, else end the editor unless a listed buffer is modified.
- `ArrangeView`: lays out the current tab page for the screen size in the state (the buffer tabs, message, slot header, and winbar rows reserved) and scrolls every window to its cursor, vertically with `scrolloff` and horizontally to the cursor's display column from the line cache. `HandleKey` runs it after every key it takes from its queue and after the plugins observe the state, the assembly after opening a file and before every render, so the geometry the use cases read (`Layout#split`, `neighbour`, `H M L`) is always the next frame's.
- `RequestReferences`, `Rename`, `FormatBuffer` (planned): each talks to `LanguageServicePort`, completion to `CompletionPort`. A port reporting no service yields an empty response and a message, never an error.
- `RequestHover` (`K`), `ShowHover`, `FollowHover`, `PinHover`, `RequestSignature`, `ShowSignature`, `FollowSignature` (`use_cases/docs/`), `RequestDefinition` and `ShowDefinition` (`use_cases/definitions/`, map): no port: `EditorAssembly` shares each ask's `Domain::*Request` with `JsonRpcLanguageGateway`, which sends each ask and reads its answer when idle; `Show*` floats it, `Follow*` closes it off its anchor, `PinHover` splits it.
- `ShowKeyHints`, `HideKeyHints`, `OpenPalette`, `FollowPalette` (`use_cases/discovery/`): the key hints a waiting prefix floats after `keyhints_delay` and the command palette (the `key-hints` and `command-palette` specs).
- `HighlightView` (`use_cases/syntax/`): run before every render after `ArrangeView`, it brings the syntax cache of every buffer shown in the current tab page up to date for its window (section 4.2): it finds the plugin that tokenizes the buffer's syntax, drops the cache when there is none or syntax is off, advances the end states to the last visible row, tokenizing rows above the window for their end states only, and gives every visible row its tokens. A plugin whose tokenizer raises is disabled, its buffer drawn plain or by the next plugin declaring the syntax.
- `PluginHost`: the plugin host of section 9, a facade over small classes under `use_cases/plugins/`: `PluginRegistry` (registration with every rule, activation, refusals, the depth of nested plugin calls and their cause, and disabling with cleanup), `PluginEntries`, `PluginRouter` (actions, ex commands, prompt answers), `PluginEvents` (the queue, the rounds, and the comparison after each key), `PluginSyntax` (the plugin that tokenizes a syntax and the guarded call per line, with a reused text copy and token array and validated token copies), and four request families, `BufferRequests`, `WindowRequests`, `FileRequests`, and `UiRequests`. Every call into a plugin goes through the `Guarded` concern. Each plugin gets a `PluginLink`, its own `PluginApi::Host`, which refuses a disabled plugin's requests and forwards the rest with the plugin's name. The window and file requests delegate to the core use cases: a side window is `OpenSideWindow`, files open through `OpenFile`, `SplitWindow`, and `OpenTab`, and stating, creating, renaming, and deleting go through `ProbePath`, `MakePath`, `RenamePath`, and `DeletePath`. The request families and `PluginLink` are the adapter of `PluginApi::Host`, one method per request by design. The registry, entries, events, router, and tokenizer part are host infrastructure, not use cases, to move with the host to `adapters/plugins/` behind a port (`docs/backlog/`); until then the lint's one-call rule skips `use_cases/plugins/`.
- Concerns: a module under `<layer>/concerns/`, included in its layer or an outer one, such as `Guarded` and `Reporting`: behavior only, its readers listed at its top, no instance variables, constructor, collaborators, `extend`, `included` hook, or `define_method`, its methods `# @rbs skip` (a mixed-in signature is not applied), as `lint` enforces. Hot paths keep explicit methods.

### 5.4 Shared library inside the inner layers

- `Carat::Json`: a recursive-descent JSON reader and a writer, about five hundred lines, no dependencies, kept for the JSON-RPC gateways of the language services and process plugins; the configuration is not JSON (section 7). It lives with the entities because both use cases and adapters need it and it has no I/O.

## 6. Ports

Input ports are how the core reaches the use cases. `ActionHandler` (`use_cases/actions/`) has a `kind` and `call(state, command)`; `ExHandler` (`use_cases/ex/`) carries its `ExName` and has `call(state, ex_command)`; both raise `NotImplementedError` in the base class and return an `Outcome` in every subclass. Each feature has one handler class, whose instances hold the variant they run, and a `register(table, ...)` class method that takes the feature's use cases as keyword arguments and registers its names: in the `ActionTable` by action name, with one namespace handler for `plugin.`, and in the `ExTable` in order of precedence, the core commands before the plugin commands, each with its palette description. A table keeps its handlers as `Array[untyped]` behind a `find` declared to return the base class, so the call through it stays typed; handlers are never kept in a literal array, which Spinel cannot resolve. The dispatcher and the ex runner depend only on their table, and the action table's names are what a configuration binding may name besides the plugins' actions.

The output port is the `Outcome` (`ok` and `message`) every handler returns; the `Reporting` concern's `report` is the one place it reaches the message row, after the command. `CommandRunner` (`use_cases/ex/command_runner.rb`) is the input port for a whole command line, `call(state, text)` returning an `Outcome`, which `ExecuteEx` implements.

Ports to the outside are the interfaces use cases depend on. Each is a Ruby class with methods that raise `NotImplementedError`, so Spinel sees one concrete method table per port. Three bases answer a failure value instead, for Spinel f34005bf (`docs/spinel-notes.md`, Known miscompilations): `FilePort#stat` answers `PathInfo.missing`, `PluginApi::Host#stat` a missing `FileInfo`, and `Host#icon` a failed `TextResponse`. `lint` checks this table against `carat/ports/`, method by method.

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

## 8. Interface adapters and drivers

### 8.1 Input

- `InputController`: owns the key-to-use-case path. It reads keys from `TerminalPort`, runs them through `HandleKey`, and hands the response to the presenter. It is where the `timeoutlen` wait for ambiguous prefixes is implemented, using `ClockPort`: a key `HandleKey` answers `:pending` gets the deadline, one it answers `:waiting` none.
- `KeyDecoder`: turns terminal bytes into `Key` codes, disambiguating a lone `Esc` from an escape sequence with a short timeout.

### 8.2 Output

Everything drawn looks as `docs/design.md` says.

- `FramePresenter`: draws the editor state into a `Frame`, reading it only; `ArrangeView` has already laid the windows out and `HighlightView` brought the syntax of the visible rows up to date. A row's text is painted in the groups of the tokens its buffer's syntax cache holds for it, and the record of what a row segment shows includes that entry by identity, so a row whose highlight changed without its line changing is repainted. It draws the buffer tabs in the top row (`TabBar`) from two file buffers or tab pages, one status bar on the row above the last (`StatusBar`, `laststatus=3`, segments in `docs/compatibility.md`), the command line or message area in the last row, and every window in its rectangle: text with line numbers and a one-cell sign column from the decoded lines of the line cache, the current window's selection in `Visual`, brackets in `MatchParen`, and, with `cursorline`, its cursor line on the cursor-line layer of groups (each group's id plus `Highlight::CURSOR_LINE_LAYER`, drawn over `CursorLine`'s background unless it has its own), file windows' indent guides (`IndentGuides`), documentation styles (`docs/codebase-map.md` area 17), separator rows and columns between windows, a message of several lines (`:registers`, `:undolist`) over the bottom rows with Neovim's hit-enter line, after which the next two frames repaint every window row, the cursor line's diagnostic, the completion menu, and the floats and notices (`FloatPainter`). The cursor is placed in the current window, or after the hit-enter line. Display width uses an East Asian width table; tabs expand to `tabstop`. It paints into whichever of two preallocated frames (new on resize) is not shown, then swaps them. Each frame keeps a record of what every window row segment shows (the line string by identity, the scroll, the gutter number and sign, the selected columns, the cursor's column, the layer, the guides, the pair), so a segment is painted only when what it shows differs from what that frame holds, and a row is marked dirty when it differs from the frame drawn before; the separators, both bars, and the message row are drawn each time without allocating and compared cell by cell. When a full-width window scrolls by fewer rows than its height, the frame records the scroll and where each row's content comes from.
- `ScreenPresenter`: emits only changed cells as ANSI bytes, each group in the colors of the `SgrTable` built from the theme, with cursor shape per mode (a block, a bar in insert mode, an underline in replace mode, the terminal's own shape restored on leaving), the alternate screen, and bracketed paste, one `write` per frame. It keeps the last frame it presented and its serial; for a frame drawn after that one it sends the frame's scrolls as scroll regions (`DECSTBM`, scroll up or down, reset) and compares only the dirty rows, each against the row the terminal shows there after the scrolls, writing the runs of changed cells (joined across gaps shorter than a cursor position, widened onto the first cell of a wide character). Any other frame is compared row by row against the last one, or drawn in full after the first frame, a resize, or a lost base.
- Tokenizers: line-oriented, incremental tokenizers carrying an integer state across lines so multi-line strings and comments work, one plugin per language (section 9.1), Ruby first in `carat/plugins/ruby/`; Markdown, JSON, and YAML follow as plugins. Tree-sitter is excluded because it needs a native extension.
- `SgrTable`: the SGR sequence of every highlight group and of each on the cursor-line layer, built per palette and background from the theme for the terminal's color depth: `38;2`/`48;2` for truecolor, `38;5`/`48;5` with the nearest color of the 256-color cube or gray ramp, or the theme's own 16-color values; the screen presenter looks a cell's sequence up by group id.

### 8.3 Gateways

- `RcConfigGateway`: reads the embedded defaults, then `~/.config/carat/caratrc` under `FilePort#home` and `.caratrc` under `FilePort#cwd` when a file is there, the project file untrusted, into one `Domain::Config` (section 7); a file that is not regular or holds more than 1 MiB, and a project file that is a link, also at the open, are reported and not read.
- `JsonRpcLanguageGateway`: speaks JSON-RPC over stdio to one server per language started through `ProcessPort`, only on idle reads: the lifecycle, the working directory's document notifications, the `lsp` slot, and the diagnostics display (`docs/codebase-map.md` area 17, with the limits on untrusted output). Use cases get plain values (`Diagnostic`), never JSON.

### 8.4 Drivers

- `AnsiTerminal`: raw mode through `io/console`, window size, byte reads with `readpartial` so no bytes hide in a stdio buffer that `IO.select` cannot see.
- `DiskFiles`, `MonotonicClock`.
- `ProcessRunner`: runs a language server by `Process.spawn` over `IO.pipe` pairs, stderr discarded, a reader and a writer thread per child so a stalled one never blocks; `stop` TERMs, KILLs after `STOP_SECONDS`, `Process.detach` reaping, `PIPE` trapped. A one-shot formatter will run through `Open3.capture3` with `stdin_data` (planned).
- `MainLoop`: the single editor thread. One iteration: compute the next timeout from pending key waits and the redraw deadline; `tick` the async port, which waits with `IO.select` on the terminal and the parked handles; handle every ready key, or poll the language services when none came; present if anything is dirty. It receives the `SignalPort`: a resize is a flag the `WINCH` handler sets, checked and acknowledged each iteration, and a terminate ends the loop.
- `AsyncPort` and `FiberRunner`: submit a task, cancel it, its result applied on the editor thread; every task has an owner and a label, and `running` lists the id, owner, label, and start time of each task that runs. `FiberRunner`, the first adapter, runs each task as a `Fiber` on the editor thread, which yields (`pass`), parks until a handle is readable (`wait_readable`, `read_all`, `read_within`), or sleeps; `tick(timeout)` resumes the ready fibers and due timers, then waits on `IO.select` on the parked handles and the terminal's input (or sleeps when none waits) for at most the timeout or the next timer, and `MainLoop` ticks it. Spinel has no fiber scheduler (`Fiber.scheduler` is always nil). A task never makes a blocking call directly; one that never yields stalls the editor thread, so `tick` times each step and `overrun` reports the longest past `OVERRUN_SECONDS` (50 ms). A thread adapter or a Ractor adapter may follow.
- Service threads, in `ProcessRunner`: the reader frames the child's stdout onto the `MessageQueuePort`; the only threads so far, sharing only the queues with the editor thread. At 13ec4862 they run in true parallelism on Spinel's M:N scheduler, with scheduler-aware sleep and blocking IO.
- `bin/carat.rb`: argument parsing, construction and installation of the signal driver, of the other drivers and the configuration gateway, the `EditorAssembly` over them, and `STDIN.raw { |io| loop.run }` as the single-call raw block. `EditorAssembly` is the composition root of the binary and the test harness: it reads the configuration from the `ConfigPort` once, builds every record and use case once and hands each by keyword to its holders, keeping a reader for each and a `WiringLedger` of what each readerless holder got, so a test checks every holder has the same object. A value the configuration leaves out falls back to Vim's default in the domain, never in the assembly.

## 9. Plugins

Everything beyond core modal editing is a plugin: the file explorer, the fuzzy finder, git signs, and later spell checking, snippets, or a test runner. Because a Spinel binary cannot load code at run time, there are two kinds of plugin with one API between them.

### 9.1 The plugin API

The API is a set of plain values and port methods in `carat/plugin_api.rb`, the innermost ring beside the entities: it requires nothing and names no layer, every layer may name it, and the host in the use case layer implements its requests. A plugin never touches an entity or a driver directly.

What a plugin can declare, in its manifest:

- `name`, `version`, and the API version it was written against.
- Actions: names in `plugin.<name>.<action>` form that keymaps may bind, each with a short description for `docs/actions.md`.
- Ex commands: names and abbreviations added to the ex registry after the core commands, recognized from the abbreviation to the full name, and routed back to the plugin.
- Default key bindings, as `keymap.<mode> <keys> <action>` lines of the configuration format (from API 2.0), applied below the configuration's bindings.
- The filetypes it tokenizes, by name (from API 1.3).
- Event subscriptions, by name: `buffer_open`, `buffer_change` (with the changed rows), `buffer_save`, `buffer_close`, `buffer_rename`, `cursor_move`, `mode_change`, `window_focus`, `idle`, `resize`, `quit`.
- Options it accepts, with types, and their defaults as `plugin.<name>.<option> <value>` lines of the configuration format (from API 2.0); the configuration's lines for the plugin are applied after them, and the plugin reads each value as text.

What a plugin can do, through its `PluginApi::Host` (one method per request; the plugin host and explorer changes delivered the requests marked with an asterisk, the rest arrive with the changes named here):

- Read a buffer: lines, cursor, path, modified flag (*); selection and marks come with a later change: the visual modes are in place, and the selection request is recorded in `docs/backlog/`.
- Edit a buffer: a list of `(range, text)` replacements validated as a whole and applied as one batch (*), which is one undo state, so the user undoes a plugin edit in one step.
- Move the cursor (*); set a selection, set a mark.
- Open a scratch buffer in a sidebar or panel slot (2.4), with its own keymap, given as keymap lines, bound to the plugin's actions, replace its lines, close it, focus a window, open a file in a window, in a split, or in a tab page (*); floats and their frame (*, 2.3, 2.6). The explorer is a scratch buffer, as in `oil`; the finder floats, as in `telescope`.
- Show a message, set a status bar segment with a priority (*, 2.2), place and clear signs (*); resolve a highlight group name to its id with `syntax_group` (*, from the syntax highlighting change); virtual text and highlights for a range come later (`docs/backlog/`).
- Tokenize the filetypes its manifest declares (*, from the syntax highlighting change): the host calls `tokenize(filetype, text, state, tokens)` per line with a copy of the text and the state at the start of the line, the plugin appends (start column, length, group id) triples to an integer array and returns the end state, a non-negative integer the host only compares and passes on, so no per-token object crosses the boundary. The call is guarded like every other.
- Ask for input on the command line with a prompt, the answer arriving through `on_input` (*); a live prompt reporting each change, with its own keymap, and `close_prompt` (*, 2.5).
- Read the working directory and the ids of the editing window and of its own scratch window; create, rename, and delete files and empty directories inside a root it names, validated by the host so a typed name cannot leave the root or overwrite an entry (*).
- Run an ex command string, list a directory, stat a path, look up an icon by name, read the plugin's own options (*); list the files below a root, read a file's first rows (*, 2.5), list the buffers and the recent files (*, 2.14).
- Run a program on the `PATH` without a shell and read its output (*, 2.7).

Every call is a request value in and a response value out, with no callbacks: the method's parameters are the request and its return the response (`Response`, `WindowResponse`, `TextResponse`, `BufferView`, or `FileInfo`), and every string crossing the boundary is a copy. Enumerations are strings, so every value has a JSON form. Buffers and windows are addressed by stable ids, 0 meaning the current one. Events are delivered as values too, after the key that caused them: the buffer events from the buffer feed (opens, closes, renames, and closed transactions with their rows) and from the write and the render, then `cursor_move`, `mode_change`, and `window_focus` by comparing the state with the state after the previous key (`idle` once the main loop has an idle tick). What a plugin call causes is queued and delivered after the outermost call, to every plugin but the one that caused it, in at most eight rounds. This shape is what lets one API serve both plugin kinds; the `plugin-protocol` change adds one table of requests, each a method name, its parameters, and its response type, from which the JSON-RPC gateway decodes and encodes.

### 9.2 Compiled plugins

A compiled plugin is a `spin` package that depends on `carat` and implements one class, a subclass of `PluginApi::Plugin`, with `manifest`, `activate(host)`, `deactivate`, `on_event(event)`, `on_action(name, context)`, and `on_command(command)`. It is listed in `spin.toml` under `[dependencies]` and in `config/plugins.caratrc` as a `plugin.<name> <path> <class>` line, from which `bin/carat-gen-config.rb` generates `carat/plugins/registry.rb` through `Domain::RegistrySource`: an explicit `require` and an explicit constructor call per plugin, in order, which the `config_sync` test renders again to catch a stale file. Spinel sees a fixed list; there is no reflection and no computed constant lookup. The built-in plugins live in `carat/plugins/` inside this repository and go through exactly the same registry, so the project exercises the API itself; `docs/plugins.md` is the guide.

Compiled plugins run on the editor thread and are as fast as the editor. They obey the Spinel rules of section 2.1 and the layer rule: a plugin may require only `carat/plugin_api.rb` and its own files, never the editor's entities, use cases, or drivers. The `lint` test checks this.

### 9.3 Process plugins

A process plugin is any executable started by a command the user's configuration names (never the project's, section 7). It speaks the Carat plugin protocol over stdio: JSON-RPC framed as in the Language Server Protocol, with the same message shapes as the API above, specified in docs/plugin-protocol.md, to be written. On start the plugin sends its manifest; the host registers it as it would a compiled plugin. Requests from the host carry an id and expect a response; events are notifications. The host does not wait on a plugin: a slow response leaves the editor responsive, and a plugin that exits is unregistered with a message.

Process plugins may be written in any language, CRuby included, so an author can prototype in CRuby with the full standard library and gems, then port to a compiled plugin for speed. The `JsonRpcLanguageGateway` and the service threads of `ProcessRunner` already carry the framing, the process handle, and the queue; the plugin gateway reuses them with a different message table.

### 9.4 Rules

- The editor must start, edit, save, and quit with every plugin disabled. Core editing never depends on a plugin.
- A plugin failure, anything it raises (`StandardError`, `ScriptError` such as `NotImplementedError`, or `SystemStackError`) in any call, its manifest included, is reported in the message area and disables that plugin, which takes its windows, signs, status, prompt, and bindings with it; it never ends the editor or corrupts a buffer, because every edit request is validated item by item and applied as one transaction, rolled back if it still fails. Re-entry is bounded: events are queued during plugin calls and delivered in at most eight rounds, and an ex command a plugin runs four calls deep is refused with `E169`.
- A plugin's bindings never override a user's bindings, and `config/default.caratrc` never contains a plugin's bindings; those belong to the plugin manifest.
- A plugin activates on its first trigger, not at startup (`docs/plugins.md`, Activation).
- The API is versioned, `PluginApi::VERSION`, its history in `docs/plugins.md`: a minor version adds, a major version changes what a plugin writes, each with the plugins of this repository. The host refuses a manifest written against a different major version or a newer minor and says so, and refuses a second plugin with a registered name or an ex command another plugin declared; `Domain::ManifestCheck` holds every other manifest rule, which the plugin-host spec lists. A default binding of keys another plugin holds is reported and not added.

## 10. Testing strategy

Every test is compiled with Spinel and run through `make`. There is no CRuby test runner.

- Each `test/<name>.rb` is a module named after its file (`test/domain_buffer.rb` is `DomainBufferTest`) whose `main` is the test: the file's constants, classes, and helper methods are in the module, its statements in `main`, and it ends with `DomainBufferTest.main if __FILE__ == $0`, which Spinel folds at compile time: true when the file is the compile root, false when it is required. `test/runner/run_all.rb`, the test runner, requires every test and runs the one its argument names, so every test is compiled once, in one program, and still runs in a process of its own with its own output, exit status, and snapshot; an unknown name exits 2, so a test missing from the runner fails `make test` by name. `spin test` treats only `test/*.rb` as test programs, so the runner, one directory down, is never run as a test of its own. `make test` compiles the editor (the smoke test runs it) and the runner, `make test-build`, then runs every test from the runner, `make test-run`, through `tools/run_tests.sh`, which compares each test's output with its snapshot and prints a diff for a failure; a compile failure stops before any test runs. `make test-one T=test/NAME.rb` compiles one test on its own, for quick iteration, and `make diagnose-one T=path` runs `spinel-doctor` on one file.
- The runner, a single test, and `spinel-doctor`'s builds are development builds: `spinel -O 0` and, for the runner and a single test, `--incremental` with its cache in `SPINEL_CACHE_DIR` (default `build/spinel-cache`), which compiles only the units of C whose text changed. Both are development modes with the same answers and slower code, timed in `docs/spinel-notes.md`; the release binary, `build/bin/carat`, is always compiled by `spin build` at `-O 2` without them. Two more programs have development builds for continuous integration: `make dev-build` compiles the editor into `build/dev/carat`, which the smoke test runs when `CARAT_BIN` names it, and `make bench-budget` compiles the benchmark into `build/bench/keys-budget`, since allocations per key do not depend on the level; `make bench` and `make profile` measure time and keep `-O 2`. Spinel's analysis of the whole program, about 25 seconds for the runner, is the part no flag shortens.
- A helper that returns several values to a test returns an object with typed readers, never an array to destructure, and test programs pass typed values into the library: both keep the analysis typed, for the reasons in `docs/spinel-notes.md` (Analysis, tests, and the runner).

- `carat/testing.rb` is Carat's assertion harness: `Carat::Testing` with `assert_equal`, `assert_true`, `assert_raises`, a table runner that takes rows of input and expected output, and a reporter that prints one deterministic line per test followed by a summary, and exits non-zero on any failure. It is about one hundred lines, with no reflection, and the only test dependency. Its output is what the committed `.expected` snapshots contain, so a failure shows as a diff.
- `test/domain_*.rb` and `test/use_cases_*.rb`: unit test programs for entities and use cases. Motions, operators, and text objects are table-driven: buffer text, cursor, keys, expected text, expected cursor. These tables are the compatibility record in `docs/compatibility.md`.
- `test/adapters_*.rb`: presenter tests compare a `Frame` to an expected grid of strings; `ScreenPresenter` tests check ANSI bytes for a known frame diff; gateway tests feed scripted JSON-RPC frames and assert the plain values produced.
- `test/editor_*.rb`: whole-editor tests with `FakeTerminal`, `MemoryFiles`, a manual clock, and a fixed config: feed keys, assert the frame and the buffer. This is the main integration level.
- `bench/keys.rb` is the key benchmark, a Spinel program over the doubles and a terminal counting bytes: fixed scenarios (cursor moves, scrolling, typing, edits, undo on 100,000 lines, UTF-8 text, a 10,000-character line, the explorer, the dot command, grep over 150,000 lines) timed per key, with the live heap the keys left and the collector's share from `GC.total_time`; `bench/run.sh` adds allocations per key from Spinel's `SPINEL_ALLOC_REPORT` and checks budgets, which CI enforces for the cursor, float, finder, and palette scenarios; `bench/profile.sh` records a `--profile` build with `perf`. `spin` compiles only `bin/` and `test/`, so `bench/` is built by `make bench`, `make bench-budget`, and `make profile` alone.
- The test doubles are not in the production require graph: `carat.rb` leaves them out, and test and benchmark programs require `carat/test_support.rb`, which requires the library and the doubles. The `lint` test refuses a require of a double from `bin/` or `carat/` outside `carat/doubles/` and that file.
- `test/adapters_assembly.rb` is the shared-instance guard: every holder of an object `EditorAssembly` keeps in a reader holds that one object, by its reader or the wiring ledger, compared with `equal?`, because a keyword default would build a second one silently.
- `test/lint.rb`: a test program that reads each source file and checks the rules the compiler does not catch: the Spinel rules of section 2.1, the layer rule of section 3 for requires and constant references, the plugin rule of section 9, the naming, constructor, record, and concern rules of `docs/conventions.md` (no member or keyword named `get_`, `is_`, or `has_`), the use case rules of section 5, the port table of section 6, the `lines` rule, inline RBS presence, the holders the assembly test checks, and the code map's coverage. Each rule is a function asserted against a known good and a known bad case, and violations are printed above the checks, so a clean snapshot has none.
- `test/config_sync.rb`: compares `config/default.caratrc` with the generated `Carat::Domain::DEFAULT_CARATRC`, so a stale generated file fails the suite, checks that the defaults read cleanly and bind every mode, and renders the registry from `config/plugins.caratrc` again.
- `test/smoke_*.rb`: start `build/bin/carat`, or the binary `CARAT_BIN` names, inside a pseudo-terminal through `Process.spawn`, send keys, and check the file written and the final screen. Few and slow.
- The analysis budget fails when Spinel's analysis of a compile root needs more than 2 re-narrowing rounds; the count is machine-independent, while the analysis time only warns above 45 seconds. `make test-build` compiles the runner with Spinel's phase report (`SP_TIMING=1`) and checks that report through `tools/analysis_budget.sh`, so every test run checks the budget at no extra cost; `make analysis-budget` compiles `bin/carat.rb` and the runner to C, one after another, and checks both.
- `make diagnose` runs `spinel-doctor`, Spinel's bundled checker, on every compile root: unsupported constructs, unresolved calls, slots widened to `untyped`, boxing advice, and a build at `-O 0`. It must report clean. Its behavior leg compares against a CRuby and is always skipped; `make check` also skips the build leg, which earlier stages ran, and the inference and advice legs, which never fail and cost a second analysis.
- Continuous integration is two workflows. On a pull request, `.github/workflows/ci.yml` (the required job `spin`) has the base's `tools/ci_scope.sh` decide whether the checks are needed: not when only documentation no test reads changed (its header), which also scopes `make tools-test`; the job always reports. Otherwise it restores the toolchain (built by `make toolchain`, the refusing `ruby` first on its path, on a miss) and the units of C from caches, then runs `make check`'s stages but diagnose, gates, and the release build, and compares its measurement with main's. A push to `main` runs `.github/workflows/main.yml`: the full checks when the squash tree differs from the passed head, and the release build, its smoke test, main's measurement, and the cache warming but on a passed tree whose units are cached.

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

Each item is one OpenSpec change and one pull request, in this order.

1. `project-skeleton`: `spin.toml`, the `carat.rb` require graph, `Carat::Testing`, the `Json` entity with its tests, the default configuration with the generator executable and the `config_sync` test, the `lint` test, continuous integration that builds Spinel and runs `spin build` and `spin test`, and a `bin/carat.rb` that opens a file and quits.
2. `editor-foundation`: ports and drivers, `Buffer` with the four primitives, `KeyDecoder`, `Keymap` from the configuration, `HandleKey`, `FramePresenter` and `ScreenPresenter` for one window, normal and insert modes with the foundation bindings, command-line mode with `:w :q :wq :e`, and the editor test harness.
3. `command-grammar`: `CommandGrammar`, counts, registers, the full motion set, the first operators, text objects.
4. `undo-and-registers`: `Transaction`, `UndoTree`, `u`, `Ctrl-R`, the dot command, numbered and named registers. Delivered after `visual-modes`, with `U`, `g-`, `g+`, the undo ex commands, and `:registers`.
5. `visual-modes`: charwise, linewise, and blockwise selection with operators. Delivered ahead of item 4.
6. `search-and-substitute`: `/ ? n N * #`, `hlsearch`, `incsearch`, `:s`, `:g`, `:v`.
7. `buffers-windows-tabs`: buffer list, splits, `Ctrl-W` commands, tab pages, and their ex commands. Delivered in two changes: `windows-and-splits`, then `buffer-list`.
8. `syntax-highlighting`: tokenizer interface, Ruby tokenizer, themes, color output. Delivered with the engine in the core and each language a plugin.
9. `options-and-config`: `:set`, local options, user and project config files with merge and unbinding. The configuration files came first (`caratrc-config`, section 7); `set-options` added `:set` and `:colorscheme`; left: local options.
10. `language-services`: `ProcessPort`, the service threads, `JsonRpcLanguageGateway`, `ruby-lsp` integration, diagnostics, go-to-definition, hover, completion menu. Delivered.
11. `plugin-host`: `carat/plugin_api.rb`, the manifest, the plugin host use cases, the generated registry from the plugin list, events, scratch buffers with plugin-owned keymaps, and the lint rule for plugin dependencies. Proven by a built-in `hello` plugin.
12. `plugin-explorer-and-finder`: the file tree and the fuzzy finder as the first compiled plugins. Delivered: `plugin-explorer`, `file-finder`, `buffer-picker`.
13. `plugin-protocol`: the protocol document docs/plugin-protocol.md, the JSON-RPC plugin gateway reusing the language service framing, and a sample process plugin written in CRuby to prove the protocol from outside the binary.
14. `plugin-git-and-formatting`: git signs and status as a plugin; RuboCop formatting through the language service.
15. `release-build`: reproducible builds for Linux and macOS with `spin build` and `spin pack`, release packaging, `spin install`, and the smoke tests against the released binary.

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
