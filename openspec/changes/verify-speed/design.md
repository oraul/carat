# Design

## Context

- main is at de2e10e7 (tools-test-speed #422, make-test-workflow #424, and rbs-escapes #425 are in) and Spinel is pinned at d6d4a5f0, the toolchain of the worktree; every figure below names that pin and was measured on this machine, four cores, 15 GB.
- The plan is `openspec/changes/verify-speed/plan.md`, six tasks (the council's ranks 2, 4, 5, 7, 9, and 10), delivered as eight themes by the code they touch, one contributor start a theme, each test first: the verify order (task 1, the reorder), the proof overlap (task 1, the measured part), the CI job of tools (task 2), generators-check in the stages (task 3), the text scan of the push preflight (task 3), the joint compile target (task 4), the memo of gone verdicts (task 5), and the cache prune (task 6).
- The rows of the workflow (deliver.js, workflow.sh) are groups of tools/workflow_test.sh, named by task; the rows of CI, the Makefile, the design, and the docs are groups of one new script, tools/verify_speed_test.sh, run as rows of tools/tools_test.sh, as tools/tools_speed_test.sh was for its change. The script is created by the first theme that needs it.
- The stages a verify runs, and the steps of the push, are those of main's copy of tools/workflow.sh and tools/gates.sh (Prepare copies them), so a change to `workflow.sh stages` or to `preflight push` takes effect for the deliveries after this one is merged; the rows prove it in fixtures.

## The user's decisions for this change

- Nothing is skipped, narrowed, or checked less. No budget, ratio, or guard is loosened: ANALYSIS_RATIO 4.4, ANALYSIS_RATIO_RUNNER 6.2, the 600 s guard of the runner, the 800 s stage ceiling, the 450 s warning line, the escape ratchet (tools/escape_budget.txt), and every budget stay as they are. Verify and CI keep the whole tools-test, metrics, and the release build. The timed upstream-* probes stay where they run.
- Rank 6 of the council, scoping the timed upstream-* probes by path, awaits the user. It narrows when a check runs, so it is not done here, and nothing in this change depends on it. Every task below that the council conditioned on it (the overlap of the proof with the compiles, the joint compile target) is conditioned here on a measurement instead, and on the timed probes never running beside either.
- Task 6, the cache prune, is built exactly as its Accepted-when line says (N from measured figures, refused while any compile runs, refused on noatime, never the directory itself or anything outside it, the tools-test rows first), but by the user's decision of 2026-12-15 ("I will say when to sweep") it runs only when the user asks for it by hand. deliver.js's Prepare step does not run it, and no other automatic step of the workflow does: a row fails if Prepare or any step of deliver.js, or any step of tools/workflow.sh, calls it. The plan's Prepare and flow2 part of that line is replaced by that row. docs/conventions.md's table and `make help` say it is by hand.
- A test that runs spinel or spin puts the toolchain on its own PATH (PATH="${PREFIX:-$root/tmp/.toolchain}/bin:$PATH", as tools/rbs_strict_test.sh does).
- Nothing is sent to Spinel or its maintainers. Spinel-only levers and rank 8 stay in docs/deferred.md as the council found them.

## Where the plan's lines are at main de2e10e7

The Where lines of the plan were written at 888a1df0; make-test-workflow and rbs-escapes moved them. Read again at de2e10e7:

- .claude/workflows/deliver.js: tddStart :108, tddWait :119, stageStart :132, tddProof :511, stageRun :537, verify :555 (the stages step, each stage in turn, the tdd proof after the last), verifyFixed :597, the Verify phase's loop of 3 attempts :645, the push commands :680 and :715.
- tools/workflow.sh: runs_at :167, the memo (MEMO :195, toolchain_key :199, recorded :211, record :219), prove_gone :295, pr :471, preflight :518, stages :558.
- Makefile: SPINEL_CACHE_DIR :66, dev_compile :244, CHECK_STAGES :283, FAST_STAGES :293, dev-build :460, test-build :488, test-one :504, bench-budget :591, metrics :597, tools-test :659, generators-check :680, check-stage :693, help :747.
- .github/workflows/ci.yml: job checks :23 (Scope :49, Resolve the Spinel commit :64, the toolchain restore :69 and its build on a miss :81, Docs lint :121, Fetch the Spinel source at the pin :129, Tools :137, the compiles from :148), job generators :210, job spin :315.
- tools/tools_test.sh: the seven upstream probes :238 to :244 (rows of the spinel pin test, started first and alone by tools/job_pool.sh pool_timed), the ci workflows rows from :376.
- tools/workflow_test.sh: flow2 :403, the stages group :374, the stage groups from :4421 (stage-start, stage-wait, stage-still, stage-ceiling, stage-head, stage-tdd-kept, stage-docs, stage-seconds, stage-flag), tdd-detached :2350.
- docs/workflow.md step 4 (Verify) and step 5 (Ship); docs/conventions.md's command table and its CI paragraph.

## Theme 1: the stage that failed runs first

verify() keeps the name of the stage that failed the last pass in a variable of the script (`failedStage`). The next pass runs that stage first at its new head, then every other stage of the list in the list's order, then the proof; the pass passes only when every stage of the list passed at that one head, so a stage that passed at an older head runs again, and the stage that failed, when it passes first, counts as its run at that head and runs no second time. A stage that fails again ends the pass at once, so a fix that fails again gets its verdict before the stages it did not touch run. The name is dropped when a pass passes its stages, and a failed proof (a refusal, not a stage) leaves the order of the list. The ceiling, the waits, the warning line, and the stage list are untouched.

## Theme 2: the proof overlapping the compile stages

Whether the detached tdd proof may start when verify starts, and be waited on after the compile stages and before tools-test (the one stage that runs timed upstream-* probes), is decided by measurement, never assumed. The measurement protocol, at the pin, at least three runs each, with the machine's load (the one-minute load average read before each run) recorded:

- the seconds of the compile stages (build, dev-build, test-build, bench-budget) and of the whole pass, alone and with the proof's load beside the compile stages;
- the analysis milliseconds and the ratio of bin/carat.rb and of each shard of the runner against their bounds (4.4 and 6.2), and whether the ANALYSIS_MS warning or metrics' time warning fires, in both layouts;
- the ratios of the seven upstream probes, which run only in tools-test, after the proof is waited on in the overlapped layout and so never beside it.

The proof's load is two proofs at once (`tdd` runs at most 2), each compiling a test with `make test-one` and running it; the real proof is the workflow's alone and is never started from here (the guard refuses it), so its load is reproduced by two loops of make test-one in scratch copies, outside the worktree. When the overlap moves any probe's ratio or any analysis ratio toward its bound, or makes it vary more, or fires a warning the serial layout does not, the delivery keeps the reorder only, leaves the proof where it runs today, and records the figures here. The figures are recorded in the section "Overlap figures" below by the task that measures them.

## Theme 3: tools as a CI job

The job tools is a copy of the setup of checks that needs it (Scope, the Spinel commit, the toolchain restore and its build on a miss, the source at the pin) with the step Tools, make tools-test, under the same `if:`; checks loses only its Tools step; spin needs checks, generators, and tools, runs whatever they say, and fails unless all three succeeded; branch protection still requires spin alone. The list of every step of ci.yml before and after is recorded below by the task, to show nothing is checked less.

## Theme 4 and 5: what fails only in CI

generators-check joins the stages of `workflow.sh stages` when the diff touches tools/new.sh, tools/generators_check.sh, tools/spinel/gen_respond_to_tables.rb, or the golden examples the generators write from (docs/examples.md), in the code list after test-run and in the tools list alike, and never otherwise; every stage of today's lists stays. The preflight of the push runs main's tools/pr_scan.sh on the title and body of the change's pr.md and the commits from BASE to HEAD, as the scan workflow does after the push; it never runs the text it scans (the text goes in the environment only).

## Theme 6: the joint compile target

Applied only after theme 2 is measured and only when no timed probe can run beside it; the figures decide, as for theme 2, and a target that moves a ratio toward its bound, or fires the ANALYSIS_MS warning or metrics' time warning where the serial run does not, goes whole to docs/deferred.md.

## Theme 7: gone verdicts

The memo of tools/workflow.sh keys a gone verdict by commit, the normalized command, the sha256 of tmp/.toolchain/bin/spinel, and the pin, under a kind of its own so a gone verdict and a test verdict of the same commit and command never read each other; only a clean search that found nothing (exit 1) is stored; a worktree with uncommitted changes neither reads nor writes it.

## Theme 8: the cache prune

A make target (named cache-prune) that removes the objects of SPINEL_CACHE_DIR whose access time is older than N days; by hand only, never from an automatic step.

## Overlap figures

(recorded by task 2.1)

## Figures of the later themes

(recorded by the tasks that measure them)
