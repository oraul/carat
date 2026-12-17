# Design

## Context

- main is at 0eb84d12 (2026-12-17): deferred merged (#431) right after use-case-readers-plugins (#430, dd15f98e). SPINEL_REF (Makefile:22) is 22c7b3d31bb98d5a77fa637f91d336e591135688, moved there by spinel-bump-three (#427, 2dbe9675, 2026-12-16).
- spinel-bump-three is the recipe: its plan change `openspec/changes/archive/2026-12-10-plan-spinel-bump-three`, and its delivery `openspec/changes/archive/2026-12-16-spinel-bump-three` (plan.md, design.md, tasks.md, pr.md). Its design records, at 22c7b3d3:
  - the gate (analysis-budget ratios 3.99 and 4.95 against 4.4 and 6.2, metrics-compare passing, the slowest verify step tools-test at 457 s);
  - the workarounds kept: Mode.visual_kind, Utf8.boundary, Utf8.lower and the explorer tree's lower, the records' super() and writer stores, LineSplice, SPINEL_SLAB_HUGE, SmokeEditorTest.plain_run, FakeContainers#keep, DiskFiles#read_open, ListTree#listing, and the open notes' workarounds;
  - the adoptions: Array#join in Keymap#group_key, every other candidate left with its reason.
- At 0eb84d12 the private submit signed with the base Domain::AsyncTask still stands in CommandContainers (carat/adapters/command_containers.rb:53), InputController, ReadingRebuild, and FakeContainers; spinel-bump-three removed it only from PluginTasks and GitRequests, which now call `@tasks.submit(job)` with a ProgramJob (carat/use_cases/plugins/git_requests.rb:83 and :103).
- What the user saw: with a newer Spinel, the build stopped on a slot "where the slot was Carat::UseCases::ProgramJob (two kinds meet: untyped)", next to `::AsyncTask`. At 22c7b3d3, make build passes here and make widen-origins prints no "two kinds meet" line, so the red only shows at the new pin.

## Decisions

- One change, no split, five tasks. Tasks 1 to 4 follow spinel-bump-three's order: the pin, the notes, the workarounds, the new support.
  - Task 5, the ProgramJob and AsyncTask slot, is delivered inside task 1 right after the pin moves and before its make check, as spinel-bump-three's task 5 was. Its red is a row that fails at the new pin, for example the widen guard of make build or make widen-origins on that slot.
  - If the delivered pin no longer widens the slot, the task records what make widen-origins prints there and says so.
- The target is the newest commit of Spinel's default branch at delivery. The contributor confirms it and records it in the design; 26bc71e3 (17:00Z on 2026-12-17) is named only as the lower bound.
- The gate is spinel-bump-three's:
  - make analysis-budget and make metrics-compare pass at the new pin with their bounds as they stand;
  - every verify step takes 600 s or less;
  - each figure is recorded in the design with its pin.
  - Otherwise SPINEL_REF stays at 22c7b3d3, the regression goes to docs/deferred.md with its figures at both pins, and the run stops to ask the user.
- Never a raised budget, ratio, cap, or guard, a skipped or quarantined test, a lost assertion, CRuby, an older pin, or a fork pin. The slot is never hidden by scoping the widen guard, loosening --strict-rbs, or declaring it untyped.
- Nothing is sent to Spinel or its maintainers (the user's decision of 2026-12-14). A Spinel-side finding goes to docs/spinel-notes.md or docs/deferred.md.
- The delivery measures the new pin with its own toolchain in its worktree (real tmp/.toolchain and tmp/.spinel there, the main checkout's read only), as spinel-bump-three's design says. It rebuilds the shared toolchain only when no other delivery is compiling.
- Task 2 also measures again the upstream probes of docs/deferred.md (U1, U2, S1 to S5), whose Site lines and bands name 22c7b3d3, as spinel-bump-three's task 10.5 did.
- Task 3 starts from the workarounds spinel-bump-three kept and adds the private submits of the base still standing. Task 4 judges the support that landed after 22c7b3d3, read at delivery from Spinel's log, since the plan names no fixed target.
- Every Where line gives the lines at 0eb84d12.
- Order, the user's: spinel-bump-four is delivered next, before use-case-readers-language and the rest of its chain, which keep their order after it. It is recorded in a Decisions bullet of `docs/queue-feature.md`, the file that holds the delivery order, as plan-tools-test-speed recorded its own. The bullet of spinel-bump-three there loses "the last bump" and says it merged.
- No item moves: no queue line, backlog entry, or deferred entry holds the bump.
- No security item is in the request, so none comes first.

## Risks

- The new pin may bring more failures than the ProgramJob slot. The contributor adds a task for each, each with a row that fails at the new pin first. The bump is not merged half done.
- The slot may be one of several where a subclass of AsyncTask meets its base: the private submits of CommandContainers, InputController, ReadingRebuild, and FakeContainers, and AsyncPort#submit with its overrides. The fix covers what the new pin widens and the design names each.
- The analysis of the new pin may be slower, as 5d4a2888's was for spinel-bump-three. The gate decides, and nothing is raised to fit.
- Spinel's default branch moves every hour. The gate holds only for the commit it measured, so the pin is the commit measured.
