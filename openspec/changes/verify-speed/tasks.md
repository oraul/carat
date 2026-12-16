# Tasks

## 1. Verify runs the stage that failed first

- [x] 1.1 After a pass whose stage failed, the next pass runs that stage first at the new head, then every other stage, and counts only when every stage passed at that one head [sprint 1] (test: sh tools/workflow_test.sh verify-first)
- [x] 1.2 docs/workflow.md step 4 says the order of the pass after a failed stage [sprint 1] (test: sh tools/workflow_test.sh verify-first-docs)

## 2. The tdd proof overlapping the compile stages, measured

- [x] 2.1 design.md records at the pin the seconds of a verify pass, the analysis ratios, and the ratios of the seven upstream probes with and without the proof overlapping the compile stages, three runs each with the load [sprint 1] (test: sh tools/verify_speed_test.sh overlap-design)
- [ ] 2.2 The tdd proof starts when verify starts and is waited on after the compile stages and before tools-test, or after the last stage when the list has no tools-test, its labels kept [sprint 1] (test: sh tools/workflow_test.sh verify-overlap)
- [ ] 2.3 A refusal, a run that ended without its run-exit line, or a moved head still fails the pass, and a stage that fails while the proof runs ends the pass at once [sprint 1] (test: sh tools/workflow_test.sh verify-overlap-fail)
- [ ] 2.4 A change whose tasks name a timed upstream-* probe in a test command runs the proof alone, after the last stage, as today [sprint 1] (test: sh tools/workflow_test.sh verify-overlap-probe)
- [ ] 2.5 The stage list, the ceiling, the waits, and the warning line are unchanged by the overlap [sprint 1] (test: sh tools/workflow_test.sh verify-overlap-kept)
- [ ] 2.6 docs/workflow.md step 4 says where the proof starts and where it is waited on [sprint 1] (test: sh tools/workflow_test.sh verify-overlap-docs)

## 3. Tools as a CI job of its own

- [ ] 3.1 ci.yml holds a job tools with the Scope, the Spinel commit, the toolchain restore and its build on a miss, the source at the pin, and make tools-test, each under its if: [sprint 2] (test: sh tools/verify_speed_test.sh ci-tools-job)
- [ ] 3.2 The job checks keeps every step but Tools [sprint 2] (test: sh tools/verify_speed_test.sh ci-tools-moved)
- [ ] 3.3 spin needs checks, generators, and tools, runs whatever they say, and fails unless all three succeeded, and stays the one required check [sprint 2] (test: sh tools/verify_speed_test.sh ci-tools-spin)
- [ ] 3.4 design.md lists every CI step before and after and records the seconds of checks and the time to spin before [sprint 2] (test: sh tools/verify_speed_test.sh ci-tools-design)
- [ ] 3.5 docs/conventions.md says three jobs and spin [sprint 2] (test: sh tools/verify_speed_test.sh ci-tools-docs)

## 4. generators-check in the stages

- [ ] 4.1 workflow.sh stages adds generators-check after test-run in the code list when the diff touches the generators, their check, their templates, or the header generator [sprint 3] (test: sh tools/workflow_test.sh stages-generators)
- [ ] 4.2 workflow.sh stages adds it to the tools list under the same paths [sprint 3] (test: sh tools/workflow_test.sh stages-generators-tools)
- [ ] 4.3 Under no other path it appears, and every stage of every list of today stays [sprint 3] (test: sh tools/workflow_test.sh stages-generators-kept)
- [ ] 4.4 design.md says which of the three CI reds the rules catch and records the seconds generators-check adds [sprint 3] (test: sh tools/verify_speed_test.sh generators-design)
- [ ] 4.5 The stages usage text and docs/workflow.md steps 4 and 5 say it [sprint 3] (test: sh tools/workflow_test.sh stages-generators-docs)

## 5. The text scan of the push preflight

- [ ] 5.1 preflight push runs main's pr_scan.sh on the title and body of pr.md and the commits from BASE to HEAD and refuses with the scanner's hit lines [sprint 3] (test: sh tools/workflow_test.sh preflight-scan-refuse)
- [ ] 5.2 preflight push passes a clean change and never runs the text it scans [sprint 3] (test: sh tools/workflow_test.sh preflight-scan-clean)
- [ ] 5.3 The usage text of preflight and docs/workflow.md step 5 say it [sprint 3] (test: sh tools/workflow_test.sh preflight-scan-docs)

## 6. dev-build and bench-budget in one target, if measured clean

- [ ] 6.1 design.md records at the pin three runs each of the two stages in turn and of the joint target, with the seconds, the analysis milliseconds, and the ratio of bin/carat.rb [sprint 4] (test: sh tools/verify_speed_test.sh joint-design)
- [ ] 6.2 Either the joint target runs both compiles, fails on a failure or warning of either, and keeps dev-build's budget and ratio check, or the task goes whole to docs/deferred.md with its figures [sprint 4] (test: sh tools/verify_speed_test.sh joint-target)

## 7. Gone verdicts memoized

- [ ] 7.1 A second tdd run at the same head with the same gone task runs its search no more [sprint 5] (test: sh tools/workflow_test.sh gone-memo-hit)
- [ ] 7.2 A new commit, another command, another sha256 of the spinel binary, or another pin runs the search again [sprint 5] (test: sh tools/workflow_test.sh gone-memo-key)
- [ ] 7.3 A refused gone verdict is never stored [sprint 5] (test: sh tools/workflow_test.sh gone-memo-refused)
- [ ] 7.4 A gone verdict and a test verdict of the same commit and command never read each other [sprint 5] (test: sh tools/workflow_test.sh gone-memo-kinds)
- [ ] 7.5 A worktree with uncommitted changes neither reads nor writes the memo of gone verdicts [sprint 5] (test: sh tools/workflow_test.sh gone-memo-dirty)
- [ ] 7.6 design.md records the seconds of a proof whose gone search compiles before and after [sprint 5] (test: sh tools/verify_speed_test.sh gone-design)
- [ ] 7.7 The usage text and docs/workflow.md say gone verdicts are memoized [sprint 5] (test: sh tools/workflow_test.sh gone-memo-docs)

## 8. The cache prune, by hand

- [ ] 8.1 design.md records the size, object count, free space, and access ages of the cache, and the N chosen from them [sprint 6] (test: sh tools/verify_speed_test.sh prune-design)
- [ ] 8.2 make cache-prune removes the objects older than N days by access time and keeps the newer [sprint 6] (test: sh tools/verify_speed_test.sh prune-age)
- [ ] 8.3 It prunes nothing and says why while a compile runs [sprint 6] (test: sh tools/verify_speed_test.sh prune-running)
- [ ] 8.4 It refuses on a mount with noatime and reads relatime as day-grained [sprint 6] (test: sh tools/verify_speed_test.sh prune-noatime)
- [ ] 8.5 It never removes the cache directory or anything outside it [sprint 6] (test: sh tools/verify_speed_test.sh prune-bounds)
- [ ] 8.6 After a prune at N, a warm dev-build and test-build miss no unit they hit before [sprint 6] (test: sh tools/verify_speed_test.sh prune-warm)
- [ ] 8.7 Neither Prepare nor any step of deliver.js or workflow.sh calls the prune, it runs only by hand [sprint 6] (test: sh tools/verify_speed_test.sh prune-by-hand)
- [ ] 8.8 docs/conventions.md's table and make help name cache-prune and say it is by hand [sprint 6] (test: sh tools/verify_speed_test.sh prune-docs)
