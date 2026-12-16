# Design

## Context

The sprint file `docs/sprints/sprint.20261210T134632Z.md` has four tasks in the user's order: `spinel-bump-three`, `spinel-notes-recheck-three`, `spinel-workarounds-three`, `spinel-adopt-three`. All four come from the user's request alone. The recipe is the last bump's (`openspec/changes/archive/2026-12-10-spinel-bump-two`, merged as #393).

## The pin

Spinel's default branch was at 5d4a28885c4a22bf633db91e758fa282afafa9c6 (2026-12-11, "Merge PR #14698: File.readlines takes a nil separator and an Integer limit as IO#readlines does") when this delivery ran, found with `git ls-remote` on the Spinel repository; the sprint named 4e3d1a2b4 or a later one. `SPINEL_REF` pins that commit, in full, since `make spinel-rev` is the CI cache key. The old pin is d6d4a5f06dde0e9d452227096c5278f04d82596a.

The generator the vendored header comes from (`tools/gen_respond_to_tables.rb` and `tools/builtin_row_gen.rb` of Spinel) is byte for byte the one of d6d4a5f0, so `tools/spinel/gen_respond_to_tables.rb` needs no port, and `make spinel-header` at the new pin leaves `tools/spinel/spinel_rt_responds_generated.h` unchanged (no diff). The generator's comment records that, so the header group fails until it does.

## Decisions

