# Tasks

## 1. Verify runs the stage that failed first

- [x] 1.1 After a pass whose stage failed, the next pass runs that stage first at the new head, then every other stage, and counts only when every stage passed at that one head [sprint 1] (test: sh tools/workflow_test.sh verify-first)
- [x] 1.2 docs/workflow.md step 4 says the order of the pass after a failed stage [sprint 1] (test: sh tools/workflow_test.sh verify-first-docs)

## 2. The tdd proof overlapping the compile stages, measured

- [x] 2.1 design.md records at the pin the seconds of a verify pass, the analysis ratios, and the ratios of the seven upstream probes with and without the proof overlapping the compile stages, three runs each with the load [sprint 1] (test: sh tools/verify_speed_test.sh overlap-design)
- [x] 2.2 verify keeps the tdd proof after the last stage, as the verdict drop of task 2.1 says, and its report says where the proof runs [sprint 1] (test: sh tools/workflow_test.sh verify-proof-late)
- [x] 2.3 docs/workflow.md step 4 says the proof runs after the last stage, never beside the compile stages, and why [sprint 1] (test: sh tools/workflow_test.sh verify-proof-late-docs)
- [x] 2.4 docs/deferred.md holds the overlap of the proof with the compile stages, with its figures and what makes it worth measuring again [sprint 1] (test: sh tools/verify_speed_test.sh overlap-deferred)

## 3. Tools as a CI job of its own

- [x] 3.1 ci.yml holds a job tools with the Scope, the Spinel commit, the toolchain restore and its build on a miss, the source at the pin, and make tools-test, each under its if: [sprint 2] (test: sh tools/verify_speed_test.sh ci-tools-job)
- [x] 3.2 The job checks keeps every step but Tools [sprint 2] (test: sh tools/verify_speed_test.sh ci-tools-moved)
- [x] 3.3 spin needs checks, generators, and tools, runs whatever they say, and fails unless all three succeeded, and stays the one required check [sprint 2] (test: sh tools/verify_speed_test.sh ci-tools-spin)
- [x] 3.4 design.md lists every CI step before and after and records the seconds of checks and the time to spin before [sprint 2] (test: sh tools/verify_speed_test.sh ci-tools-design)
- [x] 3.5 docs/conventions.md says three jobs and spin [sprint 2] (test: sh tools/verify_speed_test.sh ci-tools-docs)

## 4. generators-check in the stages

- [x] 4.1 workflow.sh stages adds generators-check after test-run in the code list when the diff touches the generators, their check, their templates, or the header generator [sprint 3] (test: sh tools/workflow_test.sh stages-generators)
- [x] 4.2 workflow.sh stages adds it to the tools list under the same paths [sprint 3] (test: sh tools/workflow_test.sh stages-generators-tools)
- [x] 4.3 Under no other path it appears, and every stage of every list of today stays [sprint 3] (test: sh tools/workflow_test.sh stages-generators-kept)
- [x] 4.4 design.md says which of the three CI reds the rules catch and records the seconds generators-check adds [sprint 3] (test: sh tools/verify_speed_test.sh generators-design)
- [x] 4.5 The stages usage text and docs/workflow.md steps 4 and 5 say it [sprint 3] (test: sh tools/workflow_test.sh stages-generators-docs)

## 5. The text scan of the push preflight

- [x] 5.1 preflight push runs main's pr_scan.sh on the title and body of pr.md and the commits from BASE to HEAD and refuses with the scanner's hit lines [sprint 3] (test: sh tools/workflow_test.sh preflight-scan-refuse)
- [x] 5.2 preflight push passes a clean change and never runs the text it scans [sprint 3] (test: sh tools/workflow_test.sh preflight-scan-clean)
- [x] 5.3 The usage text of preflight and docs/workflow.md step 5 say it [sprint 3] (test: sh tools/workflow_test.sh preflight-scan-docs)

## 6. dev-build and bench-budget in one target, if measured clean

- [x] 6.1 design.md records at the pin three runs each of the two stages in turn and of the joint target, with the seconds, the analysis milliseconds, and the ratio of bin/carat.rb [sprint 4] (test: sh tools/verify_speed_test.sh joint-design)
- [x] 6.2 Either the joint target runs both compiles, fails on a failure or warning of either, and keeps dev-build's budget and ratio check, or the task goes whole to docs/deferred.md with its figures [sprint 4] (test: sh tools/verify_speed_test.sh joint-target)

