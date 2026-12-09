# Design

## Context

The last bump (`docs/sprints/sprint.20261202T094742Z.md`, delivered as bump-spinel, merged as #348) moved SPINEL_REF from 2f6c2486 to 13ec4862. It had four tasks: the pin, the notes recheck, the concurrency facts, and the workarounds. Its pin test, `tools/spinel_pin_test.sh`, names 13ec4862 as the new pin. The `architecture.md` concurrency lines and the notes of `docs/spinel-notes.md` say they were checked at 13ec4862.

## Decisions

- One sprint, no split, as the request asks. It has three tasks on the last bump's recipe. The pin comes first, because the other two judge facts at the new pin. The concurrency facts join the notes recheck, since the request names no change to them, only a recheck.
- The target is the newest commit of Spinel's default branch when the delivery runs, not a fixed one. The contributor confirms it and records it in the design. 0d9ab3b1a, the head on 2026-12-09, is named only as the lower bound.
- Every failure, Spinel warning, or allocation or benchmark budget overrun is fixed in carat's code, never by pinning an older Spinel and never by raising a budget to fit. This is the user's standing decision.
- Every Where line gives the lines at planning (480a6a3).
- No item moves: the bump comes from the request alone.
- Order: on track A right after sweep one (`docs/sprints/sprint.20261204T002453Z.md`), as the request says ("after this task that's running"). It goes before the deferred sprint and sweeps two to eight. This is recorded in the order line of `docs/queue-feature.md` and in a Decisions bullet.

## Risks

- Sweep one's task 4 rewrites parts of the Makefile and the open note on build/carat.rbs, so the bump starts from main after sweep one merges, and its Where lines may move.
- The toolchain under tmp/.toolchain is shared by the main checkout's worktrees, so rebuilding it at the new pin changes it for every running delivery.
- A week of Spinel commits may bring more failures than one contributor start closes. The contributor adds a task for each failure. Anything left open goes whole to `docs/sprints/deferred.md`, and the pin and its fixes land together.
