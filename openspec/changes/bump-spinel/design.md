# Design

## Context

The sprint file `docs/sprints/sprint.20261202T094742Z.md` has four tasks in the user's order: `spinel-bump`, `spinel-notes-recheck`, `concurrency-facts`, `spinel-workarounds`. The first three come from the user's request alone; the fourth is Pool item 10's `spinel-workarounds` and six backlog entries.

## Decisions

- Four themes, one per sprint task, in the sprint's order, since the bump comes first and the other three judge facts at the new pin. A start applies one theme.
- Tests of the toolchain and document tasks are groups of `tools/spinel_pin_test.sh` (groups `pin`, `timing`, `notes`, `open-notes`, `concurrency`), each task its own group, written to fail at the old pin and pass after. Tasks on carat code use `make test-one` on their own test file, so no command repeats: the new lint rule and the typed lint helpers have the new test files `test/lint_boundary.rb` and `test/lint_records.rb` beside `test/lint.rb`.
- The bump's failures are fixed in carat's code, never by pinning an older Spinel. A failure the first run of `make check` shows becomes a task of theme 1 with its own red row, added by the update step.
- Compile time is measured as the notes ask of a bump past 2440954d1: `make test-build` and `make diagnose` seconds on four cores with a cold `SPINEL_CACHE_DIR`, at each pin, recorded in `docs/spinel-notes.md`.
- A note is rechecked with a reduced probe run at 13ec4862; a note whose fact changed is rewritten with the commit that changed it and what the probe printed at 2f6c2486 and at 13ec4862. A workaround is removed only where its note is gone at the new pin.
- Each concurrency fact is confirmed against Spinel's sources and `docs/limitations.md` at 13ec4862 before it is written into `docs/architecture.md`; a fact that does not hold stops the task. The document is at its byte budget in `tools/docs_lint.sh`, so the new text is paid for by trimming words elsewhere in the document, not by raising the budget.
- The workaround tasks were judged at 13ec4862 by reverting each one. `String#strip` raises `ArgumentError` on text that is not valid UTF-8, so the range text reached no guard until `Utf8.trim` read it by bytes (a real red). The `Utf8.boundary` guards of `MarkdownText`, the two `KeyNotation` branches, and the queue's in-place replay still hold, but no row failed without their removal, so the red commit of each of those tasks takes the guard or branch out and the fix commit puts it back, which shows its rows fail without it. The empty array literal pitfall is gone for `HandleKey`: the timeout's `[]` queue kept every key with the assignment of `dispatch`'s answer dropped, at `-O 0` and `-O 2`, so the contract is dropped and `dispatch` and `replay` answer nothing. `Key::INSERT` is an Integer in a module of its own and compiles right, so the case form stays.
- The language gateway and `SymbolOutline` already read every parsed value through `Json.field`, `element`, and `reach` (the entry counted reads from before `spinel-untyped-bump`), so their task closes as gone, with a search for a string-keyed read of a parsed value, and the rebuild count is not lowered further by them (36 at 13ec4862, most of it the bundled FileUtils).
- `tools/sprint_refs_test.sh` checks line numbers the plan cited in `docs/spinel-notes.md`; its groups only run against the tree in the planning change, and `tools/tools_test.sh` runs them against an empty directory, so the edits of the notes break nothing.

## Risks

- About 2876 Spinel commits may bring more failures than one start closes; the contributor adds a task for each and continues, and what stays open goes to `docs/sprints/deferred.md`. The bump is not merged half done, since the pin and its fixes land together.
- The toolchain under `tmp/.toolchain` is shared by the worktrees of the main checkout: rebuilding it at the new pin changes it for all of them.