## 7. Gone verdicts memoized

- [x] 7.1 A second tdd run at the same head with the same gone task runs its search no more [sprint 5] (test: sh tools/workflow_test.sh gone-memo-hit)
- [x] 7.2 A new commit, another command, another sha256 of the spinel binary, or another pin runs the search again [sprint 5] (test: sh tools/workflow_test.sh gone-memo-key)
- [x] 7.3 A refused gone verdict is never stored [sprint 5] (test: sh tools/workflow_test.sh gone-memo-refused)
- [x] 7.4 A gone verdict and a test verdict of the same commit and command never read each other [sprint 5] (test: sh tools/workflow_test.sh gone-memo-kinds)
- [x] 7.5 A worktree with uncommitted changes neither reads nor writes the memo of gone verdicts [sprint 5] (test: sh tools/workflow_test.sh gone-memo-dirty)
- [x] 7.6 design.md records the seconds of a proof whose gone search compiles before and after [sprint 5] (test: sh tools/verify_speed_test.sh gone-design)
- [x] 7.7 The usage text and docs/workflow.md say gone verdicts are memoized [sprint 5] (test: sh tools/workflow_test.sh gone-memo-docs)

## 8. The cache prune, by hand

- [x] 8.1 design.md records the size, object count, free space, and access ages of the cache, and the N chosen from them [sprint 6] (test: sh tools/verify_speed_test.sh prune-design)
- [x] 8.2 make cache-prune removes the objects older than N days by access time and keeps the newer [sprint 6] (test: sh tools/verify_speed_test.sh prune-age)
- [x] 8.3 It prunes nothing and says why while a compile runs [sprint 6] (test: sh tools/verify_speed_test.sh prune-running)
- [x] 8.4 It refuses on a mount with noatime and reads relatime as day-grained [sprint 6] (test: sh tools/verify_speed_test.sh prune-noatime)
- [x] 8.5 It never removes the cache directory or anything outside it [sprint 6] (test: sh tools/verify_speed_test.sh prune-bounds)
- [x] 8.6 After a prune at N, a warm dev-build and test-build miss no unit they hit before [sprint 6] (test: sh tools/verify_speed_test.sh prune-warm)
- [x] 8.7 Neither Prepare nor any step of deliver.js or workflow.sh calls the prune, it runs only by hand [sprint 6] (test: sh tools/verify_speed_test.sh prune-by-hand)
- [x] 8.8 docs/conventions.md's table and make help name cache-prune and say it is by hand [sprint 6] (test: sh tools/verify_speed_test.sh prune-docs)

## 9. Review findings

- [x] 9.1 The prune ignores a failed find or rm and still reports removed N and exits 0 (finding: The prune ignores a failed find or rm and still reports removed N and exits 0) [review] (test: sh tools/verify_speed_test.sh prune-failure)
- [x] 9.2 prune_proc comment still says the stub is a copy of sleep (finding: prune_proc comment still says the stub is a copy of sleep) [review] (test: sh tools/verify_speed_test.sh prune-comment)
- [x] 9.3 pr.md Testing section is stale after review task 9.2 (finding: pr.md Testing section is stale after review task 9.2) [review] (test: sh tools/verify_speed_test.sh pr-text)
- [ ] 9.4 prune_proc stub loops forever and outlives an interrupted test (finding: prune_proc stub loops forever and outlives an interrupted test) [review] (test: sh tools/verify_speed_test.sh prune-stub-ends)

## Decided by the user

- Test patterns hold a literal email address and a link that the pull request scan refuses: settled on 2026-12-16 under the user's standing rule (no answer in 10 minutes, a read-only council of three, majority route A): commit 9ee2a4bb, never pushed, was rewritten so it holds the split literals (the fix 943f61bf folded into it, the branch saved first as a local backup), and the review task 9.1 with its test and fix was dropped, since after the rewrite no commit holds the defect and its test could not fail at its red commit; main's content gate and the CI scan read every added line of every commit, which covers what the dropped test checked
