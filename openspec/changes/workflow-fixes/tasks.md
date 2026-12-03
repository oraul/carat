# Tasks

## 1. The merger's merge as its own call (sprint task 1, merge-standalone)

- [x] 1.1 Drop the retired mcp__github__ tools and their hook from merger.md, write step 6 as two calls (the message file, then the one gh api merge call), and give the deliver.js merger prompt the same two calls [sprint 1] (test: sh tools/workflow_test.sh merge-agent)
- [x] 1.2 Admit in the merger profile of tools/workflow_guard.sh the one gh api merge call, for origin's repository, a listed workflow worktree's head, and the archived pr.md's title and message file, and the redirect call that writes that file, refusing it chained, redirected, or with another method, repository, sha, title, or message, and drop the mcp__github__ merge tool call [sprint 1] (test: sh tools/workflow_test.sh merge-guard)
- [x] 1.3 Admit in the merger profile the read-only gh api GET forms the merger's reads need, in origin's repository alone [sprint 1] (test: sh tools/workflow_test.sh merge-reads)
- [x] 1.4 Add the allow rule Bash(gh api -X PUT repos/oraul/carat/pulls/*/merge *) to .claude/settings.json beside the deny of gh pr merge [sprint 1] (test: sh tools/workflow_test.sh merge-allow)
- [x] 1.5 Describe the merger's two calls and its guard in docs/workflow.md and README.md [sprint 1] (test: sh tools/workflow_test.sh merge-docs)

## 2. The review gate counts only the open findings (sprint task 2, review-settled)

- [x] 2.1 Add the settled field to the REVIEWED schema and report its findings as settled, never as left, while a finding still open stops the run [sprint 2] (test: sh tools/workflow_test.sh review-settled)
- [x] 2.2 Say in contributor.md which findings go in settled [sprint 2] (test: sh tools/workflow_test.sh settled-docs)

## 3. Every review round runs both skills (sprint task 3, review-both-skills)

- [x] 3.1 Say in the review prompt and contributor.md that every round runs security-review then code-review to the end before the start returns, and that a start that ran only one returns stopped saying so [sprint 3] (test: sh tools/workflow_test.sh review-both)
- [x] 3.2 Run the review start again, labelled again, when it returns stopped after one skill alone, at most 3 times [sprint 3] (test: sh tools/workflow_test.sh review-again)

## 4. A resumed run checks at its head (sprint task 4, resume-at-head)

- [x] 4.1 Carry the current HEAD in the command text of the stages, each check stage, tdd, the outcome, the push, the merge gates, and the push again [sprint 4] (test: sh tools/workflow_test.sh resume-head)

## 5. The body the gate passes (sprint task 5, body-gate-words)

- [x] 5.1 Give the packaging prompt and contributor.md the exact words the Testing section names, and tell the start to run tools/gates.sh pr-body on the body before it returns [sprint 5] (test: sh tools/workflow_test.sh body-words)

## 6. Verify in one tdd run (sprint task 6, verify-one-tdd)

- [x] 6.1 Start one runner call tools/workflow.sh tdd CHANGE for all the done tasks, no ids call and no call a task, and rewrite the label rows [sprint 6] (test: sh tools/workflow_test.sh verify-tdd)
- [ ] 6.2 Fail verify with the refusal line of the task tdd refuses [sprint 6] (test: sh tools/workflow_test.sh verify-refusal)

## 7. A red that is real (sprint task 7, tdd-real-red)

- [ ] 7.1 Refuse in tdd a task whose test fails at its red commit only on a missing file or a load error, and confirm one that fails on its own assertion [sprint 7] (test: sh tools/workflow_test.sh tdd-red)
