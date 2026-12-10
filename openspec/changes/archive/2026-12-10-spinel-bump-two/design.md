# Design

## Context

The sprint file `docs/sprints/sprint.20261209T075308Z.md` has three tasks in the user's order: `spinel-bump-two`, `spinel-notes-recheck-two`, `spinel-workarounds-two`. All three come from the user's request alone. The recipe is the last bump's (`openspec/changes/archive/2026-12-02-bump-spinel`, merged as #348).

## The pin

Spinel's default branch was at d6d4a5f06dde0e9d452227096c5278f04d82596a (2026-12-10, "Merge PR #14531: Optimize pack/unpack1, UTF-8/BER/QP batch loops, endian swaps, and bit/hex/uu LUTs") when this delivery ran, found with `git ls-remote origin HEAD` in the shared checkout; the sprint named 0d9ab3b1a or a later one. `SPINEL_REF` pins that commit, in full, since `make spinel-rev` is the CI cache key. The old pin is 13ec4862e649cb93f58a39ba544812982b5f367f.

## Decisions

- Three themes, one per sprint task, in the sprint's order, since the bump comes first and the other two judge facts at the new pin. A start applies one theme.
- Tests of the toolchain and document tasks are groups of `tools/spinel_pin_test.sh`, each task its own group, moved to the new pin (`NEW`, `NEW_SHORT`, `OLD_SHORT`), so each fails at the old pin and passes after. `tools/tools_test.sh` rows that cite the old pins move with them. Tasks on carat code use `make test-one` on their own test file, so no command repeats.
- The bump's failures are fixed in carat's code, never by pinning an older Spinel, and no budget (`ALLOC_BUDGET`, `PICKER_BUDGETS`, `ANALYSIS_ROUNDS`, `ANALYSIS_MS`) is raised to fit. A failure, warning, or overrun that the first run of `make check` shows becomes a task of theme 1 with its own red row, added by the update step.
- Compile time is measured as the notes ask of a bump past 2440954d1: `make test-build` and `make diagnose` seconds with a cold `SPINEL_CACHE_DIR`, at the new pin, recorded beside 13ec4862's in the compile-time note.
- A note is rechecked with a reduced probe run at the new pin; a note whose fact changed is rewritten with the commit that changed it and what the probe printed at 13ec4862 and at the new pin. Each concurrency fact is confirmed against Spinel's sources and `docs/limitations.md` at the new pin before the commit the line names moves; a fact that no longer holds stops the task.
- A workaround is removed only where its note is gone at the new pin, judged with a probe; each removal gets a row that fails first, or, where the removal keeps behavior and no row can fail first, a red commit that takes the workaround out with its rows still passing, as the last bump recorded. Task 3.1 records every removal and every kept workaround below, with the probe that judged it, and the update step adds the removal tasks once the probes are in.
- At the new pin a signed parameter no longer holds its type against an untyped argument: a reduced probe of `#: (Integer) -> Integer` on a method called with `a[i]` of an untyped array prints no warning at 13ec4862 and `parameter x widened to untyped` and `the return widened` at d6d4a5f0, and a method overridden in a related class keeps its return inferred unless every definition declares the same one. The runner's analysis therefore needs 5 re-narrowing rounds, 2 at 13ec4862. Task 1.7 converts each untyped value a test hands to a signed method (`.to_i`, `.to_s`, or a typed helper) and signs every override of a family alike, found with `--warn-widen`, whose notes chain each widened slot back to the value that widened it. The compile-time seconds of task 1.3 are measured after it, on the code that passes the budget.
- At the new pin `String#downcase`, `#upcase`, and `#capitalize` raise `ArgumentError` ("input string invalid") on text with an illegal UTF-8 byte, as CRuby's do; at 13ec4862 a probe of `"caf\xE9.md".downcase` answered `"café.md"`. The explorer's tree sorts names through `downcase`, so a name that is not UTF-8 disabled the plugin (`test/editor_explorer.rb` fails five rows at the new pin). Task 1.8 gives `Domain::Utf8` a `lower` that downcases a valid string and recases only the ASCII letters of one with an illegal byte, used for the paths of the reading toggle and the link follower, and the explorer plugin, which may not name the domain, holds the same rule in its tree's own `lower`.

## Review round 1.1