- Four themes, one per sprint task, in the sprint's order, since the bump comes first and the other three judge facts at the new pin. A start applies one theme.
- Tests of the toolchain and document tasks are groups of `tools/spinel_pin_test.sh`, each task its own group, moved to the new pin (`NEW`, `NEW_SHORT`, `OLD_SHORT`), so each fails at the old pin and passes after. `tools/tools_test.sh` rows that cite the old pins move with them. Tasks on carat code use `make test-one` on their own test file, so no command repeats.
- The bump's failures are fixed in carat's code, never by pinning an older Spinel, and no budget (`ALLOC_BUDGET`, `SCENARIO_BUDGETS`, `ANALYSIS_ROUNDS`, `ANALYSIS_MS`) is raised to fit. A failure, warning, or overrun that the first run of `make check` shows becomes a task of theme 1 with its own red row, added by the update step.
- The worktree owns its `tmp/.spinel` and `tmp/.toolchain` (real directories, not links to the main checkout's), so `make toolchain` and `make spinel-header` here never touch the toolchain the other deliveries compile with. The copy of the old toolchain had its three launcher links flattened to copies, which makes `spinel` look for its `builtins` beside `bin`; they are links to `../lib/spinel/` again.
- Compile time is measured as the notes ask of a bump past 2440954d1: `make test-build` and `make diagnose` seconds with a cold `SPINEL_CACHE_DIR`, at the new pin, recorded beside d6d4a5f0's in the compile-time note. The old pin is measured with the shared toolchain of the main checkout, used read only through `PREFIX`.
- The baseline for the later build-time sprint is a table in `docs/spinel-notes.md`, next to the compile-time note: `SP_TIMING=1` phase figures (frontend, the `an_*` phases, `an_fixpoint`, `codegen_program`) and the bytes of the generated C, for one `make test-one` compile and for the runner's build, cold and with a warm `SPINEL_CACHE_DIR`, at d6d4a5f0 and at the new pin, with the seed figure of 2026-12-11 (one editor test alone at `-O 0`: about 8 s in `an_cls_facts`, about 40 s in `codegen_program`, about 19 MB of C). Nothing is optimized for it.
- A note is rechecked with a reduced probe run at the new pin; a note whose fact changed is rewritten with the commit that changed it and what the probe printed at d6d4a5f0 and at the new pin. Each concurrency fact is confirmed against Spinel's sources and `docs/limitations.md` at the new pin before the commit the line names moves; a fact that no longer holds stops the task.
- A workaround is removed only where its note is gone at the new pin, judged with a probe; each removal gets a row that fails first, or, where the removal keeps behavior and no row can fail first, a red commit that takes the workaround out with its rows still passing, as the last two bumps recorded. Task 3.1 records every removal and every kept workaround below, with the probe that judged it, and the update step adds the removal tasks once the probes are in.
- Task 4.1 confirms each support the request names with a reduced probe, recorded below; the update step adds one adoption task per place that gets simpler, each with a row that fails before the rewrite, and none that costs allocations on a key path, a warning, or an analysis round.

## Risks

- Thousands of Spinel commits may bring more failures than one start closes; the contributor adds a task for each and continues, and what stays open goes to `docs/sprints/deferred.md`. The bump is not merged half done.
- The measurements of 2026-12-11 show the new pin's analysis four to five times slower for the runner (`make test-build` 643 s against 179 s, `make diagnose` 1971 s against 498 s, same session), within the rounds budget; `ANALYSIS_MS` only warns, so no budget fails, and per the user's request the baseline table of `docs/spinel-notes.md` records it for the later build-time sprint and nothing here chases it.
- Work set aside during this delivery uses a temporary WIP commit, never a bare `git stash`, since other deliveries share the stash stack.

## Workaround judgments

Each workaround the notes of `docs/spinel-notes.md` name, judged at 5d4a2888 by reverting it in the tree and running its rows (at `-O 0`, and at `-O 2` where a fill is involved) and the runner's analysis, or by a reduced probe compiled with Spinel from a scratch directory; removed or kept. A revert of the whole-program kind is judged by `make analysis-budget` on the runner alone (re-narrowing rounds), as the notes ask. The recheck of each note itself (task 2) is the probe it names; the lines below add the revert that decides the workaround.

- `Mode.visual_kind` (the guard returns, for the `when CONST` note): kept. The probe: the revert to `case mode when VISUAL` fails four rows of `test/domain_selection.rb` (49 passed, 4 failed: the kind of each mode, and `end_visual`'s kind), and a reduced pair of modules (`Mode::VISUAL` a Symbol, `Hi::VISUAL` an Integer) answers `none` for `when VISUAL` and `charwise` for `==`, so the folded `when` is still there.
- `KeyNotation` (the `when Key::` branches of `special_name`): kept as the case form, no guard return was ever needed. The probe: the reduced `when Key::CR` and `when Key::INSERT` branches beside a Symbol `INSERT` of another module answer `<CR>` and `<Insert>`.
- `Config#merge_runs` (fills the caller's array in place since d6d4a5f0): kept removed. The probe: a reduced `fill(q)` of an empty literal printed 2, and `test/domain_rc_parser.rb` passes.
- `HandleKey` (the empty queue the timeout hands to `dispatch`, which answers nothing): kept removed. The probe: the same reduced fill, and `test/editor_key_queue.rb` passes.
- `Utf8.boundary` (the guards before an offset `byteindex` or `byterindex`, in `MarkdownText`, `PluginApi::Paths`, and the others the sprint names): kept. The probe: `"é abc".byteindex("a", 1)` raises `IndexError` and from offset 0 answers 3, and `test/domain_utf8.rb` passes.
- `Utf8.lower` and the explorer tree's lower (the recase over ASCII letters for text with an illegal byte): kept. The probe: `"caf\xE9.md".downcase` raises `ArgumentError` at 5d4a2888, as CRuby's does, so the ASCII recase of such text stays.
- `public_class_method` (the lines of `Utf8` and `TerminalBackground`): kept removed, and refused by lint. The probe: a reduced module with two signed class methods, one called, prints no warning and answers the same with the line and without it.
- `Position.sure` (the never-nil helper for a nullable local): removed, task 3.2. The probe: with its three calls (`Motions.add_start`, two in `TextObjects.pair`) replaced by the nullable value, `test/editor_motions.rb` and `test/editor_text_objects.rb` pass, `make diagnose-one` of each reports `spinel-doctor: clean`, and `make analysis-budget` on the runner stays at 2 re-narrowing rounds (4 fixpoint rounds, 526 s of analysis on a shared host). No row can fail first, so, as the bump before did for `public_class_method`, the task's red commit is a lint rule that refuses the helper and its calls while they stand.
- Records with `super()` and writer stores (`Buffer`, `PluginEntry`, `Registers`, `Keymap`): kept. The probe: a reduced struct whose `super(a: 1, b: {}, c: [])` pins a `Hash[String, Integer]` and an `Array[String]` still fails to compile (`incompatible-pointer-types`: `sp_StrIntHash *` from `sp_StrPolyHash *`, `sp_StrArray *` from `sp_IntArray *`), while `super(a: 1)` with `self.b = {}` and `self.c = []` runs.
- `LineSplice` (and `Buffer`'s line array, `Keymap`'s roots: the empty literal typed `Array[Integer]`, not coerced into a member of another element type): kept. The probe: the same reduced struct, whose `[]` stays an `Array[Integer]` in a `super` call.
- `SPINEL_SLAB_HUGE` (the slab note): kept. The probe: `lib/sp_slab.c` of the checkout still releases chunks with `MADV_DONTNEED` (line 492) and marks arenas `MADV_HUGEPAGE` (lines 512 to 520) unless `SPINEL_SLAB_HUGE` is 0.
- `ListTree#listing` (the port's answer as the method's value, the empty list built in the rescue): judged gone and kept as the shorter form. The probe: with `listing` reverted to a local assigned the answer inside a `begin`, `make analysis-budget` on the runner stays at 2 re-narrowing rounds (520 s of analysis), so the widening is gone; the rescue form is no longer than the local form, so nothing is simpler to move to, and its comment no longer says the other form costs a round.
- `ListTree#walk` and `ListTree#visit` (return the array their caller assigns, for the empty-array note): removed, task 3.3, the one method of carat left that returned an array to be assigned. The probe: with both filling the caller's array in place and answering nothing, `test/use_cases_plugin_files.rb` (its `list_files` rows below nested directories, with an ignore list and a link) passes at `-O 0` and at `-O 2`. What guards it: guarded only by the existing rows of `test/use_cases_plugin_files.rb`, since both forms answer the same files at 5d4a2888, so no row or lint rule can tell the in-place fill from the returned array; the one that failed first was made by the red commit of task 3.3, a type test commit that edited `carat/use_cases/files/list_tree.rb` to fill a fresh array, which is out of line with the commit-type rule, and no further commit does the like.
- `CompletionPort` (the base answers a fresh request, the keymap's `find_node` and `unbind` walking from `root(mode)`): kept. The probe: the reduced raising base with a subclass defining the method twice, which the note's probe of task 2.2 answered right, does not reproduce the defect; only the whole-program build shows it, and a revert of the base is judged by `make diagnose`, which needs about half an hour at the new pin, so it stays until a reproduction exists.
- `AsyncPort#submit` (the private method that casts the task once, signed with the base): kept. The probe: the reduced base port with a runner and a double, called with an `IdleTask` from one caller and a `Marker` from another, compiled and answered right in all four pairings (task 2.2), so no reduced shape fails first and only a revert in the whole program could decide it.
- `SmokeEditorTest.plain_run` (a one-shot command through `Process.spawn` and `IO.pipe`, never `open3`): kept. The probe: `open3` compiles and prints `hi`, and `spinel-doctor` on it prints the `tmpdir.rb:84` warning (task 2.1), so the lint refusal of `open3`, `tmpdir`, and `tempfile` stays.
- The lint rules of `test/lint.rb` that enforce these notes: kept with their rows, except that task 3.2 adds the refusal of `Position.sure`.

Candidates left: none other than those above; the lint rules of the `super()`, `byteindex`, and `when CONST` notes follow their workarounds.

## Support probes

Each support the request names, confirmed at 5d4a2888 by a reduced probe compiled with Spinel from a scratch directory (`spinel $(spin flags) PROBE.rb -o PROBE`, then run), the same probes compiled with the shared toolchain of the main checkout at d6d4a5f0 for comparison. All printed the same at both pins and `spinel-doctor` on each reports `clean`, so no support is missing or wrong, and each support is confirmed.

- `Array#|`: confirmed. The probe `[1, 2, 3] | [3, 4]` and `union` printed `[1, 2, 3, 4]` at both pins.
- `Array#&`: confirmed. The probe `[1, 2, 3] & [3, 4]` and `intersection` printed `[3]`, and `intersect?` printed `true`.
- `Array#-`: confirmed. The probe `[1, 2, 3] - [3, 4]` and `difference` printed `[1, 2]`.
- `Array#join`: confirmed. The probe printed `a,b,a` for `["a", "b", "a"].join(",")`, `xy` for `join` with no separator, and `1-2-3` for an array of integers.
- `Array#flatten!`: confirmed. The probe on `[[1, [2]], [3]]` printed `[1, 2, 3]`.
- `Array#compact`: confirmed. The probe on `[1, nil, 2, nil]` printed `[1, 2]`.
- `Array#transpose`: confirmed. The probe on `[[1, 2], [3, 4]]` printed `[[1, 3], [2, 4]]`.
- `String#gsub with a hash`: confirmed. The probe `"a<b>&".gsub(/[<>&]/, "<" => "&lt;", ">" => "&gt;", "&" => "&amp;")` printed `a&lt;b&gt;&amp;`, and a string pattern with a hash printed `a+b`.
- `Kernel#sprintf`: confirmed. The probe printed `0A` for `%02X` of 10, `%FF` for `%%%02X` of 255, and `3:x` for `format("%d:%s", 3, "x")`.
- `Integer.sqrt`: confirmed. The probe printed `4` for 17 and `1000` for 1000000.
- `const_defined?`: confirmed. The probe, a module `Reader` that asks `self.class.const_defined?(:MAX)` and reads `const_get(:MAX)` for a class including a module `Limits` and for one that does not, printed `7`, `0`, `true`, `false`.

## Adoption judgments

Each place the sprint's fourth task lists, and each hand-written loop a search of `carat/` found for the other supports, read at 5d4a2888 against the support confirmed above: adopted or left, with its reason. None is adopted. The sprint asks for a row that fails before each rewrite, and every rewrite below keeps behavior: the escaped set of `VimPattern.escape` is the one Vim's magic mode reads, the joins print what the loops print, and a union keeps the order the loops keep, so no table row can fail first, and `tools/workflow.sh tdd` refuses a test that passes at its red commit. A grep of the source is refused too, so no pin-test group can stand in for the row. The places stay as they are and the sprint's task 4 is entered in `docs/sprints/deferred.md` with them, for a sprint that decides how a behavior-keeping rewrite is proven (for example a lint rule that refuses the hand-written form, as task 3.2 did for `Position.sure`).

- `BufferList#restore_recent` (the deduplicating append, `carat/domain/buffer_list.rb`): left, because the loop stops at `RECENT_LIMIT` and normalizes each path before the test, so an array union would build the whole result and then cut it, and reads no simpler.
- `BufferWords` (the single deduplicating append, `carat/domain/buffer_words.rb`): left, because it runs once per word of a buffer and `words | [word]` builds an array for each, more allocations for the same one line.
- `JsonRpcLanguageGateway` (`saved` and the published list, `carat/adapters/json_rpc_language_gateway.rb`): left, because each is one `<<` guarded by `include?`, which a union does not shorten and allocates a new array to do it.
- `ListTree` (the ignore filter of `walk`, `carat/use_cases/files/list_tree.rb`): left, because the loop stops at the file limit, so a difference would filter every name of a directory the limit never reaches, on the finder's key path whose allocations are budgeted.
- `Explorer::Tree#visible` (`carat/plugins/explorer/tree.rb`): left, because the test also reads the hidden-file flag per name, so a difference covers half of it and the loop stays.
- `VimPattern.escape` (`carat/domain/vim_pattern.rb`): left, because a `gsub` with a hash is shorter but builds a regexp match and a hash per search key, and no row can fail first.
- `Json#write_escape` (`carat/domain/json.rb`): left, because it already uses `format` for the control bytes and the other branches are single appends of a literal, which a hash does not shorten.
- `FileUri.uri_of` (`carat/domain/file_uri.rb`): left, because it already uses `format("%%%02X", b)` and the loop is the byte test, not an escape the support replaces.
- `LinePainter#hex_digit` (`carat/adapters/line_painter.rb`): left, because it answers a code point for `put_code`, and `format("%x", value)` builds a string for a painter that runs per cell, then needs `getbyte(0)`.
- `Keymap#group_key` (`carat/domain/keymap.rb`): left, because `codes.join(" ")` is the one place where the support is plainly simpler, and it keeps behavior, so no row can fail first; it is the first candidate of the deferred entry.
- `GlobalCommand#listed` and `PrintCommandHandler` (the newline-joined loops of `carat/use_cases/search/global_command.rb` and `carat/use_cases/ex/print_command_handler.rb`): left, because each joins the lines of a range read from the buffer by index, and a join needs the array of those lines built first; the same deferred entry.
- `flatten!`, `compact`, and `transpose`: none found, because a search of `carat/` for a loop that flattens nested arrays, drops nils, or turns rows into columns finds none; `test/lint.rb` keeps `compact!` and `flatten!` in `LINES_MUTATORS` since the buffer's lines are never mutated in place.
- `Integer.sqrt`: none found, because no code of `carat/` takes a square root by hand.
- `const_defined?`: none found, because no module of `carat/` names a constant of a mixin through a splice.
- The notes and the conventions: unchanged, because none contradicts a supported method (`docs/spinel-notes.md` names no method of this list as unsupported).


## Reopened on main's amended plan

Main's plan.md for this change (amended on 2026-12-13) replaces the earlier run's sprint file. The sections above are that run's record at 5d4a2888; none of them holds for the new pin until its task is done again, and the tasks of tasks.md are numbered from theme 7 so that none shares a scope with a commit of that run.

- The gate of the amendment comes first (task 7.1): make analysis-budget and make metrics-compare at the newest commit with their bounds as they stand, and the seconds of every verify step, each 600 s or less, are recorded here before SPINEL_REF moves; when either fails SPINEL_REF stays at d6d4a5f0, the regression goes to docs/deferred.md, and the run stops to ask the user. The earlier run measured test-build over 600 s at 5d4a2888 (see Risks), which the gate judges again.
- The pin is the newest commit of Spinel's default branch when the delivery runs (task 7.2), recorded in full here, not 5d4a2888.
- Task 5 of the plan is theme 8 (the alias H = D::MessageHistory, whose miscompile the council found at 3f2edb3f); it is delivered right after the pin moves, before the make check of theme 9, and its cc failure is recorded here (task 8.1).
- The merge of main put every file of the earlier run back to main's: SPINEL_REF at d6d4a5f0, the pin test and its rows, the notes, the workaround removals, the typed slices, and the lint rule of assignment spacing. The earlier run's code is in the branch's history.
- The five review tasks of the earlier run are not renumbered: each answered a finding about that run's code (the lint rule of assignment spacing, the ListTree guard, the proposal and the map order), which main's tree no longer holds, and a new review round reports what still applies.

## Earlier run at 5d4a2888 (superseded)

The tasks of the earlier run, kept as a record with their old IDs (their commits carry the scopes t1-1 to t5-5). Each was ticked then; the merge of main put its result back to main's, so each is delivered anew under the number after the arrow, or, for a review finding, left to a new review round.

- 1.1 (now 7.3): Pin SPINEL_REF at 5d4a28885c4a22bf633db91e758fa282afafa9c6 and move the pin test and its tools_test rows (test: sh tools/spinel_pin_test.sh pin). Reopened: the pin is the commit 7.2 records, not 5d4a2888, and lands only after 7.1 holds.
- 1.2 (now 7.4): Confirm at the new pin that Spinel's header generator is unchanged (test: sh tools/spinel_pin_test.sh header). Reopened: the generator is compared again at the new commit.
- 1.3 (now 9.2): Record the test-build and diagnose seconds at the new pin beside d6d4a5f0's (test: sh tools/spinel_pin_test.sh timing). Reopened: measured at the new commit; the 5d4a2888 figures (test-build over 600 s) are history.
- 1.4 (now 9.3): Record the SP_TIMING phase figures and the size of the generated C at both pins (test: sh tools/spinel_pin_test.sh baseline). Reopened: measured again beside main's figures, which the build-time sprints changed.
- 1.5 (now 9.1): Type the receivers of two-argument slices (test: sh tools/spinel_pin_test.sh poly-slice). Reopened: main typed ManifestCheck.check_actions since; the new commit decides which slices still fail the C compile.
- 2.1 (now 10.1): Recheck the dated facts of docs/spinel-notes.md at the new pin (test: sh tools/spinel_pin_test.sh facts). Reopened: the notes changed on main and are rechecked at the new commit.
- 2.2 (now 10.2): Recheck the open notes at the new pin (test: sh tools/spinel_pin_test.sh open-notes). Reopened: main's notes are rechecked at the new commit.
- 2.3 (now 10.3): Leave no note citing d6d4a5f0 as the pin (test: sh tools/spinel_pin_test.sh pin-cites). Reopened: main's notes cite d6d4a5f0 until the pin moves.
- 2.4 (now 10.4): Confirm the concurrency facts of docs/architecture.md at the new pin (test: sh tools/spinel_pin_test.sh concurrency). Reopened: confirmed at the new commit; main's lines name d6d4a5f0.
- 3.1 (now 11.1): Judge every workaround the notes name at the new pin (test: sh tools/spinel_pin_test.sh workarounds). Reopened: the judgments above were made at 5d4a2888, and main added uses since (Motions.add_start calls Position.sure).
- 3.2 (now 11.2): Drop Position.sure and its three calls and refuse it in lint (test: make test-one T=test/lint_class_methods.rb). Reopened: the removal went with the merge; judged again at the new commit.
- 3.3 (now 11.3): Fill the array of ListTree#walk and ListTree#visit in place (test: make test-one T=test/use_cases_plugin_files.rb). Reopened: ListTree is main's again.
- 4.1 (now 12.1): Confirm each named support with a reduced probe (test: sh tools/spinel_pin_test.sh support-probes). Reopened: the probes are rerun at the new commit.
- 5.1 (review, not renumbered, covered by 12.2): No task adopts the library support the proposal and sprint promise (test: sh tools/spinel_pin_test.sh adoptions).
- 5.2 (review, not renumbered): Missing space after = in `rest =action.start_with?` (test: make test-one T=test/lint_assignment_spacing.rb). The code it named is gone from main's ManifestCheck.
- 5.3 (review, not renumbered): test/lint_assignment_spacing.rb is appended after test/smoke_editor.rb, out of the list's sorted order (test: sh tools/spinel_pin_test.sh map-order).
- 5.4 (review, not renumbered): Task 3.3 leaves no row that fails if ListTree goes back to returning arrays (test: sh tools/spinel_pin_test.sh in-place-guard).
- 5.5 (review, not renumbered): Proposal says deferred.md stays as it is, but the change adds an entry to it (test: sh tools/spinel_pin_test.sh out-of-scope).
- Added in the reopening, now 12.2: adopt each support where it makes the code simpler; the earlier run adopted nothing and entered the task in the deferred file, which the merge dropped.
