# Proposal: plan build-repeats and amend the build-time sprints

## Why

On 2026-12-13 the user asked: "Invoke a council to do a full analysis of bottlenecks and make a plan for improving the building issues that we have." A read-only council (four analysts, three proposers, a judge, nothing compiled) found, at Spinel d6d4a5f0 on main 5acf28a4:

- Spinel's whole-program analysis is 81 to 84 percent of a warm compile. It is single-threaded and cached nowhere between compiles, so a one-line edit pays about 92 s on the runner and every root has a floor of about 28 s.
- carat runs that analysis far more often than it needs to:
  - the tdd proof proves (commit, command) pairs again that it already proved;
  - a compile refused by --strict-rbs is compiled a second time;
  - make diagnose analyzes every root again (about 270 s in verify);
  - generators-check runs test-build again in a copy of the tree;
  - the tests and CI's single job run one after another on 4 cores.
- At 5d4a2888 every pass that infers types costs about 10x more, with the same call counts.
- Typing is not a speed lever: four RBS sprints won no analysis time beyond noise.

The user took all four recommended decisions: "Plan and run it now", "Approve all", "After root-cause, gated", and "Yes, if measured". The deliver workflow delivers sprint files, so this plan writes them.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261213T160208Z.md`, build-repeats (5 tasks, change build-repeats, branch chore/build-repeats):
  - the tdd proof memoized, with at most 2 proofs at once;
  - make diagnose's live legs folded into the compiles that already run, and diagnose taken out of the stages and verify;
  - the tests run 4 at a time;
  - generators-check as a second CI job;
  - a guard against an analysis regression on a bump.
- Amend four planned sprints:
  - rbs-strict (`110416Z`) records its rows at d6d4a5f0 and gains a row that the runner is never compiled again without --strict-rbs.
  - compile-root-cause (`110417Z`) starts at d6d4a5f0, gains the user's measurements and the bisect, and gains a task 5: shards, only if measured.
  - Spinel bump three (`20261210T134632Z`) moves after root cause and is gated by build-repeats' guard and the 600 s verify limit.
  - make-test-workflow (`110418Z`) stays last and drops what build-repeats covers.
- Rewrite track A's order in `docs/queue-feature.md`, which stays within its byte budget.

## Out of scope

- Any delivery, measurement, or code change. The sprints do those.
- rbs-tests (`110411Z`), which is being delivered, and every other sprint file.
- Backlog and queue items: none holds this work, so none moves.
- The entries of `docs/sprints/deferred.md`, which stay deferred.

## Impact

- One new sprint file and four amended ones under `docs/sprints/`, and `docs/queue-feature.md`.
- No delta specs (`skip_specs: true`).
