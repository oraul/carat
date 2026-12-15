# Proposal: make-test-workflow, the plan of sprint 20261211T110418Z

## Why

This plan was a sprint file until the user dropped that directory on 2026-12-14; plans-into-changes moved it here, its text as it was, so the change that delivers it holds it. The user's words of 2026-12-11: "why make test one doesn't get the cached compile" and "After do an analysis in how to improve the test"; on 2026-12-14 "Put the make test workflow before spinel bump", and on 2026-12-15 "After make test put rbs escape".

Where the plan was written (2026-12-11, pin d6d4a5f0) a make test-one of one test took 36 to 43 s, 90 percent of it Spinel's analysis. compile-root-cause and narrow-loads since cut what a test loads, and at the start of this delivery (main 888a1df0, pin d6d4a5f0) the same command takes 4 to 6 s, the analysis 3.8 s of it. Every figure of the plan is measured again here, and the design names the pin and the load of the machine of each.

## What Changes

The plan is `openspec/changes/make-test-workflow/plan.md`, 6 tasks, delivered on branch chore/make-test-workflow in six themes by the code they touch:

- theme 1, plan task 1: a measurement, tools/test_timing.sh and make test-timing, with the seconds of each test, each part of the suite, the phases of make test-one, and the count of assertions of every test, so the later themes prove none was lost;
- theme 2, plan task 2: tools/up_to_date.sh, the check that a binary is current for everything its program loads (Spinel's load graph, which takes 50 ms), and make test-one skipping a compile nothing changed, with the guarantee kept that no stale binary runs after a failed or warned compile;
- theme 3, plan task 4: the same check in every compile of the Makefile (dev-build, the shards of test-build, bench-budget, types, gen-config), and the duplicated or needless steps of the review;
- theme 4, plan task 3: make test-one running the named test from an up-to-date runner shard;
- theme 5, plan task 5: the gains the measurement names in the test suite, the tools tests, and the generators check, each with a row that fails before it;
- theme 6, plan task 6: the workflow's own steps proposed with numbers; a change to deliver.js or tools/workflow.sh waits for the user's approval, and one not approved goes whole to docs/deferred.md.

The documented commands (docs/conventions.md, docs/workflow.md) change with the commands, in the same themes. Verify and CI keep the full tools-test and every check stage: nothing is skipped, no assertion, ratio, or budget is loosened. It changes no editor behavior, so `.openspec.yaml` holds `skip_specs: true`.
