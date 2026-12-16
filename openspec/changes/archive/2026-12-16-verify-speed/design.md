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

Outcome: the figures say drop. The proof stays after the last stage, where it runs today; the tasks 2.2 to 2.6 first written for the overlap (the start with the first stage, the wait before tools-test, the failures, the probe rule, the kept list) are replaced by three that keep it so: verify says in its report where the proof runs (2.2), docs/workflow.md says it and why (2.3), and docs/deferred.md holds the overlap with its figures to be measured again after rank 6 (2.4). The plan allows this outcome ("the delivery keeps (a) only, leaves the proof where it runs today, and records the figures").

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

- The target is `make cache-prune`, a line of `tools/cache_prune.sh DIR DAYS` with `SPINEL_CACHE_DIR` and `CACHE_DAYS` (default 7, the N of the cache figures). An object is a regular file `objects/XX/NAME.o` of the cache; the cache directory, its objects directory and their subdirectories stay, and nothing else is removed (a file beside objects or deeper, a link, whatever a link leads to). A link to the cache is the cache (the worktrees of a delivery link build/spinel-cache), its objects directory must be no link, and the root of the machine is refused.
- A compile that uses the cache is read from /proc: a process named spin, spinel, a C compiler, or one of the tools a compile runs, whose cache is the directory by the same rule Spinel reads (SPINEL_CACHE_DIR, else XDG_CACHE_HOME/spinel, else HOME/.cache/spinel), or whose environment cannot be read, which may use it. There is no lock every compile path takes, and a process scan finds the compile of any worktree. It is read before the list is made and again before anything is removed; a compile that starts after that only finds an object gone, a miss it compiles, as when Spinel's own prune takes one.
- The access time is the one the kernel keeps: noatime refuses (the table of mounts is /proc/self/mountinfo, the longest mount point that holds the cache deciding, `CACHE_PRUNE_MOUNTINFO` naming another table for the tools tests), and relatime, which moves an access time forward at most once a day, makes the cutoff N and one more day, said on a line of its own. Spinel's hit sets the time of its object with utime, which sets it whatever the options say, so a compile's hits are never the objects the prune takes.
- A failure is no prune: N is at most five digits (99999 days), so the minutes the cutoff is made of cannot overflow find, a find that fails (the list is not made) or an rm that fails (an object stays) ends the run with status 1 and a line that says it failed, and the count of removed objects is said only after the rm passed (review finding: The prune ignores a failed find or rm and still reports removed N and exits 0).
- Nothing calls it: not deliver.js (Prepare only links the shared cache), not a step of tools/workflow.sh, not CI, not a stage list, not a prerequisite; a row of tools/verify_speed_test.sh (prune-by-hand) fails if any does, and docs/workflow.md, docs/conventions.md, and `make help` say it is by hand. The plan's CLAUDE.md line is left out: CLAUDE.md lists the commands a workflow runs and is held to 4 KiB, and a command the user alone runs is in the table of docs/conventions.md.

## Overlap figures

Recorded by task 2.1, measured on 2026-12-16 on this machine (four cores, 15 GB), at Spinel d6d4a5f0 and main de2e10e7, in a copy of the worktree outside it, with a compile cache of its own, warm.

