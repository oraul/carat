# Design

## Context

Part 4 of 4 of use-case-readers, the last. The user decided on 2026-12-14 that no use case keeps an `attr_reader` or `attr_accessor`, public or private ("And remove all attr reader and set them as instance variable please", "All in use cases"), and that concerns wait ("We need to think on concern... but for now only the uses cases change them..."). Parts 1 (use-case-readers-commands, #429), 2 (use-case-readers-plugins, #430), and 3 (use-case-readers-language, #434) set the form this part follows: a holder keeps its collaborators in typed instance variables (`# @rbs @name: Type`), the assembly hands a holder its parts by keyword, `EditorAssembly` records each shared object in the `WiringLedger` right after the holder's construction, `test/adapters_assembly.rb` reads it with `held` and compares it with `equal?`, the holder's file joins `READERLESS_DIRS` of `test/lint.rb` first (so `make lint` fails on its readers before the fix; `reader_problems` refuses a reader after `private` too), and a job holder answers questions in place of its id. This part is `HandleKey` and the 22 other top-level use cases of `carat/use_cases/`, then the rule over the whole layer.

Counted at main 34e9813a (Spinel pin 26bc71e3, after rbs-escapes #425, grep-speed, parts 1 to 3, deferred #431, and the fourth bump #433): 87 attr_readers, all public, no attr_accessor, in 23 files, the plan's count at ab20f4ee, unchanged by the three parts merged since: 26 in `handle_key.rb` and 61 in 22 more top-level files (ExecuteCommandLine 9, CompleteCommandLine 8, RecallHistory 5, CancelCommandLine 4, Dispatcher 4, RepeatLast 4, EnterCommandLine 3, Operate 3, PasteText 3, ArrangeView 2, CloseCmdlineMenu 2, DeleteCommandLineText 2, EraseCommandLine 2, LeaveInsert 2, and BreakLine, DeleteLines, EditCommandLine, EraseCharacter, InsertTab, InsertText, Move, PutRegister 1 each). Every subdirectory of `carat/use_cases/` is readerless since part 3, and `carat/use_cases/concerns/` holds no `attr_reader` (Guarded's registry is a method the including class provides, and PluginSyntax answers it from a private `registry` since part 2). The one read of a removed reader by another class in production code is `keys.input` in `NormalCommandHandler#run`, found by searching every reader name over `carat/`, `bench/`, and `test/`; every other read is the shared-instance guard's (`test/adapters_assembly.rb`) and one line of the self-test of `test/lint.rb` that names `a.dispatcher.clock`.

## Goals / Non-Goals

Goals: no `attr_reader` or `attr_accessor` under `carat/use_cases/` (a count of those lines, besides concerns, is 0 at the end), every holder the guard checks today still checked, now by `held`, a fix for the read by another class that is no public method answering the variable, and `lh`, `j`, and `insert` allocations per key held (the plan's 26.0, 27.0, and 26.0 were counted at ab20f4ee; the figures at the pin are measured with the last theme).

Non-goals: `carat/use_cases/concerns/` (Guarded and its registry reader), the concern rules of `test/lint.rb`, `docs/architecture.md` and `docs/conventions.md` beyond the lines that name the readers of a use case; the adapters, plugins, drivers, and domain (the assembly gains an instance variable and a reader for each holder it built as a local or inline, one line each). No edit to `tools/`, the workflow, or the Makefile. The counts, ratio, and budgets are never raised, and no file is added to the program, since a file adds to the load budget of every test that requires it.

## Decisions

### Theme 1: HandleKey (tasks 1.1 and 1.2)

**NormalCommandHandler (task 1.1).** `:normal` read `keys.input` of `HandleKey` to end a pending sequence (`input.pending?`, `input.grammar.pending?`), the same `Domain::InputState` the assembly shares with `HandleKey`, `ShowKeyHints`, the controller, and the frame presenter. `NormalCommandHandler.register` takes the one input state by keyword (`input: @input`, `#: (ExTable, handle_key: HandleKey, input: Domain::InputState) -> void`), the handler stores `@input = input` (a `# @rbs @input: Domain::InputState` line), and `run` reads `@input` where it read `keys.input`; the assembly records `normal_command_handler.input` after the register call and the guard's "the input state" row reads it with `held`, compared with `equal?`. A public method on `HandleKey` answering its input would be no fix. The behavior is the same: keys the :normal command leaves pending are still resolved as on a timeout.

**HandleKey (task 1.2).** The 26 readers become `# @rbs @name: Type` lines (the constructor already stores every one of them as an instance variable, and `close_completion` has its line since part 3). `carat/use_cases/handle_key.rb` joins `READERLESS_DIRS` as a file path first. Every shared object it is handed is recorded after its construction (27 keywords: the 25 of the readers, `close_completion`, and `paste_text`), and the guard rows that read `a.handle_key.X` read `w.held("handle_key", "X")`. `PasteText`, built inline in the call until now, becomes `@paste_text` of the assembly, recorded as `handle_key.paste_text`; its reader on the assembly and its own guard rows come with its readers in task 2.2, since a reader of its type makes lint check its holder.

### Theme 2: the other top-level use cases and the rule (tasks 2.1 to 2.3)

The 61 readers left become `# @rbs @name: Type` lines in two tasks by the code they touch: the command-line use cases (ExecuteCommandLine, CompleteCommandLine, RecallHistory, CancelCommandLine, EnterCommandLine, CloseCmdlineMenu, DeleteCommandLineText, EraseCommandLine, EditCommandLine: 36 readers, task 2.1) and the editing use cases (Dispatcher, RepeatLast, Operate, PasteText, ArrangeView, LeaveInsert, BreakLine, DeleteLines, EraseCharacter, InsertTab, InsertText, Move, PutRegister: 25 readers, task 2.2). Each file joins `READERLESS_DIRS` as a path first, each shared object of each holder is recorded right after its construction and read by the guard with `held`, and a holder the assembly built as a local (`erase_command_line`, `delete_command_line_text`) becomes an instance variable of the assembly with a reader, so lint checks its records and the guard checks it. The rows that read `a.repeat_last.leave_insert.registers` and `a.repeat_last.insert_text.last_change` read the assembly's own `leave_insert` and `insert_text`, whose records they already are.

**The rule (task 2.3).** `READERLESS_DIRS` and its list of paths are replaced by the simpler rule: every file under `carat/use_cases/` other than the concerns (`carat/use_cases/concerns/`, where a concern's `Reporting`, `Guarded`, and `UndoSyncing` keep their rules) is readerless, in the one function `readerless?`. The concern exemption is the user's decision; the self-test rows of `reader_problems` and `readerless?` gain a top-level use case and a file of a subdirectory, besides the concern row that already refuses nothing. `docs/conventions.md`, `docs/examples.md`, `docs/architecture.md`, and `docs/codebase-map.md` say a use case keeps its collaborators in instance variables, recorded in the ledger, with no reader.

## Edge cases

No behavior changes. A key the :normal command leaves pending is resolved as a timeout would, an `:%normal` still stops at its depth, and a pasted key still goes through `PasteText` and the insert, command-line, and visual paths of `HandleKey` as before.

## Risks / Trade-offs

- The ledger grows by one record per shared object of the 23 holders, written once at start, never on a key.
- The assembly gains three readers (`paste_text`, `erase_command_line`, `delete_command_line_text`), one line each.
- A test that read a removed reader is rewritten in the same pair of commits, with its label and assertions kept.
- `READERLESS_DIRS` is replaced by a rule, so a new file under `carat/use_cases/` is readerless with no list to edit.

## Measurements

The measurements against main (analysis time and rounds of both compile roots, the release binary's size, allocations and time per key, at the Spinel pin 26bc71e3) are recorded here with the last theme.
