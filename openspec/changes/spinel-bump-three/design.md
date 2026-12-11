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

Filled in by task 3.1.

## Support probes

Filled in by task 4.1.