- pin: Spinel d6d4a5f0, four cores, 15 GB, the toolchain of the worktree
- layouts: serial is the pass of today (the stages of a code change in the order of the list, build, docs-lint, dev-build, test-build, test-run, bench-budget, metrics, then the proof alone); overlap starts the proof with the first stage and waits on it after metrics, before tools-test; a run of each layout builds from an empty build directory, the compile cache warm from one unrecorded run first (it took 381 s of stages and 115 s of proof, cold), and the runs alternate serial, overlap, serial, overlap, serial, overlap
- method: the proof is the workflow's alone and is never started from here (the guard refuses it), so its load is two loops of make test-one, each in a clone of its own, four tests a loop (adapters_hover, adapters_key_decoder, domain_buffer, adapters_key_decoder, the compile of one test alone, 5 to 35 s each), as the proof runs two at once: 93 to 106 s alone, the council's 2.1 min a pass; the seconds are those up to the start of tools-test plus the proof, tools-test and gates standing after the wait in both layouts, so they are the same and are not measured; in a run the stages are the make check-stage steps; the load is the one-minute load average read before the run, which holds the tail of the run before it; the seven probes run alone one after another where tools-test starts them, in both layouts, and the ratios are the ones the pin test judges, read as it computes them
- rule: written before the overlapped runs were read; the overlap is kept when, for each of the nine series (the seven probes and the two analysis ratios), the worst margin of its three runs (the distance to the nearest edge of its band, or to its bound) falls short of the serial runs' by no more than the noise (the larger of 5 percent of the band and the spread of the three serial runs), its spread is no more than twice the serial spread plus 5 percent of the band, and no warning fires in the overlap runs that the serial runs do not fire; otherwise the delivery keeps the reorder only, leaves the proof where it runs today, and records the figures
- proof: in the serial runs the seconds of the proof alone, in the overlap runs the seconds the pass waited on it after metrics
- run serial 1: load 1.79, stages 325 s, proof 93 s, pass 418 s, warnings fired
- run serial 2: load 1.09, stages 327 s, proof 100 s, pass 428 s, warnings fired
- run serial 3: load 1.08, stages 334 s, proof 106 s, pass 440 s, warnings fired
- run overlap 1: load 1.55, stages 378 s, proof 0 s, pass 378 s, warnings fired
- run overlap 2: load 1.33, stages 343 s, proof 0 s, pass 343 s, warnings fired
- run overlap 3: load 1.95, stages 334 s, proof 0 s, pass 334 s, warnings fired
- ratio bin/carat.rb: bound 4.4, serial 3.38 3.71 4.20, overlap 3.83 3.81 3.67
- ratio runner: bound 6.2, serial 4.25 4.57 4.69, overlap 4.96 4.61 4.80
- probe upstream-cache: band 0.5 to 2.0, serial 0.81 1.13 0.95, overlap 1.11 1.03 1.00
- probe upstream-regression: band 0.5 to 2.0, serial 1.18 0.96 0.87, overlap 1.03 1.14 0.99
- probe upstream-sga: band 0.7 to 2.0, serial 1.55 1.55 1.46, overlap 1.56 1.72 1.78
- probe upstream-handed: band 0.8 to 2.2, serial 1.24 1.34 1.26, overlap 1.21 1.29 1.11
- probe upstream-miscompile: band 1 to 1, serial 1 1 1, overlap 1 1 1
- probe upstream-seeds: band 2.0 to 2.7, serial 2.33 2.33 2.33, overlap 2.33 2.33 2.33
- probe upstream-reachable: band 2.5 to 6.0, serial 4.19 3.43 3.89, overlap 4.69 3.76 4.61
- seconds: a serial pass up to tools-test took 418, 428, and 440 s (429 s on average, 330 s of stages and 100 s of proof), an overlapped one 378, 343, and 334 s (352 s on average), 77 s less, the proof finished before the stages did in all three; the cost sits in the stages, which took 378, 343, and 334 s against 325, 327, and 334 s, build 94 to 104 s against 72 to 77 s, test-build up to 72 s against 56 to 63 s
- analysis: bin/carat.rb analysed in 27.1, 26.9, and 27.6 s serial and 32.5, 27.4, and 24.1 s overlapped; the four shards of the runner in 42 to 46 s serial and 54 to 62 s overlapped (the shards compile side by side, so they alone run at the load of four compiles: both layouts exceed the ANALYSIS_MS line of 30000 ms on the runner's shards, a warning, never a failure)
- warnings: the ANALYSIS_MS warning fired on the four shards in every run of both layouts and, in the first overlapped run, on bin/carat.rb as well (32.5 s); metrics' time warning fired in none; no budget failed and no ratio went over its bound in any run
- reading: the overlap saves 77 s a pass when the proof is 100 s and costs the compile stages 10 to 30 s each; by the rule two series moved toward their bounds beyond the noise of the serial runs, upstream-sga (1.72 and 1.78 against 1.46 to 1.55, toward its bound of 2.0, a worst margin of 0.22 against 0.45) and upstream-handed (1.11 and 1.21 against 1.24 to 1.34, toward its edge of 0.8, a margin of 0.31 against 0.44), although the probes run alone, after the wait, in both layouts; the other seven series stayed within their noise (the runner's ratio 4.96 against 4.69 at most, margins 1.24 against 1.51); the probes are timed, upstream-reachable has failed once under load, and a ratio near its bound is a failing pull request, so 77 s a pass does not buy that risk, and three runs cannot tell a cause from a drift of the machine, so the figures are kept to be measured again
- verdict: drop

The verdict is drop: the delivery keeps the reorder of theme 1, leaves the proof after the last stage, where it runs today, and keeps the check stages' timings as they were. Overlapping the proof with the compile stages awaits rank 6, scoping the timed upstream-* probes by path (itself awaiting the user), after which the measurement is made again with this protocol; docs/workflow.md says the proof runs after the last stage.

## CI steps before and after

Theme 3 moves one step to a job of its own and joins the three jobs in spin; every step of ci.yml before is a step after, in the job it was in, the step Tools in the new job tools, and the setup the job tools needs (the checkout, the base's scope decision, the Spinel commit, the toolchain and its cold build without Ruby, the source of Spinel at the pin) is a copy of checks' steps under the same if:, so the job tools runs make tools-test when the scope says the tools tests run, as the step did. The job checks keeps the step that fetches the source of Spinel, as the plan says; the job tools fetches its own, since a job has no other's files.

- before checks: Check out carat
- before checks: Scope
- before checks: Resolve the Spinel commit
- before checks: Restore the toolchain from cache
- before checks: Build and install the toolchain without Ruby
- before checks: Restore the compile cache
- before checks: Doctor
- before checks: No CRuby
- before checks: Docs lint
- before checks: Fetch the Spinel source at the pin
- before checks: Tools
- before checks: Build the editor for the smoke test
- before checks: Generated config is current
- before checks: Compile the tests
- before checks: Test
- before checks: Allocation budget
- before checks: Measure
- before checks: Restore the measurement of main
- before checks: Compare with main
- before generators: Check out carat
- before generators: Scope
- before generators: Resolve the Spinel commit
- before generators: Restore the toolchain from cache
- before generators: Build and install the toolchain without Ruby
- before generators: Restore the compile cache
- before generators: Doctor
- before generators: Build the editor for the smoke test
- before generators: Generators
- before spin: Both jobs succeeded
- after checks: Check out carat
- after checks: Scope
- after checks: Resolve the Spinel commit
- after checks: Restore the toolchain from cache
- after checks: Build and install the toolchain without Ruby
- after checks: Restore the compile cache
- after checks: Doctor
- after checks: No CRuby
- after checks: Docs lint
- after checks: Fetch the Spinel source at the pin
- after checks: Build the editor for the smoke test
- after checks: Generated config is current
- after checks: Compile the tests
- after checks: Test
- after checks: Allocation budget
- after checks: Measure
- after checks: Restore the measurement of main
- after checks: Compare with main
- after generators: Check out carat
- after generators: Scope
- after generators: Resolve the Spinel commit
- after generators: Restore the toolchain from cache
- after generators: Build and install the toolchain without Ruby
- after generators: Restore the compile cache
- after generators: Doctor
- after generators: Build the editor for the smoke test
- after generators: Generators
- after tools: Check out carat
- after tools: Scope
- after tools: Resolve the Spinel commit
- after tools: Restore the toolchain from cache
- after tools: Build and install the toolchain without Ruby
- after tools: Fetch the Spinel source at the pin
- after tools: Tools
- after spin: All three jobs succeeded

Before, measured on 2026-12-16 from the four newest ordinary pull request runs of ci.yml that passed (read from their jobs and steps through the API; the seconds are a job's own, from its start to its end, and spin's is counted from the start of the run to the end of spin):

- before run 1: branch chore/rbs-escapes, checks 790 s, Tools step 468 s, generators 237 s, spin 799 s after the run started
- before run 2: branch chore/make-test-workflow, checks 832 s, Tools step 504 s, generators 328 s, spin 840 s after the run started
- before run 3: branch chore/tools-test-speed, checks 722 s, Tools step 407 s, generators 229 s, spin 730 s after the run started
- before run 4: branch chore/cf-solve-notes, checks 605 s, Tools step 352 s, generators 222 s, spin 612 s after the run started

The Tools step took 56 to 61 percent of the job checks (468 of 790, 504 of 832, 407 of 722, 352 of 605 s). What the jobs side by side give, inferred from those figures and not measured: checks is the job less its Tools step, the job tools is the Tools step and the 13 s of setup steps of run 1 (the job's start, the checkout, the scope, the Spinel commit, the toolchain restore, the source at the pin), and spin follows the later of the two by the seconds it took after checks before; the runner's extra minutes are the setup of the second job, and the generators job, 222 to 328 s, is the shortest of the three and never the last:

- inferred after run 1: checks 322 s, tools 481 s, spin 490 s
- inferred after run 2: checks 328 s, tools 517 s, spin 525 s
- inferred after run 3: checks 315 s, tools 420 s, spin 428 s
- inferred after run 4: checks 253 s, tools 365 s, spin 372 s
- after: read from the check runs of this pull request and of one ordinary pull request after it, and recorded in the body of this pull request, since the job exists only once the pull request runs it

## Figures of the later themes

(recorded by the tasks that measure them)

## generators-check in the stages

The CI reds the council counted that the local stages did not catch, read from the logs of the jobs, and the rule that catches each now:

- red 1: job 151181277799, generators-check on rbs-tests: `make lint` failed in the copy of the tree because the inline RBS rule, widened to test/ by that change, found two unsigned methods in the test the generator wrote (test/probe_test.rb); caught by the path test/lint.rb (the squash commit of that change touched test/lint.rb, 219 lines, and tools/new.sh), a path the plan does not name and this change adds to the rule, since the log of the job puts the root of the red in the rule and not in the generator
- red 2: job 151203249711, generators-check on rbs-tests: `make test-one` of test/lint.rb printed five Spinel warnings, unresolved calls on a poly receiver at test/lint.rb lines 1477 to 2061, and the build refused them; caught by the same path, test/lint.rb, which that change edited
- red 3: the text job (the scan) on readme-demo: the title, body, or a commit of the pull request held text CLAUDE.md forbids; caught by the scan of preflight push, which runs the script of the job on the same text (tools/pr_scan.sh, main's copy) before the push, so it is read there and no longer after it
- the paths of the rule: tools/new.sh, tools/generators_check.sh, tools/spinel/gen_respond_to_tables.rb, docs/examples.md (the page of the golden examples the generators write from), and test/lint.rb; the golden files themselves are not in it, since the generators write from the templates inside tools/new.sh and not from the files, and a change of a golden file is compiled and tested by test-build and test-run
- the Makefile: not in the rule, because a Makefile change already runs every stage but this one, the copy of the generators runs the Makefile's own targets (gen-config, lint, test-build, test-run) so the rest of the stages exercise the same recipes, neither red came from a recipe, and putting it in would add minutes to every change of a recipe; the rule is widened later by a red it would have caught, not by a guess
- the seconds generators-check adds, `make generators-check CARAT_BIN=build/dev/carat` at the pin (Spinel d6d4a5f0) in this worktree, alone, with the compile cache warm for the units of the copy (the council measured 144 to 233 s, on a cold cache or on the runner); the load is the one-minute load average read before each run, which the first run shared with the tail of another compile and the three runs with a few short shell tests of this change
- run 1: 132 s, load 5.02, Spinel d6d4a5f0
- run 2: 140 s, load 2.24, Spinel d6d4a5f0
- run 3: 138 s, load 1.91, Spinel d6d4a5f0
- adds: 132 to 140 s a pass where it runs

## Joint figures

Recorded by task 6.1, measured on 2026-12-16 on this machine (four cores, 15 GB), at Spinel d6d4a5f0 and main de2e10e7, in a copy of the worktree outside it, with a compile cache of its own, warm from one unrecorded run first (85 s, cold). The two layouts alternate, serial and joint, three runs each, and nothing else of mine ran beside them.

- pin: Spinel d6d4a5f0, four cores, 15 GB, the toolchain of the worktree
- layouts: serial is make dev-build and then make bench-budget, the two stages of a verify pass one after the other; joint is make -j 2 of the two, their output kept apart per target (the form the target takes); a run begins by removing build/dev and build/bench, so both compile (the units come from the warm cache, the analysis and the C of what changed run), and its seconds are the wall seconds of the whole, bench-budget's allocation runs included
- rule: written while the runs were under way and before the verdict was read, its numbers those of the plan and of tools/metrics.sh; the joint target is applied when, all together, the worst ratio of bin/carat.rb in the joint runs (the bound less the largest ratio is its margin) exceeds the serial runs' by no more than the noise (the larger of 5 percent of the bound, 4.4, and the spread of the three serial ratios); no joint run fires the ANALYSIS_MS warning (analysis over 30000 ms) while no serial run does; no joint run is over the serial median of the analysis milliseconds by more than 20 percent (the TIME_TOLERANCE of metrics' time warning) while no serial run is; and the joint pass is shorter than the serial one by at least 10 s on average; otherwise it is not applied and the task goes whole to docs/deferred.md with these figures
- run serial 1: load 1.15, dev-build 32 s, bench-budget 38 s, pass 70 s, analysis 26264 ms, bench analysis 26640 ms, ratio 3.66, warnings none
- run serial 2: load 1.28, dev-build 33 s, bench-budget 45 s, pass 78 s, analysis 27452 ms, bench analysis 31881 ms, ratio 4.40, warnings none
- run serial 3: load 1.40, dev-build 30 s, bench-budget 38 s, pass 68 s, analysis 24864 ms, bench analysis 26071 ms, ratio 3.70, warnings none
- run joint 1: load 1.04, pass 40 s, analysis 24252 ms, bench analysis 28403 ms, ratio 3.26, warnings none
- run joint 2: load 1.07, pass 38 s, analysis 26833 ms, bench analysis 26367 ms, ratio 3.61, warnings none
- run joint 3: load 1.21, pass 37 s, analysis 23731 ms, bench analysis 25695 ms, ratio 3.62, warnings none
- ratio bin/carat.rb: bound 4.4, serial 3.66 4.40 3.70, joint 3.26 3.61 3.62
- seconds: the serial pass took 70, 78, and 68 s (72 s on average), the joint one 40, 38, and 37 s (38 s on average), 34 s less, the dev-build compile (30 to 33 s) and the bench-budget compile and runs (38 to 45 s) running side by side; the joint pass is about the longer of the two, so the gain is the shorter one's seconds less what contention adds
- analysis: bin/carat.rb analysed in 24.9 to 27.5 s serial and 23.7 to 26.8 s joint, so beside the other compile it was not slower in these runs, and the ratio against its 4.4 bound stayed in 3.26 to 3.62 joint against 3.66 to 4.40 serial; bench/keys.rb analysed in 26.1 to 31.9 s serial and 25.7 to 28.4 s joint (its analysis has no ANALYSIS_MS check, bench-budget makes none)
- warnings: the ANALYSIS_MS warning fired in none of the six runs, and metrics' time warning would not have fired in any (the largest analysis, 27452 ms, is 4.5 percent over the serial median of 26264 ms, 20 percent being 31517 ms); no budget failed and no ratio went over its bound
- verdict: apply

The verdict is apply: by the rule the joint runs moved no figure toward its bound (the largest ratio fell from 4.40 to 3.62, the analysis stayed under 30000 ms, the pass fell by 34 s), so task 6.2 builds the target `dev-bench`. The runs are three, and the serial ratio (3.66 to 4.40) varies more than the joint (3.26 to 3.62), which three runs cannot explain: the figures are kept to be measured again at the next Spinel bump, which moves the ratio.

How contention is handled, so the ANALYSIS_MS warning stays honest: a compile the target measures beside another says so. tools/analysis_budget.sh reads `ANALYSIS_BESIDE`, the root compiled beside the one it checks, and adds "measured beside the compile of ROOT" to its ANALYSIS_MS warning; the target sets it to bench/keys.rb for dev-build's check, and `make dev-build` alone, CI's step, sets nothing, so a warning of a compile run alone says nothing of the kind. The warning is the only thing the beside changes: the budget of re-narrowing rounds and the ratio bound of 4.4 are checked exactly as in `make dev-build` (the ratio repeats its compile when over the bound, as it does alone), and metrics, which reads the report of dev-build and a warning only, compares with the figure of main that CI measured from a compile run alone.

The stage lists do not change. CHECK_STAGES is pinned by the design of make-test-workflow (a row of tools/up_to_date_test.sh compares it with the stages that design lists, archived and kept as it was), FAST_STAGES must be a part of it, CI mirrors it step by step (the job checks compiles with make dev-build and make bench-budget, rows of tools/rbs_guard_test.sh and tools/verify_speed_test.sh keep both), and the code list of tools/workflow.sh and the rows of tools/workflow_test.sh and tools/build_repeats_test.sh name both stages; every check stays in every list, as it was, and `make dev-bench` is the target for a hand that wants the two compiles side by side. Naming it in a list is set aside to docs/deferred.md with these figures, since it replaces two stage names in the Makefile, the code list, CI, and the rows that name them, and the user decides whether CI and the verify of a delivery take it.

## Gone figures

Recorded by task 7.6, measured on 2026-12-16 on this machine (four cores, 15 GB), at Spinel d6d4a5f0 and main de2e10e7, in the worktree, the compile cache warm, nothing else of mine running beside it. The search is the council's example, the one of task 2.6 of compile-root-cause that compiles the three roots of the editor and reads the analysis of each: `sh tools/seed_reruns_test.sh named`, a gone task's command, which exits 1 when no root changes a slot in the pass an_settle_seed_boxes, as it does at this head. tdd is started only by the workflow, so the seconds are those of the commands a proof runs, timed one by one: the search as prove_gone runs it (the compile and the analysis of the three roots), and the read of the memo (the sha256 of the installed spinel, the head, the sha256 of the key, and the file of the verdict, which a proof that finds it confirms the task from).

- pin: Spinel d6d4a5f0, four cores, 15 GB, the toolchain of the worktree
- search: sh tools/seed_reruns_test.sh named, exit 1
- run 1: load 1.05, search 95 s, memo read 23 ms
- run 2: load 1.28, search 95 s, memo read 24 ms
- run 3: load 1.35, search 89 s, memo read 24 ms
- before: every proof pays the search, 93 s a proof
- after: the first proof at a head pays 93 s, every later proof at the same head 24 ms
- reading: before the memo every tdd run of a change whose gone search compiles paid 89 to 95 s for that task; with the memo it pays it once a commit, and a second proof at the same head reads the verdict in 24 ms, almost all of which is the hash of the installed spinel, read once for a whole run; a fix commit, another compiler, another pin, or a worktree with uncommitted changes runs it again, as the rules of theme 7 say

The compile is the cost: the 93 s of the search are the whole of the proof of this task, and the memo takes them off every proof after the first at a head.

## Cache figures

Recorded by task 8.1, measured on 2026-12-16 on this machine (four cores, 15 GB), at Spinel d6d4a5f0 and main de2e10e7. The cache is the shared one of the deliveries (build/spinel-cache), read only for its figures; the hits are those of a make dev-build and a make test-build of this worktree run against a copy of it outside the worktree (cp -a keeps the access and modification times), each started from no binary, and an object a compile hit is the one whose modification time Spinel refreshed (a hit calls utime on the object), its age the access time before the compile to that refresh.

- pin: Spinel d6d4a5f0, four cores, 15 GB
- cache: 2602908 KiB (du -sk) in 9053 objects, free 29082192 KiB (df -Pk), mounted relatime
- ages: older than 1 h 9053, 6 h 7589, 12 h 5371, 18 h 1040, 24 h 0, 48 h 0
- hits: dev-build 80 of 80 units, the oldest last read 4400 s before
- hits: test-build 201 of 581 units, the oldest last read 18265 s before
- oldest hit: 18265 s, 1 day
- rule: N is the larger of 7 and twice the oldest hit age in whole days, and under 14
- N: 7
- reading: the cache here is young (the oldest object was last read 23 h before, none more than a day), so no N under a week would remove anything and the figures cannot show where a warm compile would turn cold; the units the two compiles hit had been read within 5 h of the compile, so one day is the whole age a hit has here and twice it is under a week; the 380 units test-build missed (the head's changes) were compiled by the shards in 17 to 24 s of C each, which is what a prune that is too tight costs a warm compile; Spinel prunes this cache itself, once a day at most, of the objects whose last refresh (SPINEL_CACHE_DAYS, 14 days) is older, so N stays under 14 and the target is the sweep a hand asks for when the disk fills before that; the plan's figures of 2026-12-15 (17 GB in 56,660 objects, 13 GB free, none read more than 3 days before) are those of the delivery machine, where the same rule gives 7

The target is `make cache-prune`, N its variable `CACHE_DAYS` (default 7), the directory `SPINEL_CACHE_DIR`.

## Prune figures

Recorded by task 8.6, measured on 2026-12-16 on this machine (four cores, 15 GB), at Spinel d6d4a5f0 and main de2e10e7, with `make cache-prune` as built (CACHE_DAYS 7), on a copy of the shared cache outside the worktree. The order of the runs: every object of the copy set to 10 days since its last read (touch -a -m), then a warm make dev-build and a warm make test-build of this worktree against it (each started from no binary), then the prune, then the same two builds again; the units are those of Spinel's unit line, the four shards of the runner summed. The mount is relatime, so the cutoff the target printed was 8 days.

- pin: Spinel d6d4a5f0, four cores, 15 GB
- cache: a copy of the shared cache, every object set to 10 days since its last read, then read by a warm dev-build and a warm test-build, then pruned
- before: 2695420 KiB in 9433 objects, free 26564364 KiB
- before the prune: dev-build 80 of 80 units hit
- before the prune: test-build 581 of 581 units hit
- prune: N 7, removed 8788 objects
- after: 184876 KiB in 645 objects, free 29073780 KiB
- after the prune: dev-build 80 of 80 units hit
- after the prune: test-build 581 of 581 units hit
- reading: the two warm builds read 661 units in 645 objects (the shards share some), which the prune kept, and removed the other 8,788 objects, 2.4 GiB of the 2.6 GiB, that no compile of this head read in the 10 days; the builds after it missed no unit and took the same analysis seconds, since the analysis is no part of the cache; a unit a compile read within N days is never taken, since a hit sets the access time of its object to the time of the compile (Spinel calls utime, which sets it whatever the mount options say), so the prune only takes what the builds of the last N days did not read, and the test of the target shows the same on a program of four units
