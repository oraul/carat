# Design

## Context

spinel-bump-two (`docs/sprints/sprint.20261209T075308Z.md`, archived as 2026-12-10-spinel-bump-two, merged as #393) moved SPINEL_REF from 13ec4862 to d6d4a5f0. It had three tasks: the pin, the notes and concurrency recheck, and the workarounds. Its pin test, `tools/spinel_pin_test.sh`, names d6d4a5f0 as the new pin. The concurrency lines of `architecture.md` and the notes of `docs/spinel-notes.md` say they were checked at d6d4a5f0. The workarounds its design judged and kept are `Mode.visual_kind`, `Utf8.boundary`, `Position.sure`, the records' `super()`, and `SPINEL_SLAB_HUGE=0`.

## Decisions

- One sprint, no split, since the request asks for "only a next bump". It has four tasks: spinel-bump-two's three, plus the one the user's chosen scope adds, which adopts the new support. They run in order:
  - the pin comes first, because the other tasks judge facts at the new pin;
  - the workarounds come before the new support, so an adoption does not meet a workaround the bump is about to remove.
- The target is the newest commit of Spinel's default branch when the delivery runs, not a fixed one. The contributor confirms it and records it in the design. 4e3d1a2b4, the head on 2026-12-10, is named only as the lower bound.
- Every failure, Spinel warning, or overrun of an allocation, analysis, or benchmark budget is fixed in carat's code. It is never fixed by pinning an older Spinel, and never by raising a budget to fit. This is the user's standing decision.
- Workarounds:
  - Each is removed only where its note is gone at the new pin, judged with a probe.
  - It is removed with a row that fails first. Where no row can fail first, a red commit takes it out with its rows still passing, as the last two bumps did.
  - A note that a removal closes loses its entry in `docs/backlog/docs/spinel-notes.md.md` in the same commit. That entry is not moved at planning, since the request names no backlog item.
- New support:
  - Each support the request names is first confirmed at the new pin with a reduced probe.
  - It is adopted only where the code gets simpler, with a row that fails before the rewrite.
  - It is never adopted where it costs allocations past a budget, a warning, or an analysis round. A candidate left in place is listed in the design with its reason.
- Every Where line gives the lines at planning (f9cbd81f).
- No item moves: the bump comes from the request alone.
- Order, as the user chose it: on track A after containers-log-view, containers-log-grep, and finder-wide (`docs/sprints/sprint.20261209T091140Z.md` to 091142Z), and before the deferred sprint (`docs/sprints/sprint.20261203T220602Z.md`). It is recorded in the order line of `docs/queue-feature.md` and in a Decisions bullet there.

## Risks

- The three log and finder sprints touch the containers plugin, the finder, the float painter, and the plugin API. So the bump starts from main after finder-wide merges, and its Where lines may move.
- The toolchain under tmp/.toolchain and the checkout under tmp/.spinel are shared by the main checkout's worktrees. Rebuilding them at the new pin changes them for every running delivery.
- An adoption on a key path can raise the allocations per key. The benchmark budgets decide, and such an adoption is left out.
- The new pin may bring more failures than one contributor start closes. The contributor adds a task for each failure. Anything left open goes whole to `docs/sprints/deferred.md`, and the pin and its fixes land together.
