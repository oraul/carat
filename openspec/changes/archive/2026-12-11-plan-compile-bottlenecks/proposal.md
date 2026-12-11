# Proposal: plan full RBS coverage, the compile root cause, and the Makefile and test workflow

## Why

On 2026-12-11 the user asked why carat takes so long to build a file, and for an analysis of the compile bottlenecks once the Spinel bump merges: "the task is to find the bottlenecks and improve the code compilation". Later the same day the user asked for more:

- the root cause, not a list of symptoms;
- an analysis of the test suite;
- the test workflow as its own delivery ("why make test one doesn't get the cached compile");
- full RBS coverage ("Let's focus on full RBS");
- strict signatures in every compile ("And make strict the RBs, so this way we avoid forgetting things").

The Spinel bump to 5d4a2888 records an analysis regression in its own baseline: the runner takes 643 s against 179 s at d6d4a5f0, and one test 122 s against 59 s. The user merges it knowingly and puts the typing first: "run in parallel the full RBS and before finishes, merge the main (the bump version)". The deliver workflow delivers sprint files, so this plan writes the work into them.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add nine sprint files, in the user's order:
  - `docs/sprints/sprint.20261211T110410Z.md`, rbs-foundations (5 tasks): a make target that prints the bump's baseline rows, the count of where widened slots start (test/ and its helpers against carat's code), a guard that fails every compile on a widening or a strict-rbs error inside a clean scope, a reason required on every untyped and counted, and the test harness, test support, and doubles typed; it runs beside the bump on d6d4a5f0 and merges main with the bump before it finishes.
  - `110411Z`, rbs-tests (2 tasks): every method of test/, bench/, and bin/ signed and the lint rule widened to them, and no widened slot starting in a test program.
  - `110412Z` to `110415Z`, rbs-domain, rbs-use-cases (with the ports), rbs-adapters (with the drivers), and rbs-plugins (with the plugin API and carat.rb), 2 tasks each: every widened slot of the layer typed, then every signature the code contradicts fixed, each layer added to the guard's scopes once it is clean.
  - `110416Z`, rbs-strict (2 tasks): --strict-rbs and the --warn-widen failure on for the whole program in every compile, and the figures the typing won back written into the notes and the conventions.
  - `110417Z`, compile-root-cause (4 tasks): the root cause with Spinel's reports and a measurement of each candidate, narrower loads per test program, the constructs that make the analysis balloon, and the requests only Spinel can answer, recorded in the deferred list.
  - `110418Z`, make-test-workflow (6 tasks): the test suite measured part by part, test-one skipping an unchanged compile while no stale binary ever runs, test-one from an up-to-date runner, a review of every build and test rule, a faster suite with every assertion kept, and the workflow's own step changes proposed with numbers.
- Queue them on track A of `docs/queue-feature.md`, after Spinel bump three and before the deferred sprint.
- Add the one entry the user approved to `docs/sprints/deferred.md`: "Accept a settled title that carries its finding".

## Out of scope

- Any delivery, measurement, or code change. The sprints do those.
- Backlog and queue items. No queue line or backlog entry holds this work, so none moves.
- The other entries of `docs/sprints/deferred.md`, which stay deferred.
- Any sprint file already written.

## Impact

- Nine new sprint files under `docs/sprints/`, plus `docs/queue-feature.md` and `docs/sprints/deferred.md`.
- No delta specs (`skip_specs: true`).