- Finding "GitSigns forget and BufferFeed clear end on nil with no row that fails first": task 1.11 holds `BufferFeed#clear` with a row of its own, which fails when the method ends on the array it stores. `GitSigns::Plugin#forget` is private and its one caller, `activate`, drops its answer, so no row can read what it answers; the nil stays, held by the compile warning of the new Spinel alone, and the finding's second option applies to it.
- Finding "utf8-comment-wrap group comment names a public_class_method comment this diff deleted": task 1.12 adds the group `utf8-comment-stale` of `tools/backlog_sweep_test.sh`, which fails while the comment of the `utf8-comment-wrap` group names a call that task 3.2 removed, and rewords that comment.

## Risks

- The toolchain under `tmp/.toolchain` and the checkout under `tmp/.spinel` are shared by the worktrees of the main checkout: rebuilding them at the new pin changes them for all of them, so the delivery rebuilds them only when no other delivery is compiling.
- Thousands of Spinel commits may bring more failures than one start closes; the contributor adds a task for each and continues, and what stays open goes to `docs/sprints/deferred.md`. The bump is not merged half done.

## Workaround judgments

Each workaround the notes of `docs/spinel-notes.md` name, judged at d6d4a5f0 by reverting it in the tree and running its rows, or by a reduced probe compiled with Spinel from a scratch directory; removed or kept. The reverts ran at the test build's `-O 0`, and the empty-array one at `-O 2` too.

- `Mode.visual_kind` (the guard returns, for the `when CONST` note): kept. The probe: the revert to `case mode when VISUAL` fails four rows of `test/domain_selection.rb`, so the folded `when` is still there.
- `KeyNotation` (the `when Key::` branches of `special_name`): kept as the case form. The probe: the branches read `Key::INSERT` and the others in a module of their own, which compiles right at d6d4a5f0 and at 13ec4862, so no guard return was ever needed there and none is left to remove.
- `Config#merge_runs` (returns the array it fills, for the empty-array note): removed, task 3.3. The probe: the revert to a `void` method that fills the caller's `[]`, whose caller drops the answer, passes `test/domain_rc_parser.rb` (its 20,000-problem row and its five-run merge row) at `-O 0` and at `-O 2`, and a reduced `fill(q, n)` of an empty literal printed 3 at both levels. The note stays open for the other shapes, which `Config#report` does not use.
- `HandleKey` (the empty queue the timeout hands to `dispatch`): kept removed, as at 13ec4862. The probe: the reduced `fill` above, and `test/editor_key_queue.rb` holds its rows with `dispatch` and `replay` answering nothing.
- `Utf8.boundary` (the guards before an offset `byteindex` or `byterindex`, in `MarkdownText`, `PluginApi::Paths`, and the others the sprint names): kept. The probe: `"é abc".byteindex("a", 1)` and `byterindex` raise `IndexError` at d6d4a5f0, and from offset 0 answer 3.
- `public_class_method` (the lines of `Utf8` and `TerminalBackground` that name methods the program may not call): removed, task 3.2. The probe: with the `Utf8` line deleted, `make gen-config`, whose program calls only `size_at`, compiles with no warning, and a reduced module with two signed class methods, one called, prints no warning with or without the line (the unnamed method is dropped either way); with both lines deleted, `test/domain_utf8.rb` and `test/domain_terminal_background.rb` pass.
- `Position.sure` (the never-nil helper for a nullable local): judged gone and kept. The probe: with its three calls in `Motions` and `TextObjects` replaced by the nullable value, `make diagnose` reports clean, the runner's analysis stays at two rounds, `make bench-budget` stays within `ALLOC_BUDGET` and `PICKER_BUDGETS`, and `test/editor_motions.rb` and `test/editor_text_objects.rb` pass, so no row can fail first and no red commit can hold it; it stays until a row can.
- Records with `super()` and writer stores (`Buffer`, `PluginEntry`, `Registers`, `Keymap`): kept. The probe: a reduced struct whose `super(a: 1, b: {}, c: [])` pins a `Hash[String, Integer]` and an `Array[String]` fails to compile (`incompatible-pointer-types`), while `super(a: 1)` with `self.b = {}` and `self.c = []` runs.
- `SPINEL_SLAB_HUGE=0` (the slab note): kept. The probe: `lib/sp_slab.c` of the checkout still releases chunks with `MADV_DONTNEED` and marks arenas `MADV_HUGEPAGE` unless `SPINEL_SLAB_HUGE` is 0.
- The lint rules of `test/lint.rb` that enforce these notes: kept with their rows, except that task 3.2 adds one for `public_class_method`.
