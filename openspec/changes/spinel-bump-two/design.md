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

## Risks

- The toolchain under `tmp/.toolchain` and the checkout under `tmp/.spinel` are shared by the worktrees of the main checkout: rebuilding them at the new pin changes them for all of them, so the delivery rebuilds them only when no other delivery is compiling.
- Thousands of Spinel commits may bring more failures than one start closes; the contributor adds a task for each and continues, and what stays open goes to `docs/sprints/deferred.md`. The bump is not merged half done.

## Workaround judgments

Filled in by task 3.1 after the notes recheck, one line per workaround: removed or kept, and the probe.
