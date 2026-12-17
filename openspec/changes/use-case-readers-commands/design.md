# Design

## Context

Part 1 of 4 of use-case-readers. The user decided on 2026-12-14 that no use case keeps an `attr_reader` or `attr_accessor`, public or private ("And remove all attr reader and set them as instance variable please", "All in use cases"), and that concerns wait ("We need to think on concern... but for now only the uses cases change them..."). Parts a and b of use-case-surface (#244, #248) set the form: a holder keeps its collaborators in typed instance variables (`# @rbs @name: Type`), `EditorAssembly` records each shared object in the `WiringLedger` right after the holder's construction, `test/adapters_assembly.rb` reads it with `held` and compares it with `equal?`, and the holder's directory joins `READERLESS_DIRS` of `test/lint.rb`. This part is the command directories: actions, buffers, ex, files, history, search, and visual.

Counted at main c5471357 (the Spinel pin 22c7b3d3, after rbs-escapes #425, the bump #427, and grep-speed #428): 86 readers in 51 files of the 7 directories, the plan's count at ab20f4ee, as 7 in actions (6 files), 5 in buffers (3), 16 in ex (13), 27 in files (12), 6 in history (6), 19 in search (6), and 6 in visual (5), all public (none stands after `private`). The reads of those readers by another class in production code are 7 sites, all named below: `JumpToMatch` (1), `Dispatcher` and `ActionTable` (4), `ExTable` and `CompleteCommandLine` (2); the other 18 readers read at 37 sites at ab20f4ee belong to the other parts (`ShowDefinition#definition`, `FileRequests#files`, and the rest). The test files read the readers too, which the tasks that remove a reader rewrite in the same commit pair.

## Goals / Non-Goals

Goals: no `attr_reader` or `attr_accessor` in the 7 directories; every holder the guard checks today still checked, through `held`; a fix for each read by another class, none of them a public method that answers the variable; `reader_problems` refusing a private reader too; `lh` 26.0, `j` 27.0, and `insert` 26.0 allocations held.

Non-goals: `carat/use_cases/concerns/` (`Guarded` and its registry reader), the concern rules of `test/lint.rb`, `docs/architecture.md`, and `docs/conventions.md`; the plugins, language, and core use cases (parts 2 to 4); the adapters, drivers, and domain. No edit to `tools/`, the workflow, or the Makefile.

## Decisions

### Theme 1: reads by another class

**FindMatch (task 1.1).** `JumpToMatch` read `@find_match.last_search` to clear or tally the last search. It takes the one `Domain::LastSearch` by keyword from `EditorAssembly` (`JumpToMatch.new(find_match:, last_search:)`) and reads `@last_search`. Alternative: a `FindMatch` method answering the last search; rejected, since it only renames the reader. `FindMatch`'s 4 readers become `# @rbs` lines, the assembly records its 4 shared objects and `JumpToMatch`'s last search, and the guard rows for the registers, the last substitute, the last search, and the search history read them with `held`. `carat/use_cases/search/find_match.rb` joins `READERLESS_DIRS` as a file path first (the whole `search/` directory joins it in task 3.6).

**ActionHandler (task 1.2).** The 4 reads are three questions the callers ask: whether the action is a motion (`Dispatcher`, twice), whether it repeats (`Dispatcher`), and which kind the key grammar reads it as (`ActionTable#kind_of`). `ActionHandler` answers `reads_as?(kind)` (its kind equals the given one) and `repeats?`; both are predicates over the variable, none is a reader. The table no longer asks the handler on every key: `register` and `register_namespace` enter the grammar kind of the handler once, found by asking `reads_as?` of the six kinds the grammar knows (`:motion`, `:find`, `:operator`, `:text_object`, `:register`, `:char`, and `:action` for any other), and `kind_of` reads the entered kind (`:action` for a name with no handler), so the per-key path does fewer calls than before. The `# @rbs` lines `@kind` and `@repeat` replace the readers; no subclass reads them.

**ExHandler (task 1.3).** `ExTable#register` read the name to index the full name and the abbreviation, and `CompleteCommandLine` read the full name of the handler a typed command finds. The handler enters its names into the table's index when it is registered: `ExHandler#enter(index, at, names, fulls)` answers false when the full name or the abbreviation is taken, and otherwise indexes both at the handler's position and appends the notation and the full name, nothing for a handler with an empty name (the plugin commands), which it accepts. The table keeps the full name of each handler beside it (`""` for an unnamed one) and answers `full_name(typed)`, the full name of the first handler the typed name names, `""` for none; `CompleteCommandLine` asks the table. A handler subclass that read `name` reads `@name` (`ShiftCommandHandler`), and the tests that read `handler.name.full` ask `full_name` through the table. Alternative: the handler returning its `ExName` through a method; rejected, a reader by another name. `ExTable` and `ExHandler` do not require each other for this: the handler takes the table's containers by their types.

### Theme 2: the rule

`reader_problems` refuses an `attr_reader` or `attr_accessor` whether it stands before or after `private`, with the same message; `attr_writer` stays outside the rule, and `one_call_problems` still refuses a public writer. No file under `carat/use_cases/concerns/` is in `READERLESS_DIRS`, and no use case of the 7 directories includes a concern, so the rule changes nothing for them. The self-test row of `reader_problems` says it.

### Theme 3: the directories

Each directory's readers become `# @rbs @name: Type` lines (the type the reader's `#:` comment names), the directory takes the place of its file paths in `READERLESS_DIRS`, and the lint holder rule reads each holder the assembly keeps in a reader: every shared keyword stored as `@keyword = keyword`, with a ledger record the guard reads with `held`. A holder the assembly does not keep in a reader (the handlers) is not read by that rule, so each shared object of a handler a register function builds is recorded in the ledger by the register function's caller, named after the handler's action or command, and the guard reads it with `held` and `equal?` as the rows `:s`, `&`, `operator.swap_case`, `visual.toggle_case`, `:g`, `:v`, and `:d` read the readers before. Each such register function takes the use case the assembly built and recorded; the 7 handlers the guard checks are `SubstituteCommandHandler`, `SubstituteHandler`, `OperatorHandler`, `SelectionHandler`, and `GlobalCommandHandler` (twice), and `DeleteCommandHandler`. Every holder the guard checks today stays checked, row for row; a row moves from `a.holder.reader` to `w.held("holder", "reader")` and keeps its label.

## Edge cases

No behavior changes: the readers were read only by the guard, apart from the 7 sites above, which keep their results (`reads_as?(:motion)` and `repeats?` answer what `kind == :motion` and `repeat` answered; the entered kind is the handler's kind; `full_name` answers `""` where the lookup found no handler or an unnamed one, which `CompleteCommandLine` already treated as no completion). An empty typed name finds no handler, as before. Multi-byte text, CRLF, and an empty range do not reach these use cases' wiring.

## Risks / Trade-offs

- The ledger grows by one record per shared object of the 7 directories, written once at start, never on a key.
- `ActionTable` and `ExTable` hold one more parallel array each.
- A test that read a removed reader is rewritten in the same pair of commits, with its label and assertions kept.

## Measurements

Recorded when the last theme lands: analysis time and rounds of both compile roots, the binary's size, and time per key against main, each figure naming the pin.
